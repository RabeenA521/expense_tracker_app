import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';
import '../services/expense_controller.dart';
import '../widgets/add_edit_expense_dialog.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/expense_tile.dart';
import '../widgets/set_budget_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseController _controller = ExpenseController();
  ExpenseCategory? _categoryFilter;

  @override
  void initState() {
    super.initState();
    _controller.loadAll(); // Step 3: load persisted data on start
  }

  List<Expense> _visibleExpenses() {
    final all = _controller.expenses;
    if (_categoryFilter == null) return all;
    return all.where((e) => e.category == _categoryFilter).toList();
  }

  void _openExpenseSheet({Expense? existingExpense}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddEditExpenseSheet(
        existingExpense: existingExpense,
        onSave: ({
          required title,
          required amount,
          required category,
          required date,
          required note,
        }) {
          if (existingExpense == null) {
            _controller.addExpense(
              title: title,
              amount: amount,
              category: category,
              date: date,
              note: note,
            );
          } else {
            _controller.updateExpense(
              existingExpense.id,
              title: title,
              amount: amount,
              category: category,
              date: date,
              note: note,
            );
          }
        },
      ),
    );
  }

  void _openBudgetDialog() {
    showDialog(
      context: context,
      builder: (_) => SetBudgetDialog(
        currentBudget: _controller.monthlyBudget,
        onSave: (amount) => _controller.setMonthlyBudget(amount),
      ),
    );
  }

  void _confirmDelete(Expense expense) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Delete "${expense.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _controller.deleteExpense(expense.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$');

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final expenses = _visibleExpenses();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense Tracker'),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.account_balance_wallet_outlined),
                tooltip: 'Set monthly budget',
                onPressed: _openBudgetDialog,
              ),
            ],
          ),
          body: _controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.only(bottom: 90),
                  children: [
                    _buildBudgetCard(currency),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(
                        'This Month by Category',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: CategoryPieChart(
                          breakdown: _controller.categoryBreakdown,
                        ),
                      ),
                    ),
                    _buildCategoryFilterChips(),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        'All Expenses',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (expenses.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            _categoryFilter == null
                                ? 'No expenses yet. Tap "Add Expense" to start tracking!'
                                : 'No expenses in this category yet.',
                            style: const TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      ...expenses.map((expense) => ExpenseTile(
                            expense: expense,
                            onEdit: () =>
                                _openExpenseSheet(existingExpense: expense),
                            onDelete: () => _confirmDelete(expense),
                          )),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openExpenseSheet(),
            icon: const Icon(Icons.add),
            label: const Text('Add Expense'),
          ),
        );
      },
    );
  }

  Widget _buildBudgetCard(NumberFormat currency) {
    final spent = _controller.totalThisMonth;
    final budget = _controller.monthlyBudget;
    final hasBudget = budget > 0;
    final progress = hasBudget ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final overBudget = _controller.isOverBudget;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: overBudget
              ? [const Color(0xFFDA4453), const Color(0xFFE94057)]
              : [const Color(0xFF11998E), const Color(0xFF38EF7D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spent this month',
            style: TextStyle(color: Colors.white.withOpacity(0.9)),
          ),
          const SizedBox(height: 4),
          Text(
            currency.format(spent),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (hasBudget) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              overBudget
                  ? 'Over budget by ${currency.format(spent - budget)}'
                  : '${currency.format(_controller.remainingBudget)} left of ${currency.format(budget)}',
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ] else
            TextButton.icon(
              onPressed: _openBudgetDialog,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Set a monthly budget'),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: const Text('All'),
                selected: _categoryFilter == null,
                onSelected: (_) => setState(() => _categoryFilter = null),
              ),
            ),
            ...ExpenseCategory.values.map((c) {
              final isSelected = _categoryFilter == c;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: Icon(c.icon, size: 16, color: c.color),
                  label: Text(c.label),
                  selected: isSelected,
                  onSelected: (_) =>
                      setState(() => _categoryFilter = isSelected ? null : c),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
