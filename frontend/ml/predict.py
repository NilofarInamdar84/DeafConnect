import pandas as pd
from pathlib import Path
import joblib


# -----------------------------------
# 1. Load trained model
# -----------------------------------

MODEL_PATH = Path(__file__).parent / "deafconnect_sign_model.joblib"

model = joblib.load(MODEL_PATH)

print("Model loaded successfully.")


# -----------------------------------
# 2. Load combined dataset
# -----------------------------------

DATASET_PATH = (
    Path(__file__).parent
    / "datasets"
    / "combined_landmarks.csv"
)

df = pd.read_csv(DATASET_PATH)


# -----------------------------------
# 3. Test one sample from each sign
# -----------------------------------

labels = [
    "HELLO",
    "THANK_YOU",
    "NO",
    "YES",
    "HELP",
]

print("\n==============================")
print("TESTING ALL FIVE SIGNS")
print("==============================")


for label in labels:

    sample = df[df["label"] == label].drop(columns=["label"]).iloc[[0]]

    prediction = model.predict(sample)[0]

    print(f"Actual: {label:10} | Predicted: {prediction}")


print("\nTest completed.")