import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/expense_entity.dart';
import '../providers/expense_provider.dart';

class ExpenseTrackerScreen extends ConsumerWidget {
  const ExpenseTrackerScreen({super.key});

  static const _categoryColors = {
    ExpenseCategory.hotel: AppColors.info,
    ExpenseCategory.food: AppColors.primaryGold,
    ExpenseCategory.transport: AppColors.success,
    ExpenseCategory.activities: Color(0xFFB388FF),
    ExpenseCategory.shopping: Color(0xFFFF8A65),
    ExpenseCategory.other: AppColors.textSecondaryDark,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(expenseControllerProvider);
    final controller = ref.read(expenseControllerProvider.notifier);
    final currency = NumberFormat.simpleCurrency(name: 'USD');

    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseSheet(context, controller),
        child: const Icon(Icons.add_rounded),
      ),
      body: expenses.isEmpty
          ? const EmptyStateView(
              title: 'No expenses yet',
              message: 'Tap + to log your first trip expense.',
              icon: Icons.receipt_long_outlined,
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text('Total Spent', style: Theme.of(context).textTheme.bodyMedium),
                        Text(currency.format(controller.total), style: Theme.of(context).textTheme.displayMedium),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 160,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 3,
                              centerSpaceRadius: 36,
                              sections: controller.totalsByCategory.entries
                                  .map(
                                    (e) => PieChartSectionData(
                                      value: e.value,
                                      color: _categoryColors[e.key],
                                      title: '',
                                      radius: 46,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: controller.totalsByCategory.entries
                              .map(
                                (e) => Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(width: 10, height: 10, color: _categoryColors[e.key]),
                                    const SizedBox(width: 6),
                                    Text('${e.key.name} · ${currency.format(e.value)}',
                                        style: Theme.of(context).textTheme.bodySmall),
                                  ],
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Recent Expenses', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                ...expenses.map(
                  (e) => Dismissible(
                    key: ValueKey(e.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => controller.deleteExpense(e.id),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: AppColors.error,
                      child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(backgroundColor: _categoryColors[e.category], radius: 6),
                      title: Text(e.title),
                      subtitle: Text(DateFormat('MMM d, yyyy').format(e.date)),
                      trailing: Text(currency.format(e.amount), style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  void _showAddExpenseSheet(BuildContext context, ExpenseController controller) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    ExpenseCategory category = ExpenseCategory.other;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Expense', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              AppTextField(label: 'Title', controller: titleController, prefixIcon: Icons.label_outline_rounded),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Amount',
                controller: amountController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.attach_money_rounded,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ExpenseCategory.values
                    .map((c) => ChoiceChip(
                          label: Text(c.name),
                          selected: category == c,
                          onSelected: (_) => setState(() => category = c),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Save Expense',
                onPressed: () {
                  final amount = double.tryParse(amountController.text.trim());
                  if (titleController.text.trim().isEmpty || amount == null) return;
                  controller.addExpense(
                    ExpenseEntity(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: titleController.text.trim(),
                      amount: amount,
                      category: category,
                      date: DateTime.now(),
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
