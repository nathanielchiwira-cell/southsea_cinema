# Southsea Cinema

Southsea Cinema is a Flutter app for browsing a small film catalogue, selecting tickets, and saving bookings locally. It was developed for the University of Portsmouth **Programming Applications and Programming Languages (M30235)** and **User Experience Design and Implementation (M32605)** coursework.

Reference website: [Southsea Cinema](https://southseacinema.savoysystems.co.uk/SouthseaCinema.dll/)

## Features

- Browse the movie catalogue, including poster, synopsis, age rating, screening time, and ticket price.
- Select tickets for a movie and add them to an in-memory basket.
- Review basket totals and remove individual basket entries.
- Check out to save a booking and view booking history.
- Switch between light and dark themes. The app defaults to dark mode and saves the selected theme preference on the device.

## Platform

The run instructions below are for an Android emulator or Android device. The app uses the `sqflite` plugin for its local booking database.

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) with the Android toolchain configured.
- An Android emulator or a physical Android device.
- Git.

For help setting up Flutter, see the [development environment instructions in Worksheet 1](https://manighahrmani.github.io/sandwich_shop/worksheet-1.html#set-up-your-development-environment). Run `flutter doctor -v` to check your local toolchain.

### Fork and clone

Fork [the Southsea Cinema coursework repository](https://github.com/manighahrmani/southsea_cinema), then clone your fork:

```bash
git clone https://github.com/YOUR-USERNAME/southsea_cinema.git
cd southsea_cinema
```

Replace `YOUR-USERNAME` with your GitHub username. You can also use VS Code's **Git: Clone** command and enter your fork's URL.

### Install dependencies

From the project directory, run:

```bash
flutter pub get
```

### Run on Android

Start an Android emulator or connect a device with USB debugging enabled. List available devices and run the app on your Android device:

```bash
flutter devices
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the Android device ID shown by `flutter devices`. If Android is the only connected device, `flutter run` selects it automatically.

## Movie data and poster assets

The home screen loads movie records from `assets/data/movies.json`. Each record contains an `id`, `title`, `synopsis`, `ageRating`, `screeningTime`, `ticketPrice`, and `imagePath`. The current JSON file contains two movie records.

Poster files are stored under `assets/images/`. Both asset directories are declared in `pubspec.yaml`; update that file if you add another asset directory.

## Local data

### Basket and bookings

The basket is held in memory and is cleared when the app process ends. Checkout saves a booking to the local SQLite database managed by `sqflite`. A booking records its number, summary, total, and date. The booking history is ordered by booking number, highest first. A new database is initialized with three example bookings.

### Theme preference

The settings screen's light/dark switch saves the choice on the device using `shared_preferences` and `SharedPreferencesAsync`. If no valid preference has been saved, the app uses dark mode.

## Tests

Run the unit and widget tests with:

```bash
flutter test
```

The tests cover movie data, basket and booking behavior, theme persistence, and widgets. Database tests use an in-memory SQLite database through `sqflite_common_ffi`; theme preference tests use an in-memory preferences store.

### Latest testing results

Starting line coverage was 91.9%. The final measured line coverage was 93.9% (370/394 lines). All 38 tests passed, and `dart analyze` reported no issues.

Temporary defects were used to check that tests detect regressions: a basket-total calculation defect caused a unit test to fail, and a change to the movie-loading error message caused a widget test to fail. Both defects were restored, and the tests passed afterwards.

Coverage gaps remain for database cold-start behavior and some navigation paths.

You can also format and analyze the Dart source with:

```bash
dart format lib test
dart analyze
```

## Project structure

```text
southsea_cinema/
├── assets/
│   ├── data/movies.json       # Movie catalogue
│   └── images/                # Movie posters
├── lib/
│   ├── database/              # SQLite booking history
│   ├── models/                # Movie, basket, and booking models
│   ├── repositories/          # Movie, basket, and settings data access
│   ├── views/                 # Home, movie listing, basket, and settings
│   ├── widgets/               # Reusable UI components
│   ├── constants.dart         # Shared colors, text styles, and app title
│   └── main.dart              # App themes and route setup
├── test/                      # Unit and widget tests
└── pubspec.yaml               # Dependencies and asset declarations
```

## Coursework and assessment

This coursework is Item 1 of the module and is worth 50% of the overall module mark. Item 1 is assessed as a portfolio of five live in-person demos during timetabled practical sessions. Every two worksheets prepare you for one demo (for example, Worksheets 1 and 2 prepare you for Demo 1). Only your best four demo marks count towards Item 1, with each counted demo worth 25% of Item 1 (12.5% of the overall module mark). Each demo is marked on functionality (9%), code quality (8%), and your understanding through two questions about your own code (8%).

Assessment takes place across five two-week demo windows (Weeks 1 and 2, Weeks 3 and 4, Weeks 5 and 6, Weeks 7 and 8, and Weeks 9 and 10). Three rules apply:

- You can perform at most one demo in any demo window.
- Demos must be completed in order. You cannot skip ahead to a later demo if you have missed an earlier one, because each stage builds on the previous codebase.
- Missing one demo window carries no mark penalty because only your best four demo marks count. Missing two or more windows reduces the number of demos you can complete.

For the full mark breakdown, the missed-demo rules, and how Extenuating Circumstances affect Item 1, read the [Assessment Guide](https://portdotacdotuk-my.sharepoint.com/:w:/g/personal/mani_ghahremani_port_ac_uk/IQC9nZoNwb2jT40MnFQPZWVvAVdTK2PGBmZ8jPff30RRyPc). Demo dates and requirements are listed on the [Flutter Course homepage](https://manighahrmani.github.io/sandwich_shop/).

## Extenuating circumstances

If external events affect your study for more than one to two weeks (such as physical or mental illness, family issues, problems with accommodation, or laptop breakdown), submit an [Extenuating Circumstances Form (ECF)](https://myport.port.ac.uk/my-course/exams/extenuating-circumstances#apply) with supporting evidence as soon as you can.

Once your ECF is approved, email [Mani Ghahremani](mailto:mani.ghahremani@port.ac.uk). Please still attend practical sessions and complete as many demos as possible during term time. ECFs apply to the whole of Item 1 (the entire Flutter Coursework, 50% of the module) rather than individual demos. See the [Assessment Guide](https://portdotacdotuk-my.sharepoint.com/:w:/g/personal/mani_ghahremani_port_ac_uk/IQC9nZoNwb2jT40MnFQPZWVvAVdTK2PGBmZ8jPff30RRyPc) for the full ECF rules.

## Submission and demonstrations

Submit the link to your public forked repository on Moodle before the first demo. You are not submitting a zip file or a copy of the source code. Test that your repository is public by opening its URL in a private/incognito browser window.

Before a demo, check that the app runs from your clone:

```bash
flutter pub get
flutter devices
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the ID of the Android device you are using. If it is the only connected device, `flutter run` selects it automatically.

## Help with coursework

If you have questions or encounter issues, use the [Discord guide](https://portdotacdotuk-my.sharepoint.com/:p:/g/personal/mani_ghahremani_port_ac_uk/IQCMJP6IiR_bQoYUMdXJSRDYAWnajEALZYEXFZyrJkHS1QU) to find the dedicated Discord channel and ask for help. Before posting, check existing posts to see whether your question has already been answered. You can also attend your timetabled practical sessions for face-to-face support from teaching staff.
