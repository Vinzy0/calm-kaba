<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-dark.svg">
  <img src="docs/readme/hero-light.svg" alt="Calm Kaba screens anxiety-related behaviors on-device. Built with Flutter, Kotlin, and LightGBM." width="100%">
</picture>

I built the Android app for our team thesis project, including the Flutter UI, camera integration, Kotlin feature pipeline, on-device inference, and Kotlin/Python parity tests. My teammates trained the models.

## Run it

The [Android build guide](CAMERA_INTEGRATION.md) covers toolchain setup, building the live camera app from `main`, and running it on a phone or emulator.

## How it works

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/how-it-works-dark.svg">
  <img src="docs/readme/how-it-works-light.svg" alt="CameraX captures frames and MediaPipe tracks landmarks. Kotlin builds features from rolling windows. Seven LightGBM models score behaviors on-device. The app shows a score or an unavailable result." width="100%">
</picture>

Camera frames stay in memory, and I checked Kotlin features and native predictions against the Python pipeline. The app is for screening and education and includes symptom information and coping exercises.

## Lessons learned

During development, an early version reused one calibration baseline across every scan. I changed it to recalibrate each scan, matching how the training data was collected. [Before](https://github.com/Vinzy0/calm-kaba/commit/3d8caf9) · [Fix](https://github.com/Vinzy0/calm-kaba/commit/ae65213)

## Symptoms List

<img src="flutter_01.png" alt="Calm Kaba Symptoms List screen with symptom cards and bottom navigation" width="240">
