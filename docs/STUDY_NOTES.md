# Calm Kaba study notes

`main` is the Flutter prototype. Its [detection service](../lib/services/detection_service.dart) uses a timer to emit simulated results. The camera and model walkthrough below follows the [camera integration snapshot](https://github.com/Vinzy0/calm-kaba/tree/2faeb3e0a7ff0141d462d54f761677c60f0292cd). Vince owned the mobile integration and UI. His teammates trained the models.

## How the data flows

1. Tapping **Scan Now** starts in Flutter. The detection service sends a start request to Android through a Flutter method channel. `MainActivity` receives it and delegates to the native camera view. [Detection service][service] · [MainActivity][activity]
2. `CameraPanel` takes the newest CameraX frame, crops and rotates it, and passes it to MediaPipe. MediaPipe returns landmarks, which are measured points on the face, body, and hands. [CameraPanel][camera]
3. `LandmarkAdapter` puts those outputs into the form expected by the Python pipeline. `LiveWindow` collects time-stamped observations. `FeatureEngine` resamples them onto a regular time grid and computes model inputs such as motion statistics. [FeatureEngine][features]
4. `ModelBank` reads the model manifest, checks asset hashes, and builds each model's input array in its saved feature order. For a window with enough tracking, Kotlin calls LightGBM through JNI, the interface between JVM code and native C++. [ModelBank][models] · [JNI bridge][jni]
5. Android sends status and results to Flutter through an event channel. Instant mode stops scanning and opens a result. Continuous mode shows window scores and uses a rearm rule to avoid repeatedly logging a sustained detection. `LogService` stores those events on the device. [Detection service][service] · [LogService][logs]

## The three hardest parts

1. **Keeping landmarks aligned with the preview.** Analysis and preview share a crop, and frames are rotated upright for tracking. Front-camera mirroring is applied for display. Hand assignment uses distance to the pose wrists to keep left and right consistent. [CameraPanel][camera] · [FeatureEngine][features]
2. **Matching the Python feature contract.** Training and mobile inference need the same feature names, order, interpolation, and treatment of missing values. The parity tests compare adapter outputs and features on the same inputs, then check scores through the native bridge. [FeatureEngine][features] · [Parity tests][parity]
3. **Handling live gaps and stopping cleanly.** Camera observations can arrive unevenly or miss relevant anatomy. A long gap resets the rolling window, and insufficient coverage makes a result unavailable. Stopping unbinds the camera and changes the scan ID so queued updates from the old scan are dropped. [CameraPanel][camera] · [ModelBank][models]

## Ten interview questions

1. **What did you own?** I owned the Flutter UI, Android camera integration, Kotlin feature extraction, on-device inference, and parity tests. My teammates trained the models.
2. **Why use Flutter and Kotlin together?** Flutter owns screens and navigation. Kotlin owns CameraX, MediaPipe, and the Android-side feature and model pipeline.
3. **How does Flutter talk to Android?** A method channel sends commands like start and stop. An event channel carries ongoing status and results back to Flutter.
4. **Why use windows of landmarks?** A single frame shows a position. A window can describe how that position changes over time, which helps capture behaviors like tremor.
5. **Why keep only the latest frame?** When analysis is busy, CameraX can drop older frames so the worker can pick up a recent one instead of working through a growing queue.
6. **Why seven classifiers?** Each model scores one behavior. The app applies a threshold to each score, so several behaviors can qualify in the same window.
7. **What happens when tracking is lost?** The app can report an unavailable score for the affected behavior. After a long interruption, the window starts fresh.
8. **What do parity tests tell you?** Given the same inputs, they check whether the Android pipeline matches the Python features and scores within tolerance. Live camera performance and clinical validity require separate evidence.
9. **What went wrong with calibration?** In a later experiment, AI-assisted code reused a baseline across scans. Recalibrating each scan brought inference back in line with the training setup. [Implementation][calibration-start] · [Fix][calibration-fix]
10. **What would you test by hand?** I'd run the release APK on a phone, check overlays while moving and rotating, then confirm that lost tracking shows an unavailable result and that backgrounding releases the camera.

[activity]: https://github.com/Vinzy0/calm-kaba/blob/2faeb3e0a7ff0141d462d54f761677c60f0292cd/android/app/src/main/kotlin/com/example/thesis_anxiety/MainActivity.kt
[camera]: https://github.com/Vinzy0/calm-kaba/blob/2faeb3e0a7ff0141d462d54f761677c60f0292cd/android/app/src/main/kotlin/com/example/thesis_anxiety/CameraPanel.kt
[features]: https://github.com/Vinzy0/calm-kaba/blob/2faeb3e0a7ff0141d462d54f761677c60f0292cd/android/app/src/main/kotlin/com/example/thesis_anxiety/FeatureEngine.kt
[models]: https://github.com/Vinzy0/calm-kaba/blob/2faeb3e0a7ff0141d462d54f761677c60f0292cd/android/app/src/main/kotlin/com/example/thesis_anxiety/ModelBank.kt
[jni]: https://github.com/Vinzy0/calm-kaba/blob/2faeb3e0a7ff0141d462d54f761677c60f0292cd/android/app/src/main/cpp/bridge.cpp
[service]: https://github.com/Vinzy0/calm-kaba/blob/2faeb3e0a7ff0141d462d54f761677c60f0292cd/lib/services/detection_service.dart
[logs]: https://github.com/Vinzy0/calm-kaba/blob/2faeb3e0a7ff0141d462d54f761677c60f0292cd/lib/services/log_service.dart
[parity]: https://github.com/Vinzy0/calm-kaba/blob/2faeb3e0a7ff0141d462d54f761677c60f0292cd/android/app/src/test/kotlin/com/example/thesis_anxiety/PipelineParityTest.kt
[calibration-start]: https://github.com/Vinzy0/calm-kaba/commit/3d8caf9
[calibration-fix]: https://github.com/Vinzy0/calm-kaba/commit/ae65213
