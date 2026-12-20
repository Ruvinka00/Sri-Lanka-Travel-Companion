# Firebase Cloud Firestore setup (Android)

The app now uses Cloud Firestore for authenticated online trip synchronisation and SQLite for the offline-first local copy. Firebase project credentials are intentionally not included in this ZIP. They must be generated for your own Firebase project; never share or commit private service-account keys.

## 1. Create and configure Firebase
1. Open https://console.firebase.google.com/ and create a project.
2. Add an Android app using the exact `applicationId` from `android/app/build.gradle` (create the Android platform folder first if it is absent).
3. Download `google-services.json` and place it at `flutter_app/android/app/google-services.json`.
4. In Firebase Console > Authentication > Sign-in method, enable **Email/Password**.
5. In Firebase Console > Firestore Database, create a database (choose the region appropriate to your deployment).
6. Publish the rules from `firestore.rules` at the Firestore Rules tab. These rules ensure a signed-in user can only read/write their own `users/{uid}/trips` documents.

## 2. Generate Android project files if missing
From the `flutter_app` directory run:

```bash
flutter create . --platforms=android
```

Then follow the current Firebase Android setup instructions to add the Google Services Gradle plugin. With modern Flutter Gradle plugin DSL, add the Google services plugin to the project plugin declarations and apply `com.google.gms.google-services` in the app module. Use the plugin version shown in the current Firebase documentation rather than copying an old Gradle configuration.

## 3. Install dependencies and run

```bash
flutter pub get
flutter run
```

`main.dart` calls `Firebase.initializeApp()`. Without a valid `google-services.json`/Google Services Gradle configuration the app deliberately falls back to its local SQLite and optional REST API mode; Firestore features become active only after Firebase is correctly configured.

## 4. Data model

Collection path: `users/{FirebaseAuth.uid}/trips/{documentId}`

Fields:
- `title` (string)
- `destination` (string)
- `startDate` (ISO date string, YYYY-MM-DD)
- `endDate` (ISO date string, YYYY-MM-DD)
- `notes` (string)
- `updatedAt` (server timestamp)

The Flutter repository writes pending local changes to Firestore, fetches remote records, and listens to Firestore snapshots for live changes. SQLite remains the device-side store for offline trip access. A Firestore write made while offline is also queued by the Firestore SDK; the app's own SQLite pending queue is used to retain locally created/edited/deleted records until a connection is available.

## 5. Important security notes
- Do not use open Firestore rules such as `allow read, write: if true`.
- Do not commit `google-services.json` if your institution or project policy treats its identifiers as confidential; never commit Firebase Admin service-account JSON or private keys.
- Configure Firebase Authentication before using Firestore; the rules depend on `request.auth.uid`.
- Test account registration/login online before demonstrating offline mode. A first-time user cannot authenticate against Firebase while fully offline.
