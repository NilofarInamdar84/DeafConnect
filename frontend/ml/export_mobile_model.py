import json
from pathlib import Path

import joblib


MODEL_PATH = Path(__file__).with_name("deafconnect_sign_model.joblib")
OUTPUT_PATH = Path(__file__).parents[1] / "assets" / "sign_model.json"

model = joblib.load(MODEL_PATH)
if model.n_features_in_ != 63:
    raise ValueError(
        f"Expected a 63-feature model, found {model.n_features_in_} features."
    )

trees = []
for estimator in model.estimators_:
    tree = estimator.tree_
    probabilities = []

    for node, feature in enumerate(tree.feature):
        if feature >= 0:
            probabilities.append(None)
            continue

        counts = tree.value[node][0]
        total = float(counts.sum())
        if total <= 0:
            raise ValueError(f"Tree leaf {node} has no class probabilities.")
        probabilities.append([float(count / total) for count in counts])

    trees.append(
        {
            "f": [int(feature) for feature in tree.feature],
            "t": [float(threshold) for threshold in tree.threshold],
            "l": [int(child) for child in tree.children_left],
            "r": [int(child) for child in tree.children_right],
            "p": probabilities,
        }
    )

OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
with OUTPUT_PATH.open("w", encoding="utf-8") as output:
    json.dump(
        {
            "version": 1,
            "classes": [str(label) for label in model.classes_],
            "trees": trees,
        },
        output,
        separators=(",", ":"),
        allow_nan=False,
    )

print(f"Exported {len(trees)} trees to {OUTPUT_PATH}")
