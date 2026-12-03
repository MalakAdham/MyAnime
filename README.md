# MyAnime 🎌

A Flutter anime application built using the Kitsu API. The app allows users to browse anime, search for titles, manage personal favorites, and create separate user accounts.

## Project Overview

MyAnime is a Flutter application developed as part of the Flutter course assignment.

The application demonstrates:
- REST API integration using Dio.
- Null-safe JSON parsing and data models.
- API error handling.
- Pagination and infinite scrolling.
- Anime search and filtering.
- User authentication and persistent local storage.
- User-specific favorites.
- Navigation using GoRouter.

## Technologies Used

- Flutter & Dart
- Dio
- Kitsu REST API
- SharedPreferences
- GoRouter

---

# Part A — API Integration and Data Handling

## A1. Null-Safe Anime Model

The Anime model safely handles missing or null API values.

Fallback values:
- Missing title: `N/A`
- Missing description: `No description`
- Missing rating: `N/A`
- Missing image: A placeholder image is displayed.
- Missing episode count: `null`

The model also uses the correct data types:
- `averageRating` is stored as a `String`.
- `episodeCount` is stored as an `int?`.

Malformed anime items are skipped instead of crashing the application.

## A2. API Error Handling

A custom `ApiException` class is used to translate Dio errors into clear messages.

The application handles:
- No internet connection.
- Connection timeout.
- Bad HTTP responses.
- Unexpected response formats.
- Server errors.

For API errors, the application reads the error details from:

`errors[0].detail`

For example, requesting 25 items using:

`page[limit]=25`

returns the API error:

`Limit exceeds maximum page size of 20.`

The application handles this response without crashing.

## A3. Single Dio Client

The application uses one shared Dio client through `ApiClient`.

This keeps the API configuration in one place, including:
- Base URL.
- Connection timeout.
- Send timeout.
- Receive timeout.
- Request headers.

All API requests use the same configured client.

## A4. Sparse Fieldsets

The application uses:

`fields[anime]`

to request only the anime attributes needed by the application.

The requested fields include:
- `canonicalTitle`
- `synopsis`
- `averageRating`
- `episodeCount`
- `coverImage`
- `posterImage`

This reduces unnecessary response data.

## A5. Pagination

Pagination is implemented using the API's `links.next` value.

Features include:
- Maximum page size of 20 items.
- Loading additional anime when scrolling.
- Preventing duplicate pagination requests.
- Stopping when no next page is available.
- Showing a loading indicator while fetching more data.
- Pull-to-refresh.
- Retry support when loading a later page fails.

The application uses the API-provided next URL to retrieve subsequent pages.

## Upcoming Anime

The application supports filtering upcoming anime using:

`filter[status]=upcoming`

The user can switch between:
- All Anime
- Upcoming

The same null-safe model and fallback handling are used for upcoming anime.

### A6. Release APK

The release APK was generated using:

```bash
flutter build apk --release
```

Output location:

`build/app/outputs/flutter-apk/app-release.apk`

**Problem and Solution**

The `INTERNET` permission was missing from the main Android manifest:

`android/app/src/main/AndroidManifest.xml`

The Debug build worked because Flutter's debug manifest provides the INTERNET permission during manifest merging. However, the main manifest did not declare this permission, so it needed to be added to ensure internet access in the Release build.

The following permission was added directly inside the main `manifest` element, before the `application` element:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

This ensures that the Release build has the required permission to access the internet.
# Part B — Application Features

The application contains three main screens:

1. Login
2. Home
3. Favourites

## B1. Authentication

The application supports:
- User registration.
- User login.
- User logout.
- Input validation.
- Multiple user accounts.
- Persistent login using SharedPreferences.
- Navigation redirects using GoRouter.

Each account has its own favorites.

Example validation messages:
- `Username already exists`
- `Wrong username or password`
- `Account created`

## B2. Search

The Home screen includes anime search functionality.

Search requests use:

`filter[text]`

Features:
- Search for anime by title.
- Display matching results.
- Show a No Results message when nothing matches.
- Clear the search field to return to the full anime list.

## B3. Favorites

Users can add and remove anime from their favorites.

Features:
- Favorites are stored separately for each user.
- Favorite anime IDs are saved locally.
- All favorite anime are loaded using a single API request.
- Users can remove favorites immediately.
- An empty state is displayed when there are no favorites.
- The Drawer provides navigation between Home and Favourites.

---


## Part C: Navigation and State Management

### Question 1: Why did the Home heart update in Test 1, and what happened in the console?

Using `context.go("/fav")` replaces the current route. When returning with `context.go("/home")`, a new Home page is created, so its `initState()` runs again. The console prints `Home: initState` again.

### Question 2: Why did the Home heart remain filled in Test 2, and what happened in the console?

With the current implementation, the Home heart should update instead of remaining filled. Although `context.push("/fav")` keeps the Home page mounted, each `AnimeCard` listens to `favoritesController`. When a favorite is removed, `notifyListeners()` triggers `setState()` and updates the heart. Home's `initState()` does not run again when returning with `context.pop()`.

### Question 3: Which screen showed the correct favorites, and which showed an old copy?

Both screens should show the updated favorite state. The Favourites page listens to `favoritesController` and removes the unfavorited anime from its list. The Home page's `AnimeCard` widgets also listen to the controller and update their hearts. Therefore, neither screen should show an outdated favorite state.

### Question 4: How could Test 2 be fixed using setState, a callback, or reloading? What would be difficult or ugly?

If the Home page did not listen to favorite changes, it could reload the favorites when returning from the Favourites page, or receive an update through a callback. However, this would require manually managing communication between pages. A shared `ChangeNotifier` provides a cleaner solution because interested widgets can listen to the same controller.

### Question 5: Would the same fix scale to 10 screens? Why?

Yes. A shared `ChangeNotifier` scales better than passing callbacks between many screens. Any screen or widget that listens to the controller can update when the favorites change, without requiring direct communication between all screens.

# Screenshots

The following screenshots demonstrate the application's main screens and functionality.

## Home
![Home](Screenshots/home.png)

## Search
![Search](Screenshots/search.png)

## No Results
![No Results](Screenshots/no_results.png)

## Favourites
![Favourites](Screenshots/favorites.png)

## Login
![Login](Screenshots/login.png)


## Demo Video

A screen recording demonstrating the required application scenarios:

**[MyAnime Demo Video](https://drive.google.com/file/d/1zJg26TI5ejgfCKXy7pizJM8oCtKtvA_M/view?usp=drivesdk)**

The video demonstrates:
1. No internet connection, error message, and Retry.
2. Upcoming anime loading and fallback handling.
3. Searching for an anime with no results.
4. Two different accounts with separate favorites.

---

# How to Run the Project

Make sure Flutter and Dart are installed.

Clone the repository:

```bash
git clone https://github.com/MalakAdham/MyAnime.git
```

Open the project directory:

```bash
cd MyAnime
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

To check the code:

```bash
flutter analyze
```

To build the release APK:

```bash
flutter build apk --release
```

---

# Repository

GitHub: https://github.com/MalakAdham/MyAnime

**Developed using Flutter and Dart.**
