import csv
import math
from pathlib import Path

import subprocess
import sys

import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
import joblib


ML_DIR = Path(__file__).parent
DATASET_DIR = ML_DIR / "datasets"
MODEL_PATH = ML_DIR / "deafconnect_sign_model.joblib"
DATASET_FILES = (
    ("HELLO", "hello_landmarks.csv"),
    ("THANK_YOU", "thank_you_landmarks.csv"),
    ("NO", "no_landmarks.csv"),
    ("YES", "yes_landmarks.csv"),
    ("HELP", "help_landmarks.csv"),
)
MINIMUM_CONFIDENCE = 0.35
MINIMUM_MARGIN = 0.05
ROTATION_AUGMENTATION_COPIES = 7
FEATURE_COLUMNS = [
    f"{axis}{landmark}"
    for landmark in range(21)
    for axis in ("x", "y", "z")
]


def load_dataset():
    features = []
    labels = []
    expected_columns = FEATURE_COLUMNS + ["label"]
    for expected_label, filename in DATASET_FILES:
        dataset_path = DATASET_DIR / filename
        with dataset_path.open(newline="", encoding="utf-8-sig") as dataset:
            reader = csv.DictReader(dataset)
            if reader.fieldnames != expected_columns:
                raise ValueError(
                    f"{filename} must contain 63 landmark columns "
                    "(x0,y0,z0 through x20,y20,z20) followed by label."
                )

            sample_count = 0
            for line_number, row in enumerate(reader, start=2):
                if row["label"] != expected_label:
                    raise ValueError(
                        f"Expected {expected_label!r} in "
                        f"{filename}:{line_number}, got {row['label']!r}."
                    )

                try:
                    sample = [float(row[column]) for column in FEATURE_COLUMNS]
                except (TypeError, ValueError) as error:
                    raise ValueError(
                        f"Invalid landmark value in {filename}:{line_number}."
                    ) from error
                if not all(math.isfinite(value) for value in sample):
                    raise ValueError(
                        f"Non-finite landmark value in {filename}:{line_number}."
                    )

                features.append(sample)
                labels.append(expected_label)
                sample_count += 1

            if sample_count == 0:
                raise ValueError(f"No training samples found in {dataset_path}.")

    return np.asarray(features, dtype=float), np.asarray(labels)


def rotate_features(features, angles):
    rotated = np.asarray(features, dtype=float).copy().reshape((-1, 21, 3))
    cosines = np.cos(angles)[:, np.newaxis]
    sines = np.sin(angles)[:, np.newaxis]
    x = rotated[:, :, 0].copy()
    y = rotated[:, :, 1].copy()
    rotated[:, :, 0] = x * cosines - y * sines
    rotated[:, :, 1] = x * sines + y * cosines
    return rotated.reshape((-1, 63))


def augment_camera_rotations(features, labels, *, copies, seed):
    rng = np.random.default_rng(seed)
    feature_sets = [features]
    label_sets = [labels]
    for _ in range(copies - 1):
        angles = rng.uniform(-math.pi, math.pi, size=len(features))
        feature_sets.append(rotate_features(features, angles))
        label_sets.append(labels)
    return np.concatenate(feature_sets), np.concatenate(label_sets)


X, y = load_dataset()
print(f"Source CSVs loaded: {len(X)} samples, 63 features.")
print(
    "Samples per sign:",
    {label: int(np.count_nonzero(y == label)) for label in sorted(set(y))},
)

X_train, X_test, y_train, y_test = train_test_split(
    X,
    y,
    test_size=0.20,
    random_state=42,
    stratify=y
)

augmented_train, augmented_train_labels = augment_camera_rotations(
    X_train,
    y_train,
    copies=ROTATION_AUGMENTATION_COPIES,
    seed=42,
)
evaluation_model = RandomForestClassifier(
    n_estimators=200,
    random_state=42
)
print("\nTraining Random Forest model...")
evaluation_model.fit(augmented_train, augmented_train_labels)
print("Training completed.")

y_pred = evaluation_model.predict(X_test)
accuracy = accuracy_score(y_test, y_pred)
print(f"\nOriginal-orientation holdout accuracy: {accuracy * 100:.2f}%")

rotated_test = rotate_features(
    X_test,
    np.random.default_rng(2026).uniform(-math.pi, math.pi, size=len(X_test)),
)
rotated_predictions = evaluation_model.predict(rotated_test)
rotated_probabilities = evaluation_model.predict_proba(rotated_test)
print(
    "Random-rotation holdout accuracy: "
    f"{accuracy_score(y_test, rotated_predictions) * 100:.2f}%"
)

accepted_mask = []
for probabilities in rotated_probabilities:
    ranked_probabilities = np.sort(probabilities)
    accepted_mask.append(
        ranked_probabilities[-1] >= MINIMUM_CONFIDENCE
        and ranked_probabilities[-1] - ranked_probabilities[-2]
        >= MINIMUM_MARGIN
    )
coverage = sum(accepted_mask)
accepted_correct = sum(
    is_accepted and is_correct
    for is_accepted, is_correct in zip(
        accepted_mask,
        (prediction == expected for prediction, expected in zip(
            rotated_predictions, y_test
        )),
    )
)
if coverage:
    print(
        "Random-rotation scanner gate: "
        f"{accepted_correct / coverage * 100:.2f}% accuracy on "
        f"{coverage}/{len(y_test)} accepted samples."
    )
else:
    print("Random-rotation scanner gate: no samples met the confidence gate.")

print("\nClassification Report:")
print(classification_report(y_test, rotated_predictions, zero_division=0))
print("\nConfusion Matrix:")
print(
    confusion_matrix(
        y_test,
        rotated_predictions,
        labels=sorted(set(y)),
    )
)

# Keep the holdout separate, then train the shipped model on every CSV row.
augmented_features, augmented_labels = augment_camera_rotations(
    X,
    y,
    copies=ROTATION_AUGMENTATION_COPIES,
    seed=2026,
)
model = RandomForestClassifier(n_estimators=200, random_state=42)
model.fit(augmented_features, augmented_labels)
joblib.dump(model, MODEL_PATH)
print(f"\nFull-dataset model saved: {MODEL_PATH}")

subprocess.run(
    [sys.executable, str(ML_DIR / "export_mobile_model.py")],
    check=True,
)