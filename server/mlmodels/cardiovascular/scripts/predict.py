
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
        age, gender, height, weight, systolic_bp, diastolic_bp, cholesterol, glucose, smoke, alcohol, activity = user_input
        bmi = weight / (height ** 2)  
        age_bmi = bmi * age
        ap_hi_ap_lo = systolic_bp / diastolic_bp
        user_input_extended = user_input + [bmi, age_bmi, ap_hi_ap_lo]
        return user_input_extended

    # Function to predict cardiac probability
    def predict_cardiac_probability(user_input):
        user_input_extended = add_custom_features(user_input)
        user_input_array = np.array(user_input_extended).reshape(1, -1)
        user_input_df = pd.DataFrame(user_input_array, columns=feature_names)
        user_input_scaled = scaler.transform(user_input_df)
        predicted_probability = model.predict(user_input_scaled, verbose=0)[0][0]
        return predicted_probability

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
    predicted_probability = predict_cardiac_probability(user_input)

    # Define the best threshold for classification
    best_threshold = 0.44
    predicted_class = int(predicted_probability > best_threshold)

    # Prepare the result as a dictionary
    result = {
        "predicted_probability": f"{predicted_probability * 100:.2f}%",
        "predicted_class": "Heart Attack Risk" if predicted_class == 1 else "No Heart Attack Risk"
    }

    # Convert the result to JSON format
    json_result = json.dumps(result, indent=4)
    
    # Output the JSON result
    print(json_result)

if __name__ == "__main__":
    main()

