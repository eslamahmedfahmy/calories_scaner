<div align="center">

<img src="assets/screenshots/main.png" width="140"/>

# Cal AI

**AI calorie tracker for Android and iOS.** Take a photo of your meal, get calories and macros.

![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?style=flat-square&logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-10B981?style=flat-square)

</div>

## Overview

Cal AI removes manual food logging. You photograph a meal, an AI vision model estimates the calories, protein, carbs and fats, and the app tracks your day against your personal goal.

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

**Home screen with the new weekly chart and PDF export button** (web build of the app, sample data, shown with and without logged meals):

<p align="center">
  <img src="assets/screenshots/web_home.png" width="220"/>
  <img src="assets/screenshots/web_empty.png" width="220"/>
</p>

## Features

- **AI meal recognition:** photo in, nutrition estimate out
- **Daily dashboard:** intake vs. goal, with progress indicators and charts
- **Macro breakdown:** protein, carbs and fats per meal and per day
- **Meal history:** logged meals with timestamps
- **Personalized goals:** onboarding collects your data and sets targets
- **PDF export:** share a PDF report of the selected day's meals and macros

## Tech stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter, Dart |
| State management | Bloc / Cubit |
| Architecture | Feature-first, Clean Architecture, get_it for DI, fpdart for error handling |
| Navigation | go_router |
| AI | Groq API |
| Charts | fl_chart |
| Storage | Shared Preferences |
| Serialization | json_annotation |
| UI | flutter_screenutil, flutter_svg, google_fonts, cached_network_image |

## Project structure

```
lib/
├── main.dart
├── app_widgets/     # shared widgets
├── core/            # DI, networking, errors, utils
├── features/
│   ├── onboarding/
│   └── calories/
├── gen/             # generated assets
└── theme/
```

## Getting started

```bash
git clone https://github.com/eslamahmedfahmy/calories_scaner.git
cd calories_scaner
flutter pub get
flutter run --dart-define=GROQ_API_KEY=your_key_here
```

To try the app in different device frames (debug builds only), add `--dart-define=DEVICE_PREVIEW=true`.

The API key is passed at build time and is never stored in the repo.

> **Security note:** a key passed with `--dart-define` is compiled into the app and can be extracted from a release build. Use a restricted key with a low quota for demos. For a public release, route requests through your own backend instead.

## Author

**Eslam Fahmy** · [LinkedIn](https://www.linkedin.com/in/eslam-ahmed-fahmy-340220202) · eslam50080@yahoo.com

MIT License.
