# Calm Kaba

Calm Kaba is an Android thesis app that screens for selected anxiety-related behaviors on-device and offers symptom information and coping exercises.

**Vince's role:** Vince owned the mobile app, including the Flutter UI, Android camera integration, Kotlin feature pipeline, on-device inference, and Kotlin/Python parity tests. His teammates trained the models.

**Stack:** Flutter and Dart for the UI, CameraX for the camera, MediaPipe for face, pose, and hand landmarks, and Kotlin and native LightGBM for on-device scoring.

## Run it

For live camera scoring, follow the [Android build guide](CAMERA_INTEGRATION.md) for `codex/camera-behavior-integration`.

For a quick tour of the original UI with simulated detections, install Flutter and the Android toolchain, then connect an Android device or start an emulator:

```powershell
git clone --branch main --single-branch https://github.com/Vinzy0/calm-kaba.git
cd calm-kaba
flutter pub get
flutter run
```

## Key decisions

- Keep camera frames in memory and score seven independent LightGBM models on the device.
- Show **Unavailable** when tracking is insufficient, so missing evidence stays distinct from a low score.
- Check Kotlin features and native scores against the Python pipeline. The app is for screening and education only.

This public portfolio repository documents a team thesis project. Keep participant data out of the repository.

## What the AI got wrong

On a later development branch, an AI-assisted implementation reused a calibration baseline across scans. The fix recalibrated each scan to match the training setup. [Implementation](https://github.com/Vinzy0/calm-kaba/commit/3d8caf9) · [Fix](https://github.com/Vinzy0/calm-kaba/commit/ae65213)

[Study notes and interview questions](docs/STUDY_NOTES.md)

## Symptoms List

<img src="flutter_01.png" alt="Calm Kaba Symptoms List screen with symptom cards and bottom navigation" width="240">
