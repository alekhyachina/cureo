
# ---------taking input from mongodb-------------


def main():
    import os
    os.environ['TF_ENABLE_ONEDNN_OPTS'] = '0'
    os.environ['TF_CPP_MIN_LOG_LEVEL'] = '2'
    import numpy as np
    import pandas as pd
    import joblib
    from keras.src.saving.saving_api import load_model  
    import pymongo
    from bson import ObjectId
    import sys
    import json
    
    
    # Get the MongoDB URI from the environment variable
    mongo_uri = os.getenv('URI') 

    if not mongo_uri:
        print("MongoDB URI not found in environment variables.")
        sys.exit(1)

    # Connect to MongoDB
    client = pymongo.MongoClient(mongo_uri) 
    db = client['test'] 
    cardiodata_collection = db['cardiodatas'] 

    # Load the model and scaler (paths relative to this script's location)
    base_dir = os.path.dirname(os.path.abspath(__file__))
    model = load_model(os.path.join(base_dir, '..', 'model', 'mlp_model_prototype.h5'), compile=False)
    scaler = joblib.load(os.path.join(base_dir, '..', 'data', 'scaler_prototype.pkl'))

    # Feature names based on the model training
    feature_names = ['age', 'gender', 'height', 'weight', 'ap_hi', 'ap_lo', 'cholesterol', 'gluc', 'smoke', 'alco', 'active', 'BMI', 'age_BMI', 'ap_hi_ap_lo']

    # Function to add custom features
    def add_custom_features(user_input):
        age, gender, height_cm, weight, systolic_bp, diastolic_bp, cholesterol, glucose, smoke, alcohol, activity = user_input
        # `height` is stored and fed to the model in CENTIMETRES: the fitted
        # scaler has height mean=164.44 sd=7.84. BMI, however, was fitted as a
        # real kg/m^2 value (mean=27.44, and 74.10/1.6444**2 = 27.40 confirms
        # it). Both are derived from the same column, so the cm -> m conversion
        # belongs here and applies to BMI only. Squaring the raw cm value
        # instead yields a BMI ~10,000x too small, which pushed BMI and age_BMI
        # several standard deviations below anything seen in training.
        bmi = weight / ((height_cm / 100) ** 2)
        age_bmi = bmi * age
        # Guarded: the schema now enforces ap_lo >= 30, but older records
        # predate that and a zero here would abort the whole job.
        ap_hi_ap_lo = systolic_bp / diastolic_bp if diastolic_bp else 0.0
        user_input_extended = user_input + [bmi, age_bmi, ap_hi_ap_lo]
        return user_input_extended

    # Flag values that fall outside the population this model was fitted on.
    # A neural net does not refuse unfamiliar input -- it extrapolates and
    # returns a confident-looking number regardless -- so the caller has to be
    # told when that is happening.
    # ap_hi is deliberately excluded: its fitted scale (162.46) is larger than
    # its own mean (128.96), which means the training data retained extreme
    # outliers and its z-score carries no usable range information.
    # The band quoted to the user must be the SAME band that triggers the
    # warning. Triggering at 3 sd while quoting 2 sd leaves a dead zone where a
    # value sits outside the range the message calls typical yet produces no
    # warning at all.
    SD_LIMIT = 3

    def range_warnings(user_input_extended):
        warnings = []
        for name in ('age', 'height', 'weight', 'ap_lo', 'BMI'):
            idx = feature_names.index(name)
            mean = float(scaler.mean_[idx])
            scale = float(scaler.scale_[idx])
            if scale <= 0:
                continue
            value = float(user_input_extended[idx])
            if abs((value - mean) / scale) > SD_LIMIT:
                warnings.append(
                    "{} of {:g} is outside the range this model was trained on "
                    "(it expects roughly {:.0f}-{:.0f})".format(
                        name, value,
                        mean - SD_LIMIT * scale, mean + SD_LIMIT * scale
                    )
                )
        return warnings

    # Function to predict cardiac probability
    def predict_cardiac_probability(user_input):
        user_input_extended = add_custom_features(user_input)
        user_input_array = np.array(user_input_extended).reshape(1, -1)
        user_input_df = pd.DataFrame(user_input_array, columns=feature_names)
        user_input_scaled = scaler.transform(user_input_df)
        predicted_probability = model.predict(user_input_scaled, verbose=0)[0][0]
        return predicted_probability, range_warnings(user_input_extended)

    # Get userId from command-line argument (passed from the /predict endpoint)
    if len(sys.argv) != 2:
        print("Usage: python predict.py '<cardiodataId>'")
        sys.exit(1)

    cardiodataId = sys.argv[1]  
    
    # Query MongoDB to get user data based on userId
    user_data = cardiodata_collection.find_one({"_id": ObjectId(cardiodataId)})
    
    if not user_data:
        print(f"No data found for user with userId: {cardiodataId}")
        sys.exit(1)

    # The schema bounds in server/models/cardiodata.js only run on save(), and
    # the worker writes results back with findByIdAndUpdate (no runValidators),
    # so nothing revalidates a stored document on re-prediction. Records
    # written before the height-unit fix hold height in METRES; feeding one of
    # those to the model produces a confident, meaningless 100.00% "Heart
    # Attack Risk". Refuse loudly instead -- the job fails with a readable
    # reason rather than persisting a fabricated number.
    bounds = {
        'age': (1, 120),
        'height': (100, 250),
        'weight': (20, 300),
        'ap_hi': (50, 300),
        'ap_lo': (30, 200),
    }
    for field, (low, high) in bounds.items():
        value = user_data.get(field)
        if value is None or not (low <= value <= high):
            sys.stderr.write(
                "Record {} is not usable: {} is {}, outside the accepted range "
                "{}-{}. Records saved before the height-unit fix stored height "
                "in metres and must be re-submitted rather than re-predicted.\n"
                .format(cardiodataId, field, value, low, high)
            )
            sys.exit(1)

    # Collecting user input from MongoDB query
    user_input = [
        user_data.get("age"),
        user_data.get("gender"),
        user_data.get("height"),
        user_data.get("weight"),
        user_data.get("ap_hi"),
        user_data.get("ap_lo"),
        user_data.get("cholesterol"),
        user_data.get("gluc"),
        user_data.get("smoke"),
        user_data.get("alco"),
        user_data.get("activ")
    ]

    # Get the predicted probability
    predicted_probability, warnings = predict_cardiac_probability(user_input)

    # Define the best threshold for classification
    best_threshold = 0.44
    predicted_class = int(predicted_probability > best_threshold)

    # Prepare the result as a dictionary
    result = {
        "predicted_probability": f"{predicted_probability * 100:.2f}%",
        "predicted_class": "Heart Attack Risk" if predicted_class == 1 else "No Heart Attack Risk",
        "warnings": warnings
    }

    # Convert the result to JSON format
    json_result = json.dumps(result, indent=4)
    
    # Output the JSON result
    print(json_result)

if __name__ == "__main__":
    main()

