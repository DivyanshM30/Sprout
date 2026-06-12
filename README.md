# Sprout Learning App 🎯

Welcome to **Sprout**! This repository contains a premium, interactive mobile-first Flutter application designed for children ages 3–8. It addresses the evaluation tasks specified in the Sprout introduction deck.

Developed with a focus on rich aesthetics, premium micro-animations, and responsive feedback, this application delivers a delightful experience for little minds.

---

## 👨‍💻 Developer Profile

* **Name:** Divyansh Mishra
* **Email:** [divyanhsm.code@gmail.com](mailto:divyanhsm.code@gmail.com)
* **GitHub:** [@DivyanshM30](https://github.com/DivyanshM30)
* **LinkedIn:** [Divyansh Mishra](https://linkedin.com/in/DivyanshM30)

---

## 🚀 Key Features

### 1. Forest Tap Soundboard & Mini-Game (Task 2)
* **Aesthetics:** Vibrant forest background featuring a sun, wiggling clouds, trees, and ground hills.
* **Tappable Elements:** Tap on characters like the owl, frog, squirrel, and a pink flower.
* **Micro-animations:** Characters scale, hop, or rotate dynamically upon interaction.
* **Synthesized Audio:** Custom synthesizers build and play chimes, hoot, croak, and chirp sounds entirely in-memory (solving file system permission issues dynamically).
* **Time-Out sunset (Task 1):** The game has a sunset countdown timer. When the timer expires:
  - The sky slides into a sunset orange and then a deep night sky.
  - Music transitions into a soft lullaby hum.
  - Characters close their eyes, yawns, and go to sleep.
  - A friendly parent-gate pops up requiring grown-ups to solve a math puzzle to unlock the screen.

### 2. Camera Scavenger Hunt (Task 4)
* **Objective:** Find 5 shapes or objects (plants, books, cups, toys, laptops).
* **Interactive Elements:** Features a viewfinder focus guide, animated scanning lasers, and a visual progress indicator.
* **Sound & Confetti:** Playful success audio and scale-in star rewards are triggered upon finding items.
* **Mock Capability:** Includes automatic hardware checks to run a sandbox mock viewfinder if a camera is unavailable, ensuring the flow is 100% testable on web/desktop environments.

---

## 📁 Repository Structure

* **`Task1_Engagement_Loop.md`** - Detailed 1-2 page UX/UI design document outlining the Magic Sprout Builder activity loop and sunset mechanics.
* **`Task3_Diagnosis.md`** - A concise diagnostic and action plan addressing user drop-offs after 2 minutes.
* **`sprout_app/`** - The source code for the Flutter application.

---

## 🛠️ Getting Started

### Prerequisites
Make sure you have [Flutter SDK](https://docs.flutter.dev/get-started/install) installed on your system.

### Running the App
1. Clone the repository and navigate to the project directory:
   ```bash
   cd sprout_app
   ```
2. Install the dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   - To run on your default connected device (Android/iOS emulator or desktop):
     ```bash
     flutter run
     ```
   - To run specifically in Chrome (recommended for easy browser preview):
     ```bash
     flutter run -d chrome
     ```

### Building for Production
* **Android APK:**
  ```bash
  flutter build apk --release
  ```
* **Web Deployment:**
  ```bash
  flutter build web --release
  ```
