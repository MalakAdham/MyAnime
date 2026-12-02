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

## A6. Release APK

The release APK was successfully generated using:

`flutter build apk --release`

Output location:

`build/app/outputs/flutter-apk/app-release.apk`

### Problem and Solution

During the release build process, the build initially encountered a storage-space problem because the available space on the C: drive was insufficient.

The issue was resolved by freeing disk space and running the release build again.

The release APK was generated successfully afterward.

The application could run in Debug mode, but generating a Release APK required additional build resources and storage.

---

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


# Part C — Navigation and State Management

## 1. context.go()

`context.go()` navigates to a new route and replaces the current navigation stack.

It is useful when switching between main application screens or redirecting users after authentication.

## 2. context.push()

`context.push()` adds a new route on top of the current route.

The previous route remains in the navigation stack.

## 3. context.pop()

`context.pop()` removes the current route and returns to the previous route.

## 4. Difference Between go and push

- `go()` replaces the current navigation location.
- `push()` adds another route to the navigation stack.
- `pop()` returns to the previous route.

## 5. Navigation Testing

### Question 1: Why was the Home heart updated in Test 1?

When `context.go("/fav")` was used, the navigation stack was replaced.
Returning with `context.go("/home")` created a new Home page.
Its `initState()` ran again, and the favorites were loaded again.
The console showed 4 Home `initState()` calls during the first test.

### Question 2: Why was the Home heart still filled in Test 2?

`context.push("/fav")` kept the existing Home page in the navigation stack.
After removing the anime from Favourites and returning with `context.pop()`, Home was not recreated.
Its old local state remained, so the heart still appeared filled.
The console showed 7 Home `initState()` calls after the additional navigation test.

### Question 3: Which screen had the correct favorites?

The Favourites screen showed the correct updated favorites because the anime had been removed there.
The Home screen showed an old copy of the favorites because its local state had not been refreshed.
This demonstrates how two screens can display different copies of the same data.

### Question 4: How can Test 2 be fixed?

One solution is to reload the favorites when returning from the Favourites page.
Another solution is to return a result or use a callback to notify Home that the favorites changed.
Home can then update its state using `setState()` or reload the data.
This works, but requires manually coordinating updates between screens.

### Question 5: Would this solution work well with 10 screens?

It would become difficult to maintain.
Every screen displaying favorites would need to be notified and updated correctly.
Adding more screens would require more callbacks, reloads, and coordination.
A shared state solution would be more suitable for a larger application.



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

**[MyAnime Demo Video](https://drive.google.com/file/d/1zJg26TI5ejgfCKXy7pizJM8oCtKtvA_M/view?usp=sharing)**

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