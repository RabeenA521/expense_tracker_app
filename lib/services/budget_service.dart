import 'package:shared_preferences/shared_preferences.dart';

/// Stores the user's monthly budget goal (Key Feature: Budget Tracking).
///
/// This is a single scalar value, so a lightweight key-value store is a
/// better fit than the SQLite table used for the expense list itself.
class BudgetService {
  static const String _key = 'monthly_budget';

  Future<double> getBudget() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_key) ?? 0.0;
  }

  Future<void> setBudget(double amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_key, amount);
  }
}
