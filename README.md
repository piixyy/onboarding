
# Onboarding

A modern, full-featured Flutter onboarding and health management app, designed as a high-quality portfolio project. This application demonstrates advanced Flutter development, Firebase integration, and a modular, scalable architecture.

## Features

- **Multi-step Onboarding Flow:**  
	Collects user bio, fitness goals, dietary preferences, and allergies with validation and smooth transitions.
- **Firebase Integration:**  
	Uses Firebase Authentication and Firestore for secure user management and persistent data storage.
- **Personal Dashboard:**  
	Displays health stats, water intake, medication reminders, activity tracking, and analytics.
- **AI Diet Planner:**  
	Personalized diet dashboard with meal plans, calorie tracking, and AI-powered recipe suggestions.
- **Workout Library:**  
	Categorized workouts (home, gym, yoga, etc.) with images, details, and AI-generated plans.
- **Medicine Tracker:**  
	Medication reminders, notifications, and tracking with Firestore-backed persistence.
- **Background Services & Notifications:**  
	Local notifications, timezone handling, and background services for reminders and health tracking.
- **Rich Animations & UI:**  
	Lottie animations, custom widgets, and a visually appealing, responsive design.
- **Cross-Platform Support:**  
	Runs on Android, iOS, Web, Windows, macOS, and Linux.

## Project Structure

```
lib/
	main.dart                # App entry point, initialization, routing
	firebase_options.dart    # Firebase config for all platforms
	splash_screen.dart       # Animated splash screen
	auth/                    # Login, signup, password reset, auth gate
	core/                    # Core services (Firebase, theme, etc.)
	dashboard/               # Main dashboard and analytics
	features/
		ai_diet/               # AI diet planner, models, and services
		medicine_tracker/      # Medication tracking and notifications
		workout/               # Workout library and AI workout plans
	health_info/             # Onboarding, profile, water intake, etc.
	models/                  # Data models
	services/                # Shared services (step counter, etc.)
	styles/                  # App-wide styles and themes
	widgets/                 # Reusable UI components
assets/
	lottie/                  # Lottie animation files
	icons/                   # App and feature icons
	images/                  # UI and workout images
```

## Key Technologies

- **Flutter 3.10+**
- **Firebase Core, Auth, Firestore**
- **Lottie, Carousel Slider, fl_chart**
- **Shared Preferences, Local Notifications**
- **AI/ML Integration (diet/workout planners)**
- **Background Services, Device Info, Permissions**

## Getting Started

1. **Clone the repository:**
	 ```
	 git clone <repo-url>
	 cd onboarding
	 ```

2. **Install dependencies:**
	 ```
	 flutter pub get
	 ```

3. **Set up Firebase:**
	 - Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) in the respective folders.
	 - Update `firebase_options.dart` if needed.

4. **Run the app:**
	 ```
	 flutter run
	 ```

## Screenshots

_Add screenshots or GIFs here to showcase the onboarding flow, dashboard, and unique features._

## License

This project is for portfolio and educational purposes.
