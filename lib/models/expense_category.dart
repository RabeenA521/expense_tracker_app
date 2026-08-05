import 'package:flutter/material.dart';

/// Predefined expense categories (Step 2: Add expense categories).
///
/// Kept as an enum with helper getters rather than free-text strings so
/// the UI can show consistent colors/icons and category totals can be
/// grouped reliably.
enum ExpenseCategory {
  food,
  transport,
  shopping,
  bills,
  entertainment,
  health,
  other;

  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.bills:
        return 'Bills';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.health:
        return 'Health';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.food:
        return Icons.restaurant;
      case ExpenseCategory.transport:
        return Icons.directions_car;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag;
      case ExpenseCategory.bills:
        return Icons.receipt_long;
      case ExpenseCategory.entertainment:
        return Icons.movie;
      case ExpenseCategory.health:
        return Icons.favorite;
      case ExpenseCategory.other:
        return Icons.category;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.food:
        return const Color(0xFFEF6C6C);
      case ExpenseCategory.transport:
        return const Color(0xFF5B8DEF);
      case ExpenseCategory.shopping:
        return const Color(0xFFF7B733);
      case ExpenseCategory.bills:
        return const Color(0xFF9B59B6);
      case ExpenseCategory.entertainment:
        return const Color(0xFF1ABC9C);
      case ExpenseCategory.health:
        return const Color(0xFFE84393);
      case ExpenseCategory.other:
        return const Color(0xFF95A5A6);
    }
  }
}
