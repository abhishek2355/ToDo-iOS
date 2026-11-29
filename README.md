# ToDo iOS

A SwiftUI task planner for organizing work and personal tasks, tracking due dates, and keeping task data in Firebase.

> This is a learning project. Authentication UI is not implemented yet; task operations require an already authenticated Firebase user.

## Features

- Create tasks with a title, description, due date, list, and priority
- Browse tasks by day in a selectable weekly calendar
- Filter active tasks by list and review completed tasks separately
- View task details and mark tasks complete
- Delete tasks with a swipe action
- See completed and in-progress task counts
- Store and observe tasks in Cloud Firestore

## Screenshots

There are no screenshots of the running app in the repository yet. Add screenshots under `docs/screenshots/` and link them here when available.

## Built with

- SwiftUI
- Firebase Authentication
- Cloud Firestore
- MVVM-style separation between views, view models, and the task service

## Project structure

```text
ToDo/
├── App/                  # App entry point and Firebase initialization
├── DesignSystem/
│   └── Tokens/           # Shared colors and visual tokens
├── Features/
│   ├── Models/           # Task model and task domain types
│   ├── ViewModels/       # UI state and task actions
│   └── Views/            # Today, Upcoming, Completed, Add, and details screens
├── Services/             # Firestore task operations
├── Utils/                # Shared UI utilities, including the snackbar
└── Assets.xcassets/      # Colors and app assets
```

## Firebase setup

The Firebase configuration file is intentionally not tracked by Git. To run the app with your own Firebase project:

1. Create a Firebase project and register the iOS app using the bundle identifier configured in Xcode.
2. Download that project's `GoogleService-Info.plist` and add it to the `ToDo` app target in Xcode. Keep the file local; it is ignored by `.gitignore`.
3. Enable Cloud Firestore and configure Firebase Authentication.
4. Add a sign-in flow, or sign in anonymously, before loading or writing tasks. The current app expects `Auth.auth().currentUser` to already exist and does not create a user session itself.
5. Apply restrictive Firestore rules. Tasks are stored at `users/{userId}/tasks/{taskId}`; allow access only when the authenticated user's UID matches `{userId}`.

Example ownership rule:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/tasks/{taskId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == userId;
    }
  }
}
```

Never use unrestricted rules for a deployed app.

## Run locally

1. Clone this repository.
2. Open the Xcode project and resolve its Swift Package Manager dependencies.
3. Add your local `GoogleService-Info.plist` to the app target and configure Firebase Authentication as described above.
4. Build and run on an iOS simulator or device.

## Firestore task fields

Each task document contains:

| Field | Type | Purpose |
| --- | --- | --- |
| `taskTitle` | String | Task name |
| `taskDescription` | String | Task details |
| `taskDueDate` | Timestamp | Due date |
| `taskList` | String | Work, Personal, or None |
| `taskPriority` | String | High, Medium, or Low |
| `taskIsCompleted` | Boolean | Completion state |
