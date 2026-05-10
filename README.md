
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

<table>
  <tr>
    <td>
      <img width="150" height="300" alt="signupImg" src="https://github.com/user-attachments/assets/86e564b2-a3b0-4b22-8f65-fa165cc9c209" />
    </td>
    <td>
      <img width="150" height="300" alt="create" src="https://github.com/user-attachments/assets/7b321835-1a90-43e4-a65f-44eeb949dd68" />
    </td>
  </tr>
	<tr>
    <td align="center">Login Screen</td>
    <td align="center">Sign Up Screen</td>
  </tr>
	<tr>
    <td>...................</td>
  </tr>
<tr>
	<td>
		<img width="150" height="300" alt="dashboard" src="https://github.com/user-attachments/assets/f58553f2-5078-44a8-af0d-1e2f6e8af536" />
	</td>
</tr>
<tr>
	<td align="center">Dashboard Screen</td>
</tr>
	<tr>
    <td>...................</td>
  </tr>
	<tr>
		<td>
    <img width="150" height="300" alt="WhatsApp Image 2026-03-04 at 10 27 41 PM" src="https://github.com/user-attachments/assets/f63c2ad6-f46c-47af-bef4-de25c079f8d9" />
	</td>
	<td>
		<img width="150" height="300" alt="WhatsApp Image 2026-03-04 at 10 27 50 PM" src="https://github.com/user-attachments/assets/71cf2fa2-a290-4a9f-bc35-7d153b19a0c8" />
	</td>
  </tr>
	<tr>
    <td align="center">Symptom Checker</td>
  </tr>
	<tr>
    <td>...................</td>
  </tr>
	<tr>
		<td>
			<img width="150" height="300" alt="WhatsApp Image 2026-03-09 at 11 41 01 AM" src="https://github.com/user-attachments/assets/2773fd3d-028d-4411-b15f-000d67702cfe" />
		</td>
		<td><img width="150" height="300" alt="WhatsApp Image 2026-03-09 at 11 41 03 AM" src="https://github.com/user-attachments/assets/09f9c347-9641-49e3-8e8e-277b3a740263" />
</td>
		<td><img width="150" height="300" alt="WhatsApp Image 2026-03-09 at 11 41 05 AM" src="https://github.com/user-attachments/assets/a5011b30-ab65-4a22-9694-5f9f1ebc5859" />
</td>
		<td><img width="150" height="300" alt="WhatsApp Image 2026-03-09 at 11 41 07 AM" src="https://github.com/user-attachments/assets/8d4db502-efb6-4421-bf17-de535ee252de" />
</td>
	</tr>
	<tr>
		<td>Mood Tracker</td>
		</tr>
</table>



## License

This project is for portfolio and educational purposes.
