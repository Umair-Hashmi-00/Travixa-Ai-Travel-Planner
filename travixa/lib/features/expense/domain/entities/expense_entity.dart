import 'package:equatable/equatable.dart';

enum ExpenseCategory { hotel, food, transport, activities, shopping, other }

class ExpenseEntity extends Equatable {
  const ExpenseEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category.name,
        'date': date.toIso8601String(),
      };

  factory ExpenseEntity.fromJson(Map<String, dynamic> json) => ExpenseEntity(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        category: ExpenseCategory.values.byName(json['category'] as String),
        date: DateTime.parse(json['date'] as String),
      );

  @override
  List<Object?> get props => [id, title, amount, category, date];
}
