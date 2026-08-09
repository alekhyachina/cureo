def main():
    import os
    os.environ['TF_ENABLE_ONEDNN_OPTS'] = '0'
    os.environ['TF_CPP_MIN_LOG_LEVEL'] = '2'  # Suppress TensorFlow warnings
    import pandas as pd
    import joblib
    from pymongo import MongoClient
    from bson import ObjectId
    import sys
    import json

    # Get the MongoDB URI from the environment variable
    mongo_uri = os.getenv('URI')  # Fetch the URI from environment variables

    if not mongo_uri:
        print("MongoDB URI not found in environment variables.")
        sys.exit(1)

    # Connect to MongoDB
    client = MongoClient(mongo_uri)
    db = client['test']
    diadata_collection = db['diadatas']

    # Load the model (paths relative to this script's location)
    base_dir = os.path.dirname(os.path.abspath(__file__))
    model = joblib.load(os.path.join(base_dir, '..', 'model', 'random_forest_model.pkl'))
    scaler = joblib.load(os.path.join(base_dir, '..', 'data', 'age_scaler.pkl'))

    # Features expected by the model
    features = [
        'Age', 'Gender', 'Polyuria', 'Polydipsia', 'sudden weight loss',
        'weakness', 'Polyphagia', 'Genital thrush', 'visual blurring', 
        'Itching', 'Irritability', 'delayed healing', 'partial paresis', 
        'muscle stiffness', 'Alopecia', 'Obesity'
    ]

    # Function to prepare input data
    def prepare_input_data(user_data):
        # Collecting only the relevant user input data
        user_input = [
            user_data.get("age"),
            user_data.get("gender"),
            user_data.get("polyuria"),
            user_data.get("polydipsia"),
            user_data.get("sudden_weight_loss"),
            user_data.get("weakness"),
            user_data.get("polyphagia"),
            user_data.get("genital_thrush"),
            user_data.get("visual_blurring"),
            user_data.get("itching"),
            user_data.get("irritability"),
            user_data.get("delayed_healing"),
            user_data.get("partial_paresis"),
            user_data.get("muscle_stiffness"),
            user_data.get("alopecia"),
            user_data.get("obesity")
        ]
        # Creating DataFrame and normalizing 'Age'
        input_df = pd.DataFrame([user_input], columns=features)
        input_df[['Age']] = scaler.transform(input_df[['Age']])
        return input_df

    if len(sys.argv) != 2:
        print("Usage: python predict.py '<diadataId>'")
        sys.exit(1)

    diadataId = sys.argv[1]

    user_data = diadata_collection.find_one({"_id": ObjectId(diadataId)})
    
    if not user_data:
        print(f"No data found for user with userId: {diadataId}")
        sys.exit(1)

    input_data = prepare_input_data(user_data)
    

    probabilities = model.predict_proba(input_data)

    positive_class_probability = probabilities[0][1]

    if positive_class_probability > 0.65:
        predicted_class = "Diabetes Risk"
    elif 0.525 <= positive_class_probability <= 0.65:
        predicted_class = "Low Diabetes Risk"
    else:
        predicted_class = "No Diabetes Risk"
    result = {
        "predicted_class": predicted_class,
        "predicted_probability": f"{positive_class_probability * 100:.2f}%"
    }
    json_result = json.dumps(result, indent=4)

    print(json_result)

if __name__ == "__main__":
    main()
