# deafconnect_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Sign recognition

Hand landmark detection and sign classification both run on the phone. The
trained classifier is packaged as `assets/sign_model.json`; a release APK does
not need a running Django server or an internet connection for sign recognition.

Build and install the standalone APK from the `frontend` directory:

```powershell
flutter build apk --release
```

The scanner recognizes the supported signs from normalized 21-point hand
landmarks. To retrain directly from the per-sign source CSVs in
`ml/datasets/` and refresh both the full-data model and bundled mobile asset,
run this from the `frontend` directory with Python, scikit-learn, and joblib
installed:

```powershell
python ml/train_classifier.py
```

Training augments each sample with in-plane hand rotations to make
classification less sensitive to camera orientation. The script reports
original- and rotated-holdout accuracy, plus confidence-gate coverage. These
row-level metrics do not replace testing with new signers and recording
sessions.
