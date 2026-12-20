# Sri Lanka Travel Companion

## Project Overview

Sri Lanka Travel Companion is a Flutter-based mobile application developed for the CI6330 Mobile Application Development coursework.

The application helps users explore tourist destinations in Sri Lanka and manage their travel plans through a mobile interface.

## Main Features

- User registration and login using Firebase Authentication.
- Tourist destination browsing.
- Destination photographs and information.
- Trip creation, viewing, updating and deletion.
- Saved Places functionality.
- Offline trip data storage using SQLite.
- Online trip data storage using Firebase Cloud Firestore.
- Provider state management.

## Technologies Used

- Flutter
- Dart
- Firebase Authentication
- Firebase Cloud Firestore
- SQLite (Sqflite)
- Provider
- Android Studio

## Application Architecture

The application uses a layered architecture with separate responsibilities for the user interface, state management, repository and data services.

- Presentation Layer: Flutter user interfaces.
- State Management: Provider.
- Repository Layer: TripRepository.
- Local Database: SQLite using Sqflite.
- Online Backend: Firebase Authentication and Cloud Firestore.

## Offline and Online Functionality

The application uses SQLite to store trip information locally. Firebase Cloud Firestore is used for online trip data storage. Pending local changes can be synchronised when connectivity is available.

## Installation and Setup

1. Install Flutter and Android Studio.
2. Clone this repository.
3. Open the project folder in Android Studio.
4. Run `flutter pub get`.
5. Configure your own Firebase project.
6. Generate the Firebase configuration using FlutterFire CLI.
7. Run the application using `flutter run`.

## Firebase Configuration

Firebase configuration is required before running the application. Configure Firebase Authentication and Cloud Firestore for your own Firebase project.

Refer to the Firebase setup instructions included in this repository.

## Project Structure

- `lib/` – Application source code.
- `lib/data/` – Database, repository and backend services.
- `lib/features/` – Application screens and features.
- `assets/` – Destination photographs and other assets.
- `test/` – Application tests.
- `documentation/` – Project documentation and wireframes.

## Academic Project

Module: CI6330 – Mobile Application Development  
Coursework: Flutter Mobile Application with Backend Integration  
Application Area: Travel and Tourism

## Author

Student ID: E114203
