<div align="center">

<img src="assets/screenshots/main.png" width="140"/>

# Cal AI

**AI calorie tracker for Android and iOS.** Photograph a meal, get calories and macros, correct the estimate, log it.

![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?style=flat-square&logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)
![Flutter CI](https://github.com/eslamahmedfahmy/calories_scaner/actions/workflows/flutter.yml/badge.svg)

</div>

## Overview

Cal AI removes manual food logging. You photograph a meal, a vision model estimates the food, how much of it is on the plate and its macros, and you check the numbers before anything is saved. Packaged food can be scanned by barcode instead. Everything stays on the device.

## How a scan works

1. The photo is compressed and sent to Groq's vision model with one prompt: name the food, estimate the portion in grams, give nutrition per 100 g as JSON.
2. The app scales those per-100 g values to the portion and shows an editable card: name, grams, calories, protein, carbs, fat.
3. Changing the portion rescales the macros, so the numbers stay consistent with each other.
4. Nothing is saved until you tap **Add to log**. A wrong estimate costs one tap, not a wrong day.

Packaged food skips the model entirely: the barcode goes to Open Food Facts, which returns published nutrition per 100 g, and the same portion control applies.

## Screenshots

<table>
  <tr>
    <th align="center">Onboarding</th>
    <th align="center">Calorie Log & Tracking</th>
  </tr>
  <tr>
    <td align="center">
      <img src="assets/screenshots/o1.png" width="140"/>
      <img src="assets/screenshots/o2.png" width="140"/>
      <img src="assets/screenshots/o3.png" width="140"/>
      <br/>
      <img src="assets/screenshots/o4.png" width="140"/>
      <img src="assets/screenshots/o5.png" width="140"/>
      <img src="assets/screenshots/o6.png" width="140"/>
    </td>
    <td align="center">
      <img src="assets/screenshots/h1.png" width="140"/>
      <img src="assets/screenshots/h2.png" width="140"/>
      <br/>
      <img src="assets/screenshots/h3.png" width="140"/>
      <img src="assets/screenshots/h4.png" width="140"/>
    </td>
  </tr>
</table>

<!-- Scan screens and the demo GIF go here once they are captured:
     <p align="center">
       <img src="assets/screenshots/scan_result.png" width="220"/>
       <img src="assets/screenshots/scan.gif" width="220"/>
     </p>
-->

## Features

- **AI meal recognition:** photo in, an estimate of the food, the portion and the macros out
- **Correct it before it counts:** name, grams and every macro are editable, and the portion rescales them
- **Barcode logging:** packaged food from Open Food Facts, no key needed
- **Daily dashboard:** intake against your goal, with progress rings and macros
- **Weekly chart:** the last seven days of calories
- **Meal history:** every logged meal, editable and deletable
- **Personalized goals:** onboarding collects your data and sets targets
- **PDF export:** a day's meals and macros as a PDF you can share

## Tech stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter, Dart |
| State management | Bloc / Cubit |
| Architecture | Feature-first, Clean Architecture, get_it for DI, fpdart for error handling |
| Navigation | go_router |
| AI | Groq vision model (`meta-llama/llama-4-scout-17b-16e-instruct`) |
| Barcodes | mobile_scanner, Open Food Facts API |
| Secrets | flutter_secure_storage |
| Charts | fl_chart |
| Storage | Shared Preferences |
| Serialization | json_annotation |
| UI | flutter_screenutil, flutter_svg, google_fonts, cached_network_image |

## Project structure

```
lib/
├── main.dart
├── app_widgets/     # shared widgets
├── core/            # DI, networking, errors, routing, secrets, utils
├── features/
│   ├── onboarding/
│   ├── calories/
│   ├── barcode/
│   └── settings/
├── gen/             # generated assets
└── theme/
```

## Getting started

```bash
git clone https://github.com/eslamahmedfahmy/calories_scaner.git
cd calories_scaner
flutter pub get
flutter run
```

The app ships with no API key. Scanning needs a Groq key, which is free: open **Settings** in the app, tap **Get a free key**, and paste it. The key is stored in the device's secure storage and sent only to Groq, in the scan request itself. There is no backend, and the key can be removed from the same screen at any time.

For your own builds you can skip the settings step and compile a key in:

```bash
flutter run --dart-define=GROQ_API_KEY=your_key_here
```

> **Security note:** a key passed with `--dart-define` is compiled into the app and can be extracted from a release build. Use a restricted key with a low quota, and never ship a build with your key to anyone else. Anyone using the app should bring their own key.

To try the app in different device frames (debug builds only), add `--dart-define=DEVICE_PREVIEW=true`.

## Where your key and your data live

- The Groq key lives in `flutter_secure_storage`: the Android keystore, the iOS keychain, or the browser's encrypted storage on the web build.
- Meals live in `SharedPreferences`, on the device. Nothing syncs.
- The only thing that leaves the app is the photo you choose to scan, sent to Groq, and a barcode you scan, sent to Open Food Facts.

## Tests and CI

```bash
flutter analyze
flutter test
```

66 tests cover the domain, the repositories, the Groq response parsing (including a model that answers with plain numbers or per-100 g values), the Open Food Facts client, the cubits and the widgets. CI runs analyze and tests on every push, then builds a release APK as an artifact.

## Attribution

Product data comes from [Open Food Facts](https://world.openfoodfacts.org/), available under the Open Database License. Nutrition estimates come from Groq's vision model and are approximations, not measurements.

## Author

**Eslam Fahmy** · [LinkedIn](https://www.linkedin.com/in/eslam-ahmed-fahmy-340220202) · eslam50080@yahoo.com

MIT License.
