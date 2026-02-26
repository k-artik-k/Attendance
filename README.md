# 📋 Attendance Tracker

A high-end, minimalist attendance tracker built with Flutter. Track your college attendance, know exactly how many classes you can skip (or need to attend), and never fall below 75%.

> **[Try the Web App →](https://k-artik-k.github.io/Attendance/)**

---

## ✨ Features

### 🏠 Home Screen
- **Giant percentage display** — see your overall attendance at a glance
- **Blue/Red progress bar** — visual split of attended vs missed classes, no empty space
- **Today's timetable** — auto-shows classes for the current day of the week
- **P / A toggles** — mark Present or Absent with a single tap
- **Tap a subject** — popup shows Room Number and Time with Apple-style blur
- **Long-press a subject** — opens the same popup with a **Cancel Class** option
- **Long-press the percentage** — reveals a subject-wise attendance breakdown sheet
- **Footer** — shows `YOU CAN SKIP X CLASSES MORE` or `ATTEND X MORE CLASSES TO RECOVER`

### 📊 Stats Screen
- **Editable table** — Subject, Total, Attended columns with inline editing
- **Auto-save** — changes persist instantly to local storage (Hive)
- **Mark Cancelled** — tap a subject name to mark a class as cancelled for a specific date
- **Reset Semester** — double-confirmation modal to wipe all data

### ⚙️ Setup Screen
- **Weekly schedule input** — add subjects with Name, Room, Time, and Day
- **Day-grouped view** — classes organized by weekday
- **Edit / Delete** — tap to edit, swipe to delete
- **Time picker** — native time picker for class times

---

## 🧮 Core Formulas

**Safe Skip** (when attendance ≥ 75%):

$$S = \left\lfloor \frac{A - 0.75 \times T}{0.75} \right\rfloor$$

**Recovery** (when attendance < 75%):

$$R = \left\lceil \frac{0.75 \times T - A}{0.25} \right\rceil$$

Where `A` = classes attended, `T` = total classes.

---

## 🎨 Design

| Property | Value |
|----------|-------|
| Background | `#FFFFFF` |
| Primary | `#991F2A` |
| Secondary | `#FFC61E` |
| Attended | `#3B82F6` (Blue) |
| Missed | `#EF4444` (Red) |
| Border Radius | `28px` everywhere |
| Animations | `400ms` ease-in-out-cubic |
| Font | Montserrat (Google Fonts) |

- Apple-style popups with `BackdropFilter` blur
- Animated `P`/`A` toggle buttons with glow shadows
- Pill-style bottom navigation with fade+slide page transitions

---

## 🛠️ Tech Stack

- **Flutter 3.41** — cross-platform UI
- **Hive** — lightweight local NoSQL storage
- **Google Fonts** — Montserrat typography
- **Dart** — all business logic

---

## 📁 Project Structure

```
lib/
├── main.dart                    # Entry point, bottom nav, page switcher
├── app_theme.dart               # Colors, fonts, radius, animation config
├── models/
│   ├── subject.dart             # Subject + AttendanceRecord models
│   └── subject.g.dart           # Hive type adapters (manual)
├── services/
│   ├── storage_service.dart     # Hive CRUD + aggregate stats
│   └── attendance_logic.dart    # Skip/recovery formulas
├── screens/
│   ├── home_screen.dart         # Hero %, progress bar, timetable
│   ├── stats_screen.dart        # Editable table, reset semester
│   └── setup_screen.dart        # Weekly schedule management
└── widgets/
    ├── subject_card.dart        # P/A toggle card widget
    ├── attendance_popup.dart    # Blurred detail popup + cancel class
    └── breakdown_sheet.dart     # Subject-wise bottom sheet
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.x+
- Android SDK (for APK build)

### Run locally
```bash
flutter pub get
flutter run
```

### Build APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### Build for Web
```bash
flutter build web --release --base-href "/Attendance/"
```

---

## 📄 License

MIT
