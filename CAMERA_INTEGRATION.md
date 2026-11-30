# Android camera and model integration

This guide covers the camera implementation in the public Calm Kaba portfolio repository, on the [`codex/camera-behavior-integration` branch](https://github.com/Vinzy0/calm-kaba/tree/codex/camera-behavior-integration). The `main` branch runs the original Flutter UI with simulated detections.

## Run the camera build

Use PowerShell with Flutter 3.38.3, the Android SDK (API 36), JDK 17, Android NDK 28.2.13676358, and CMake 3.22.1. Connect an Android phone running Android 7.0 or later, or start an emulator with a camera configured.

```powershell
git clone --branch codex/camera-behavior-integration --single-branch https://github.com/Vinzy0/calm-kaba.git calm-kaba-camera
cd calm-kaba-camera
./tools/setup_native.ps1
flutter pub get
flutter devices
flutter run
```

The setup script fetches the pinned LightGBM source and its native dependencies. The exported models and MediaPipe assets are bundled. The build runs using those assets, so keep participant data and recorded parity fixtures out of Git.

On Home, tap **Scan Now**, grant camera permission, then tap **Scan Now** again.

## Follow a scan

1. CameraX shows the preview and hands the latest frame to an analysis worker. The worker crops and rotates each frame for MediaPipe, then closes it after processing.
2. MediaPipe tracks face, pose, and hand landmarks. Kotlin normalizes the landmarks and calculates features over rolling windows to match the Python pipeline.
3. Kotlin maps the features to each model's saved input order. A small JNI bridge calls native LightGBM to score each of the seven models on-device. A model gets an unavailable result when its tracking requirements fail.
4. Android streams status and result packets back to Flutter. Instant mode stops at the first window with a threshold crossing and opens the highest-scoring result from that window. Continuous mode displays scores and saves detection events locally.

## Verify behavior

- Run `flutter test` in the camera checkout for Flutter behavior such as the scan controls, threshold handling, and history. The Kotlin/Python parity suite also needs locally generated fixtures and a host native build.
- On a physical phone, check preview and landmark alignment, then move out of frame to check unavailable results. Stop or background the scan and verify that the camera privacy indicator clears.
- Run the camera startup check on a release APK too. Its shrinker rules preserve members MediaPipe accesses at runtime.

[Study notes and source pointers](docs/STUDY_NOTES.md)
