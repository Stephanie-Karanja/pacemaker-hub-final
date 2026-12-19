# Pacemaker Hub :Educational Platform Backend

A Flutter application built to support educational intervention programs in Kenya, supporting **Competency-Based Curriculum (CBC)** and **Teaching at the Right Level (TaRL)** methodologies across primary schools.

---

## Team Contributions & Responsibilities

This project was developed by a team of three members. While the initial Flutter frontend UI structure was provided, our team designed, built, and integrated the complete backend infrastructure, data persistence layer, and authentication services.

### **1. Michael Egelan ([@egelano](https://github.com/egelano))**
* **Firebase Authentication:** Built `FirebaseAuthRepository` handling credential verification, password updates, and role-based access for Volunteers, Coordinators, and Super Coordinators.
* **Database Seeding Engine:** Developed `firebase_seeder.dart` to automatically provision administrative accounts (`admin@pacemaker.org`, `judy@pacemaker.org`, `gift@pacemaker.org`) and baseline school records into Cloud Firestore on application launch.
* **Security & User Management:** Built user profile collections and Firestore security structures.

### **2. Victor Omariba ([@Victorrshub](https://github.com/Victorrshub))**
* **School Management Backend:** Developed `FirestoreSchoolRepository` to persist school data, locations, total student populations, and boy/girl demographic ratios.
* **Automated Slug Generation:** Built the ID slug generation algorithm that sanitizes school names into document IDs (e.g., turning *"St. Paul's Gachororo"* into `st_pauls_gachororo`).
* **Map-Merge Strategy:** Designed a fallback algorithm in `getSchools()` that merges live Firestore snapshot documents with default baseline schools, ensuring data integrity.

### **3. Core Architecture & AI Assistant Backend ([@Stephanie-Karanja](https://github.com/Stephanie-Karanja))**
* **Repository Architecture:** Implemented abstract repository contracts (`SchoolRepository`, `AssistantRepository`, `VolunteerRepository`, `AuthRepository`) decoupled from UI controllers, enabling a dual-backend strategy (Dart REST server & Cloud Firestore).
* **AI Teaching Assistant Engine:** Developed `FirestoreAssistantRepository` to construct 5-day TaRL reading progressions, CBC classroom lesson plans, and interactive quizzes/games aligned with KICD standards.
* **Plan Persistence:** Serialized complex lesson plan models into Cloud Firestore sub-collections (`users/{userId}/assistant_plans`), enabling plan saving and cross-device retrieval.

---

##  Tech Stack & Architecture Choices

* **Frontend:** Flutter & Dart (Provided base UI layer)
* **Backend Databases:** Cloud Firestore & Dart HTTP REST Server (`bin/server.dart`)
* **Authentication:** Firebase Auth (`FirebaseAuthRepository`)
* **State Management:** `ChangeNotifier` & Reactive `ListenableBuilder`
* **Architecture Pattern:** Abstract Repository Pattern (`services.dart`)

---

## Starting off

1. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the Application:**
   ```bash
   flutter run -d chrome
   ```

3. **Backend Database Seeding:**
   On initial startup, `seedFirestoreIfNeeded()` automatically provisions test admin accounts and default school records in Cloud Firestore.

   
Test Credentials to Log In:

• Super Coordinator:
 admin@pacemaker.org / super123

• Coordinator: 
judy@pacemaker.org / coordinator123

• Volunteer:
 gift@pacemaker.org / volunteer123
