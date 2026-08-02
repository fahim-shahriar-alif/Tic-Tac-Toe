# P002 — Tic Tac Toe (Single Device Edition)

## Project Overview
Two players play Tic Tac Toe on one device. Match results are saved to Firebase Firestore for history tracking.

---

## File Structure
```
lib/
  main.dart                         ← Firebase init + app entry
  models/
    match_model.dart                ← Firestore data model
  services/
    firestore_service.dart          ← Save & stream matches
  screens/
    player_name_screen.dart         ← Enter player names
    game_screen.dart                ← 3×3 board + scoreboard + controls
    history_screen.dart             ← Match history list
  widgets/
    board_cell.dart                 ← Individual animated cell
    scoreboard_widget.dart          ← X wins / O wins / Ties display
```

---

## Steps

- [x] Step 1 — pubspec.yaml: added firebase_core, cloud_firestore, intl
- [x] Step 2 — main.dart: Firebase.initializeApp() + dark theme
- [x] Step 3 — match_model.dart: toMap / fromDoc
- [x] Step 4 — firestore_service.dart: saveMatch + matchesStream
- [x] Step 5 — board_cell.dart: animated tap, winning cell highlight
- [x] Step 6 — scoreboard_widget.dart: X / Ties / O scores
- [x] Step 7 — player_name_screen.dart: name entry with validation
- [x] Step 8 — game_screen.dart: full game logic, controls, result dialog
- [x] Step 9 — history_screen.dart: Firestore stream, match cards, mini board
- [x] Step 10 — flutter analyze: No issues found

---

## Remaining (manual setup required)
- Add `google-services.json` to `android/app/` (from Firebase Console)
- Add `GoogleService-Info.plist` to `ios/Runner/` (from Firebase Console)
- Enable Firestore in Firebase Console for your project
