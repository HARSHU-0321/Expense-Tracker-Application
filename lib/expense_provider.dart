// import 'package:flutter/material.dart';
//
// class Expense {
//   final String title;
//   final double amount;
//   final DateTime date;
//
//   Expense({
//     required this.title,
//     required this.amount,
//     required this.date,
//   });
// }
//
// class ExpenseProvider extends ChangeNotifier {
//   final List<Expense> _expenses = [];
//
//   List<Expense> get expenses => _expenses;
//
//   // ADD EXPENSE
//   void addExpense(String title, double amount, DateTime date) {
//     _expenses.add(
//       Expense(title: title, amount: amount, date: date),
//     );
//     notifyListeners();
//   }
//
//   // DELETE EXPENSE
//   void deleteExpense(int index) {
//     _expenses.removeAt(index);
//     notifyListeners();
//   }
//
//   // ================= WEEKLY =================
//
//   double getWeeklyTotal() {
//     final now = DateTime.now();
//     final weekStart = now.subtract(Duration(days: now.weekday - 1));
//
//     return _expenses
//         .where((e) =>
//     e.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
//         e.date.isBefore(weekStart.add(const Duration(days: 7))))
//         .fold(0.0, (sum, item) => sum + item.amount);
//   }
//
//   Map<int, double> getWeeklyData() {
//     final now = DateTime.now();
//     final weekStart = now.subtract(Duration(days: now.weekday - 1));
//
//     Map<int, double> data = {
//       for (int i = 0; i < 7; i++) i: 0.0
//     };
//
//     for (var e in _expenses) {
//       if (e.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
//           e.date.isBefore(weekStart.add(const Duration(days: 7)))) {
//         int index = e.date.weekday - 1;
//         data[index] = data[index]! + e.amount;
//       }
//     }
//
//     return data;
//   }
//
//   // ================= MONTHLY =================
//
//   double getMonthlyTotal() {
//     final now = DateTime.now();
//
//     return _expenses
//         .where((e) =>
//     e.date.month == now.month && e.date.year == now.year)
//         .fold(0.0, (sum, item) => sum + item.amount);
//   }
//
//   Map<int, double> getMonthlyData() {
//     final now = DateTime.now();
//     Map<int, double> data = {
//       for (int i = 1; i <= 31; i++) i: 0.0
//     };
//
//     for (var e in _expenses) {
//       if (e.date.month == now.month && e.date.year == now.year) {
//         data[e.date.day] = data[e.date.day]! + e.amount;
//       }
//     }
//
//     return data;
//   }
// }
import 'package:flutter/material.dart';

class Expense {
  String title;   // ❌ removed final
  double amount;  // ❌ removed final
  DateTime date;

  Expense({
    required this.title,
    required this.amount,
    required this.date,
  });
}

class ExpenseProvider extends ChangeNotifier {
  final List<Expense> _expenses = [];

  List<Expense> get expenses => _expenses;

  // ================= ADD =================
  void addExpense(String title, double amount, DateTime date) {
    _expenses.add(
      Expense(title: title, amount: amount, date: date),
    );
    notifyListeners();
  }

  // ================= DELETE =================
  void deleteExpense(int index) {
    _expenses.removeAt(index);
    notifyListeners();
  }

  // ================= UPDATE (NEW) =================
  void updateExpense(int index, String newTitle, double newAmount) {
    _expenses[index].title = newTitle;
    _expenses[index].amount = newAmount;
    notifyListeners();
  }

  // ================= WEEKLY =================

  double getWeeklyTotal() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    return _expenses
        .where((e) =>
    e.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
        e.date.isBefore(weekStart.add(const Duration(days: 7))))
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  Map<int, double> getWeeklyData() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    Map<int, double> data = {
      for (int i = 0; i < 7; i++) i: 0.0
    };

    for (var e in _expenses) {
      if (e.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          e.date.isBefore(weekStart.add(const Duration(days: 7)))) {
        int index = e.date.weekday - 1;
        data[index] = data[index]! + e.amount;
      }
    }

    return data;
  }

  // ================= MONTHLY =================

  double getMonthlyTotal() {
    final now = DateTime.now();

    return _expenses
        .where((e) =>
    e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  Map<int, double> getMonthlyData() {
    final now = DateTime.now();

    Map<int, double> data = {
      for (int i = 1; i <= 31; i++) i: 0.0
    };

    for (var e in _expenses) {
      if (e.date.month == now.month && e.date.year == now.year) {
        data[e.date.day] = data[e.date.day]! + e.amount;
      }
    }

    return data;
  }
}