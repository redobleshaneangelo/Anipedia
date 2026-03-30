# Anipedia

Anipedia is a simple anime tracking application built with Flutter and Firebase.

## Features

- User registration and login
- Role-based access (`admin` and `user`)
- Track anime as `watching` or `completed`
- Track current episode watched
- Rate anime from 1 to 10
- View anime details
- Admin anime CRUD (create, read, update, delete)
- Admin anime cover via image URL
- Admin account management (view users, change role, activate/deactivate)
- Form validation and confirmation dialogs for critical actions
- Responsive UI for phone, tablet, desktop, and web

## Project Structure (MVC Style)

```text
lib/
	controllers/
	core/
		theme/
		utils/
		widgets/
	models/
	services/
	views/
		auth/
		shared/
		user/
		admin/
	firebase_options.dart
	main.dart
```

## Firebase Setup

1. Create a Firebase project in Firebase Console.
2. Enable Authentication:
	 - Go to Authentication > Sign-in method
	 - Enable Email/Password
3. Create Firestore Database in production or test mode.
4. Install FlutterFire CLI if needed:

```bash
dart pub global activate flutterfire_cli
```

5. Configure Firebase for this project (from project root):

```bash
flutterfire configure
```

This command generates the correct values for `lib/firebase_options.dart`.

## Firestore Collections

- `users/{uid}`
	- `email` (string)
	- `displayName` (string)
	- `role` (`admin` or `user`)
	- `isActive` (bool)
	- `createdAt` (timestamp)
- `animes/{animeId}`
	- `name` (string)
	- `details` (string)
	- `totalEpisodes` (number)
	- `genres` (array of string)
	- `imageUrl` (string, optional)
	- `createdAt` (timestamp)
	- `updatedAt` (timestamp)
- `user_anime_tracking/{uid_animeId}`
	- `userId` (string)
	- `animeId` (string)
	- `status` (`watching` or `completed`)
	- `rating` (1-10)
	- `currentEpisode` (number)
	- `updatedAt` (timestamp)

## Firestore Security Rules (Starter)

Use these as a starting point and adjust for your needs:

```javascript
rules_version = '2';
service cloud.firestore {
	match /databases/{database}/documents {
		function isSignedIn() {
			return request.auth != null;
		}

		function isAdmin() {
			return isSignedIn() &&
				get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
		}

		match /users/{userId} {
			allow read: if isSignedIn();
			allow create: if isSignedIn() && request.auth.uid == userId;
			allow update, delete: if isAdmin() || (isSignedIn() && request.auth.uid == userId);
		}

		match /animes/{animeId} {
			allow read: if isSignedIn();
			allow create, update, delete: if isAdmin();
		}

		match /user_anime_tracking/{trackingId} {
			allow read, write: if isSignedIn() && request.resource.data.userId == request.auth.uid;
			allow delete: if isSignedIn();
		}
	}
}
```

## Run the App

1. Enable Windows Developer Mode (required by Flutter plugin symlink support on Windows):
	 - Run: `start ms-settings:developers`
2. Install dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

## Notes

- Admin role is stored in Firestore user document (`users/{uid}.role`).
- You can promote an account to admin by editing this field in Firestore.
- Deleting Firebase Authentication users from a client app is limited. This project manages account profile docs and status in Firestore from the admin panel.
