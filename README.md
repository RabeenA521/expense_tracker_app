# Expense Tracker App (Auspify Internship – Task 4)

A Flutter app for recording daily expenses, tracking a monthly budget, and
visualizing spending by category. Built to cover all 5 workflow steps and
4 key features from the task brief.

## Features implemented
- **Expense Recording** – bottom-sheet form with title, amount, category, date, note
- **Category Management** – 7 predefined categories with icons/colors (Food, Transport,
  Shopping, Bills, Entertainment, Health, Other), plus a category filter on the list
- **Expense History** – full list of past expenses, newest first, swipe or tap to edit/delete
- **Budget Tracking** – set a monthly budget; a progress card shows amount spent,
  amount remaining, and turns red when you go over budget
- Category breakdown pie chart for the current month
- Edit and delete any expense (Step 5)

## Skills covered
- **Database Integration** – real local SQLite database via `sqflite` (not just key-value storage)
- **Financial Data Handling** – amount validation, currency formatting, monthly totals
- **State Management** – `ChangeNotifier` + `ListenableBuilder`
- **Mobile UI Development** – forms, dialogs, filter chips, charts (`fl_chart`)

## Project structure
```
lib/
├── main.dart
├── models/
│   ├── expense.dart              # Expense data model
│   └── expense_category.dart     # Category enum with label/icon/color
├── services/
│   ├── expense_db_service.dart   # SQLite CRUD (sqflite)
│   ├── budget_service.dart       # Monthly budget (shared_preferences)
│   └── expense_controller.dart   # State management + financial calculations
├── screens/
│   └── home_screen.dart          # Budget card, chart, filters, expense list
└── widgets/
    ├── expense_tile.dart          # Single expense row UI
    ├── add_edit_expense_dialog.dart # Shared add/edit form
    ├── set_budget_dialog.dart     # Budget entry dialog
    └── category_pie_chart.dart    # Spending-by-category chart
```

## How to run
1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) if you haven't already.
2. From the project root:
   ```bash
   flutter pub get
   flutter run
   ```
3. Pick any connected device/emulator. Note: `sqflite` requires a real
   mobile platform (Android/iOS/desktop) — it does **not** work on
   `flutter run -d chrome`.

## Screenshots

| Empty State | Add Expense | Expense List | Budget / Over Budget | Category Chart |
|---|---|---|---|---|
| ![Empty](screenshots/empty_state.jpeg) | ![Add](screenshots/add_expense.jpeg) | ![List](screenshots/expense_list.jpeg) | ![Budget](screenshots/budget.jpeg) | ![Chart](screenshots/category_chart.jpeg) |

## Notes for submission
- Source code: this whole folder
- Pushed to GitHub, added screenshots to `screenshots/`, then updated the table
  above with my actual filenames (same process as Task 2)
- repo https://github.com/RabeenA521/expense_tracker_app
