import pandas as pd
from pathlib import Path

DATASET_DIR = Path(__file__).parent / "datasets"

files = [
    "hello_landmarks.csv",
    "thank_you_landmarks.csv",
    "no_landmarks.csv",
    "yes_landmarks.csv",
    "help_landmarks.csv",
]

dataframes = []

for file in files:
    path = DATASET_DIR / file

    print(f"\nLoading: {file}")

    df = pd.read_csv(path)

    print(f"  Rows: {len(df)}")
    print(f"  Columns: {len(df.columns)}")
    print(f"  Labels: {df['label'].unique()}")

    dataframes.append(df)

combined = pd.concat(dataframes, ignore_index=True)

print("\n==============================")
print("COMBINED DATASET")
print("==============================")

print(f"Total samples: {len(combined)}")
print(f"Total columns: {len(combined.columns)}")

print("\nSamples per sign:")
print(combined["label"].value_counts())

print("\nMissing values:")
print(combined.isnull().sum().sum())

output_path = DATASET_DIR / "combined_landmarks.csv"

combined.to_csv(output_path, index=False)

print("\nCombined dataset saved to:")
print(output_path)