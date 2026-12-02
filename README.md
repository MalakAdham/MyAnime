# MyAnime – Flutter Course Section 6–7

## Project Overview

MyAnime is a Flutter application that uses the Kitsu API to browse, search, and save anime favorites. It supports user registration, login, logout, and separate favorites for each account.

## Part A – API and Release Build

- **A1 – Anime Model:** Implemented a null-safe Anime model with fallback values for missing ratings (`N/A`), images (placeholder), and descriptions (`No description`). Malformed anime records are skipped instead of crashing the application. The average rating is stored as a String, and the episode count is numeric.
- **A2 – API Error Handling:** Centralized API error handling using the first error detail returned by the API (`errors[0].detail`). HTTP 400 and 406 errors are handled with clear messages. The page-size validation was tested using `page[limit]=25`.
- **A3 – Shared Dio Client:** All API services use one shared Dio client configured with the Kitsu API base URL, connection/receive timeouts, and JSON:API headers.
- **A4 – Sparse Fieldsets:** API requests specify the required anime fields using `fields[anime]`. Anime titles use `canonicalTitle` instead of `slug`.
- **A5 – Pagination:** The application loads 20 anime per page, follows `links.next`, prevents duplicate in-flight requests, and stops when there is no next link. It displays a loading indicator while fetching more results and supports pull-to-refresh and retry after pagination errors.
- **A6 – Release Build:** Successfully generated the Android release APK using `flutter build apk --release`.

### A6 – Build Notes

The first release build failed because the C: drive ran out of disk space. Gradle cache transformation files and Flutter build files were cleaned, and dependencies were restored. The release build then completed successfully.

APK output:

`build/app/outputs/flutter-apk/app-release.apk`

The earlier Flutter debug run on Chrome did not require generating an Android release APK. Building an Android APK requires the Android build tools and sufficient disk space.

## Part B – Features

### B1 – Authentication

- Login and signup pages with username and password validation.
- Multiple user accounts.
- Persistent login sessions using `shared_preferences`.
- Logout functionality and GoRouter authentication redirects.
- The application displays the required feedback messages:
  - `Wrong username or password`
  - `Username already exists`
  - `Account created`

### B2 – Search

- Anime search uses the Kitsu API `filter[text]` parameter.
- Search returns matching anime.
- When no matches are found, the application displays the required no-results message.
- Clearing the search restores the normal anime list.

### B3 – Favorites

- Users can add and remove anime using the heart icon.
- Favorite anime IDs are stored separately for each user.
- Favorite anime are fetched from the API in one request using `filter[id]`.
- Removing a favorite updates the UI immediately.
- An empty favorites list displays `No favourites yet`.
- Drawer navigation provides access to Home and Favorites.

**Security note:** Passwords are stored locally in plain text for this educational assignment only. This is not suitable for production applications.

## Part C – Navigation and State

Both Home and Favorites use normal GoRoute routes. No ShellRoute is used.

The Home page includes:

`debugPrint("Home: initState");`

### Test 1 – context.go()

I opened Favorites from Home, removed an anime from Favorites, and returned to Home using `context.go('/home')`.

**1. Did the heart update on Home? Why? What did the console show?**

Yes. The heart was removed from Home as well. The shared FavoritesController notifies listening widgets when the favorites list changes. The console displayed `Home: initState` messages during the navigation and app run. Four occurrences were observed in total during this test run.

### Test 2 – context.push()

I opened Favorites using `context.push('/fav')`, removed an anime from Favorites, and returned using `context.pop()`.

**2. Was the heart still filled after returning to Home? Why? What did the console show?**

No. The heart remained removed after returning to Home. With push/pop, the previous Home page can remain mounted underneath Favorites. Its listener to the shared FavoritesController allows it to receive the favorites update. The console displayed `Home: initState` messages during the run. Seven occurrences were observed in total during this test run.

**3. Which screen was correct, and which one was an old copy?**

The Favorites screen showed the updated favorites list. In the push/pop test, the Home screen underneath was the previously mounted page, rather than necessarily a newly created Home page. However, it displayed the correct updated heart state because it listened to the shared controller.

**4. How could the problem be fixed using setState, callbacks, or reloading data? What was difficult or ugly about this solution?**

The screen could be updated manually using setState, passing callbacks between screens, or reloading favorites whenever the user returns. These approaches require manually coordinating updates between pages and can make the code harder to maintain.

**5. Would this solution scale to 10 screens?**

Manual callbacks and reloading would become difficult to maintain across many screens. A shared state management solution is more suitable because multiple screens can listen to the same source of truth.

## Screenshots

### Home Page

![Home](Screenshots/home.png)

### Search Results

![Search](Screenshots/search.png)

### No Results

![No Results](Screenshots/no_results.png)

### Favorites

![Favorites](Screenshots/favorites.png)

### Login

![Login](Screenshots/login.png)

## Video Demonstration

The video demonstration should cover:

1. Turning off the internet, showing the connection error, pressing Retry, and restoring the connection.
2. Upcoming anime and fallback behavior for missing data, without crashing the application.
3. Searching for anime and displaying the no-results message.
4. Logging in with two different accounts and demonstrating that each account has its own favorites.

## Run the Project

```bash
flutter pub get
flutter run
```

## Build Release APK

```bash
flutter build apk --release
```