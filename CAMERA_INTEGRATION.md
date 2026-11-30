# Android camera and model integration

This guide covers the live camera build on `main` in the public Calm Kaba portfolio repository.

## Run the camera build

Use PowerShell with Flutter 3.38.3, the Android SDK (API 36), JDK 17, Android NDK 28.2.13676358, and CMake 3.22.1. Connect an Android phone running Android 7.0 or later, or start an emulator with a camera configured.

```powershell
git clone https://github.com/Vinzy0/calm-kaba.git
cd calm-kaba
./tools/setup_native.ps1
flutter pub get
flutter devices
flutter run
```

The [setup script](tools/setup_native.ps1) fetches the pinned LightGBM 4.7.0 source and its native dependencies. The app bundles the exported models, tracking assets, and fonts. Scoring runs offline. Gradle pins CameraX 1.4.2 and MediaPipe Tasks Vision 0.10.33. The native bridge is linked for 16 KB page alignment.

On Home, tap **Scan Now**, grant camera permission, then tap **Scan Now** again. The launcher label is `thesis_anxiety`. If permission is denied, the app points to Android Settings.

For APKs, run `flutter build apk --debug --split-per-abi` or `flutter build apk --release`. Outputs are under `build/app/outputs/flutter-apk/`. For debug builds, choose the APK for your device architecture: `arm64-v8a`, `armeabi-v7a`, or `x86_64`.

## Follow a scan

1. CameraX shares a crop between the preview and analysis and gives a single worker the latest frame. The worker crops and rotates frames for MediaPipe and closes them after processing. Front-camera mirroring applies to the display.
2. MediaPipe tracks face, pose, and hand landmarks. The face tracker also returns blendshape scores and a 4 × 4 transform. Kotlin converts the packed transform to row order and assigns hands by distance to the pose wrists before extracting features.
3. After one second of settling, Kotlin scores rolling four-second windows every two seconds. It resamples to 30 Hz for feature extraction and calculates tracking coverage and FPS from actual observations. A gap over 500 ms resets the window. Results require at least 8 processed FPS and tracking of the relevant anatomy in at least half of the observations. Valid tremor scores below 20 processed FPS carry a warning.
4. Kotlin maps the features to each model's saved input order. A small JNI bridge calls native LightGBM to score seven independent classifiers on-device. Each uses an 822-feature schema and a threshold of 0.5 from the manifest. Model and tracking-asset checksums are verified at startup.
5. Android streams status and results back to Flutter. Instant mode stops at the first window with a threshold crossing and opens the highest qualifying result. Continuous mode shows the scores and stores detection events locally.

The feature pipeline follows the Python adapter's handling of missing values, endpoint-clamped interpolation, population standard deviation, and linear percentiles. It applies a Hann window, excludes the DC component, and calculates power in the 0.15 to 0.8 Hz, 0.8 to 3.0 Hz, and 3.0 to 9.0 Hz bands. The upper endpoint is inclusive for the tremor band. The [exporter](tools/export_pipeline.py) uses LightGBM's `booster_.save_model` to preserve the trained trees.

Continuous mode logs a behavior once per sustained episode. It can log it again after two consecutive valid below-threshold windows and at least 30 seconds since the previous event. Unavailable tracking resets the count of below-threshold windows. History writes are serialized, and older entries remain readable. **Your Log** can export or clear local records, which include the symptom, timestamp, score, threshold, and model run.

Camera frames and landmark windows stay in memory. Stopping, leaving Home, rotating, or backgrounding the app releases the camera and discards pending results. Restarting begins a fresh window.

## Verify behavior

- Run `flutter analyze` and `flutter test` from the repository root. Flutter tests cover scan controls, threshold handling, history writes, and the result page on a small screen.
- [Kotlin/Python parity tests](android/app/src/test/kotlin/com/example/thesis_anxiety/PipelineParityTest.kt) compare landmark adaptation, window features, and native scores against Python. They also check window reset and unavailable tracking. On Windows, build the app's [CMake project](android/app/src/main/cpp/CMakeLists.txt) with MSVC and the JDK's JNI headers, put `calm_lgbm.dll` in `.verification/native-host/Release/`, then run `./gradlew.bat app:testDebugUnitTest` from `android/`.
- [Android instrumentation](android/app/src/androidTest/kotlin/com/example/thesis_anxiety/DevicePipelineTest.kt) runs feature and JNI parity checks on Android and compares Android MediaPipe outputs against Python on public reference images. With the local training project's Python environment, run `python tools/create_landmark_reference.py --python-project <path-to-training-project>` after generating the parity fixtures. From `android/`, run `./gradlew.bat app:assembleDebug app:assembleDebugAndroidTest`. Install both APKs and run `com.example.thesis_anxiety.DevicePipelineTest` with AndroidJUnitRunner.

The standard app build uses the assets in Git. Regenerating exports and parity fixtures requires the separate local training run and `tools/export_pipeline.py --python-project <path-to-training-project>`. Keep recorded fixtures and verification output in the ignored `android/app/src/test/resources/parity/` and `.verification/` directories. Keep participant data out of Git and out of shared APKs.

## Phone smoke test

1. Start a scan from a release APK and confirm the preview opens. The [R8 rules](android/app/proguard-rules.pro) preserve protobuf fields, MediaPipe JNI callbacks, and Flogger call frames used at runtime. Camera failures log under `CalmCamera`.
2. Check moving face, body, and hand overlays. Rotate the phone, restart the scan, and check alignment again. Move out of frame to check unavailable guidance.
3. In Instant mode, a qualifying score should open a result and release the camera. In Continuous mode, check the displayed scores, then stop and confirm that a sustained detection produced one history entry. Restart the app to check history persistence.
4. Leave Home or background the app while scanning. Confirm the camera privacy indicator clears and returning requires starting a fresh scan. Repeat camera scoring with airplane mode enabled.

Parity checks measure agreement on shared inputs. A physical phone is needed to assess live tracking, preview alignment, and sustained frame rate across camera and lighting conditions. Model scores describe observed behaviors for screening and education.

[Study notes and source pointers](docs/STUDY_NOTES.md)
