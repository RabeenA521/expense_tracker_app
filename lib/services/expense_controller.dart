import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';
import 'budget_service.dart';
import 'expense_db_service.dart';

/// Central state-management class for the app (Step 4 & 5).
///
/// Uses [ChangeNotifier] so the UI can rebuild via [ListenableBuilder]
/// whenever expenses or the budget change. All financial calculations
/// (totals, category breakdowns, budget usage) live here so screens stay
/// simple and only handle layout/presentation.
class ExpenseController extends ChangeNotifier {
  final ExpenseDbService _db = ExpenseDbService();
  final BudgetService _budgetService = BudgetService();
  final _uuid = const Uuid();

  List<Expense> _expenses = [];
  double _monthlyBudget = 0.0;
  bool _isLoading = true;

  List<Expense> get expenses => List.unmodifiable(_expenses);
  double get monthlyBudget => _monthlyBudget;
  bool get isLoading => _isLoading;

  /// Expenses recorded in the current calendar month.
  List<Expense> get thisMonthExpenses {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .toList();
  }

  double get totalThisMonth =>
      thisMonthExpenses.fold(0.0, (sum, e) => sum + e.amount);

  double get totalAllTime => _expenses.fold(0.0, (sum, e) => sum + e.amount);

  /// Remaining budget for the current month (can go negative if overspent).
  double get remainingBudget => _monthlyBudget - totalThisMonth;

  bool get isOverBudget => _monthlyBudget > 0 && remainingBudget < 0;

  /// Category -> total spent this month, used for the pie chart and the
  /// per-category breakdown list.
  Map<ExpenseCategory, double> get categoryBreakdown {
    final Map<ExpenseCategory, double> totals = {
      for (final c in ExpenseCategory.values) c: 0.0,
    };
    for (final e in thisMonthExpenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    _expenses = await _db.getAllExpenses();
    _monthlyBudget = await _budgetService.getBudget();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    String note = '',
  }) async {
    final expense = Expense(
      id: _uuid.v4(),
      title: title.trim(),
      amount: amount,
      category: category,
      date: date,
      note: note.trim(),
    );
    await _db.insertExpense(expense);
    _expenses = await _db.getAllExpenses();
    notifyListeners();
  }

  Future<void> updateExpense(
    String id, {
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
  }) async {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final updated = _expenses[index].copyWith(
      title: title,
      amount: amount,
      category: category,
      date: date,
      note: note,
    );
    await _db.updateExpense(updated);
    _expenses = await _db.getAllExpenses();
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await _db.deleteExpense(id);
    _expenses = await _db.getAllExpenses();
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double amount) async {
    await _budgetService.setBudget(amount);
    _monthlyBudget = amount;
    notifyListeners();
  }
}
