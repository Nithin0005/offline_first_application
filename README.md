 **Flutter User & Movie App**

 Description

This is a Flutter application that displays a paginated list of users fetched from an API, allows adding users with offline support, and provides a movie browsing experience with bookmarking functionality.

The app follows **Clean Architecture** and uses **BLoC** for state management, ensuring scalability and maintainability.


##  Features

* User list with pagination (infinite scroll)
* Add user functionality (online + offline support)
* Movie list with pagination
* Movie detail screen
* Offline bookmarking linked to users
* Automatic data sync when internet is restored
* Network failure handling with retry mechanism



##  Architecture

* Clean Architecture (Data, Domain, Presentation)
* BLoC for state management
* Dependency Injection using get_it



##  Tech Stack

* Flutter (Dart)
* BLoC
* Dio (API calls)
* Hive / Drift (Local storage)
* WorkManager (background sync)


##  APIs Used

* Users API: https://reqres.in/
* Movies API: https://www.themoviedb.org/


##  Assumptions & Considerations

* Reqres API returns a fixed number of users per page
* Pagination is handled using page number tracking
* Offline users are stored locally and synced when internet is available
* Movie bookmarking is linked to a specific user
* Network failures are handled gracefully without crashing the app
* Retry mechanism is implemented with exponential backoff
* TMDB API key is required and should be configured before running the app


## ▶ How to Run

Open the Project Folder in VS Code/Android Studio and follow the below steps 
1.flutter pub get
2.flutter run

