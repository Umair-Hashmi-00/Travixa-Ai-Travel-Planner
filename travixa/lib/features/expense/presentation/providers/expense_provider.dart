import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/expense_entity.dart';

/// Simple Hive-backed CRUD controller for the Expense Tracker feature.
/// Kept in the presentation layer (rather than a full repository/use-case
/// split) since expenses are purely local, offline-first data with no
/// remote sync requirement in v1.
class ExpenseController extends StateNotifier<List<ExpenseEntity>> {
  ExpenseController() : super(_readAll());

  static Box get _box => Hive.box(AppConstants.hiveExpensesBox);

  static List<ExpenseEntity> _readAll() {
    return _box.values
        .map((raw) => ExpenseEntity.fromJson(Map<String, dynamic>.from(raw as Map)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addExpense(ExpenseEntity expense) async {
    await _box.put(expense.id, expense.toJson());
    state = _readAll();
  }

  Future<void> deleteExpense(String id) async {
    await _box.delete(id);
    state = _readAll();
  }

  double get total => state.fold(0, (sum, e) => sum + e.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final map = <ExpenseCategory, double>{};
    for (final e in state) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }
}

final expenseControllerProvider = StateNotifierProvider<ExpenseController, List<ExpenseEntity>>(
  (ref) => ExpenseController(),
);
