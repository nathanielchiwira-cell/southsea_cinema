# Southsea Cinema

A Flutter application for browsing films, selecting tickets and storing bookings locally on an Android device.

## Features

- Browse films with posters, synopses, age ratings, screening times and ticket prices.
- Select a ticket quantity and add tickets to a basket.
- Review ticket quantities and totals, and remove basket entries.
- Save completed bookings and view booking history.
- Switch between light and dark themes, with the selected preference saved between sessions.

## Requirements

- Flutter SDK with the Android toolchain configured.
- An Android emulator or physical Android device.
- Git.

Check your development environment:

```bash
flutter doctor -v
```

## Installation

Clone this repository using its GitHub URL:

```bash
git clone <repository-url>
cd southsea_cinema
flutter pub get
```

Replace `<repository-url>` with this repository's clone URL.

## Running the app

Start an Android emulator or connect an Android device with USB debugging enabled.

List connected devices:

```bash
flutter devices
```

Run the app using the Android device ID:

```bash
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the ID reported by `flutter devices`.

For debugging in VS Code, select the Android device and choose **Run → Start Debugging**.

## Project structure

| Location | Responsibility |
| --- | --- |
| `assets/data/movies.json` | Bundled movie catalogue |
| `assets/images/` | Movie posters |
| `lib/database/` | SQLite database creation and booking operations |
| `lib/models/` | Movie, basket item and booking models |
| `lib/repositories/` | Movie, basket and settings data access |
| `lib/views/` | Home, movie details, basket and settings screens |
| `lib/widgets/` | Reusable interface components |
| `lib/constants.dart` | Shared colours, text styles and application title |
| `lib/main.dart` | Application startup, themes and routes |
| `test/` | Automated tests |
| `pubspec.yaml` | Dependencies and asset declarations |

## Data storage

### Movie catalogue

The home screen loads films from `assets/data/movies.json`.

Each movie record contains:

- `id`
- `title`
- `synopsis`
- `ageRating`
- `screeningTime`
- `ticketPrice`
- `imagePath`

To update the catalogue, edit the JSON file and place any required posters in `assets/images/`. Ensure image paths match the asset filenames.

Assets are registered in `pubspec.yaml`. Register any additional asset directories there.

### Basket

`BasketRepository` holds the current basket in memory. It manages basket entries and calculates ticket quantities and totals.

The basket does not persist after the application process ends.

### Bookings

Completed bookings are stored locally in `cinema_data.db` using SQLite through the `sqflite` package.

The `bookings` table contains:

| Column | Type | Purpose |
| --- | --- | --- |
| `id` | INTEGER | Automatically generated primary key |
| `booking_number` | INTEGER | Customer-facing booking reference |
| `summary` | TEXT | Description of the selected films and quantities |
| `total` | REAL | Total booking price |
| `date` | TEXT | Formatted booking date and time |

The `Booking` model provides `toMap()` and `fromMap()` methods for conversion between Dart objects and database rows.

Checkout saves the booking before clearing the basket. If saving fails, the basket is retained and an error message is displayed.

Booking history is ordered by booking number, highest first. A newly created database includes three example bookings.

### Theme preference

`SettingsRepository` uses `SharedPreferencesAsync` from the `shared_preferences` package to save and load the selected theme.

The application defaults to dark mode when no valid preference is available.

## Testing

Run the automated tests:

```bash
flutter test
```

Tests cover:

- Movie models and catalogue loading.
- Basket calculations and item removal.
- Booking model conversion and database operations.
- Checkout success and failure.
- Booking history and loading errors.
- Theme preference storage and interface updates.
- Widget rendering and interactions.

Database tests use an in-memory SQLite database through `sqflite_common_ffi`. Theme preference tests use an in-memory preferences store.

### Coverage

Generate line coverage:

```bash
flutter test --coverage
```

Coverage results are written to `coverage/lcov.info`.

The last recorded validation results were:

| Check | Result |
| --- | --- |
| Automated tests | 38 passed |
| Line coverage | 93.9% — 370 of 394 executable lines |
| Static analysis | No issues reported |

Known coverage gaps include database cold-start behaviour and some navigation paths. These figures describe the recorded run and should be updated after further changes.

## Code quality

Format the Dart source and run static analysis:

```bash
dart format lib test
flutter analyze
```

Run formatting, analysis and relevant tests before submitting changes.

## Limitations

- The documented runtime target is Android.
- Checkout records bookings locally; it does not process payments or reserve seats with an external cinema service.
- Bookings and preferences are stored on the device, with no account synchronisation.
- Clearing application data or uninstalling the app removes its local data.
- Ticket details are stored as a booking summary rather than separate booking-item records.
