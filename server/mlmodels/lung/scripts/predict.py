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
    lungdata_collection = db['lungdatas']

    # Load the model (path relative to this script's location)
    base_dir = os.path.dirname(os.path.abspath(__file__))
    model = joblib.load(os.path.join(base_dir, '..', 'model', 'lung_cancer_model.pkl'))

    # Features expected by the model
    features = [
        "GENDER", "AGE", "SMOKING", "YELLOW_FINGERS", "ANXIETY",
        "PEER_PRESSURE", "CHRONIC DISEASE", "FATIGUE", "ALLERGY",
        "WHEEZING", "ALCOHOL CONSUMING", "COUGHING",
        "SHORTNESS OF BREATH", "SWALLOWING DIFFICULTY", "CHEST PAIN"
    ]

    # Function to prepare input data
    def prepare_input_data(user_data):
        # Collecting only the relevant user input data
        user_input = [
            user_data.get("gender"),
            user_data.get("age"),
            user_data.get("smoking"),
            user_data.get("yellow_fingers"),
            user_data.get("anxiety"),
            user_data.get("peer_pressure"),
            user_data.get("chronic_disease"),
            user_data.get("fatigue"),
            user_data.get("allergy"),
            user_data.get("wheezing"),
            user_data.get("alcohol"),
            user_data.get("coughing"),
            user_data.get("shortness_of_breath"),
            user_data.get("swallowing_difficulty"),
            user_data.get("chest_pain")
        ]
        input_df = pd.DataFrame([user_input], columns=features)
        # input_df.columns = [col.strip() for col in input_df.columns]
        # input_df = input_df[features]
        return input_df

    def make_prediction(model, input_data, threshold=0.515):
    
    # Predict probabilities
        prob_prediction = model.predict_proba(input_data)
    
    # Get the probability of lung cancer ("YES")
        lung_cancer_prob = prob_prediction[0][1]
    
    # Apply the threshold
        prediction_label = 'YES' if lung_cancer_prob >= threshold else 'NO'
    
    # Prepare the output
        output = {
        "predicted_class": "Lung Cancer Risk" if prediction_label == 'YES' else "No Lung Cancer Risk",
        "predicted_probability": f"{round(lung_cancer_prob, 2) * 100:.2f}%",
        }
        return output
    
    
    # Get userId from command-line argument
    if len(sys.argv) != 2:
        print("Usage: python predict.py '<lungdataId>'")
        sys.exit(1)

    lungdataId = sys.argv[1]

    # Query MongoDB to get user data based on userId
    user_data = lungdata_collection.find_one({"_id": ObjectId(lungdataId)})
    
    if not user_data:
        print(f"No data found for user with userId: {lungdataId}")
        sys.exit(1)

    # Prepare input data for prediction
    input_data = prepare_input_data(user_data)
    result = make_prediction(model, input_data)
    json_result = json.dumps(result, indent=4)
    print(json_result)

if __name__ == "__main__":
    main()


