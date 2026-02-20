import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_model.dart';

class ExpenseProvider extends ChangeNotifier {
  static const _storageKey = 'expenses_data';
  final List<Expense> _expenses = [];
  bool _isLoaded = false;

  ExpenseProvider() {
    _loadExpenses();
  }

  List<Expense> get expenses => List.unmodifiable(_expenses);

  double get totalBalance {
    double balance = 0;
    for (final e in _expenses) {
      balance += e.signedAmount;
    }
    return balance;
  }

  double get totalSpent {
    double spent = 0;
    for (final e in _expenses) {
      if (!e.isIncome) spent += e.amount;
    }
    return spent;
  }

  double get totalIncome {
    double income = 0;
    for (final e in _expenses) {
      if (e.isIncome) income += e.amount;
    }
    return income;
  }

  List<Expense> filteredExpenses(String filter) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _expenses.where((e) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      switch (filter) {
        case 'Daily':
          return d == today;
        case 'Weekly':
          return today.difference(d).inDays < 7;
        case 'Monthly':
          return e.date.year == now.year && e.date.month == now.month;
        case 'Yearly':
          return e.date.year == now.year;
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _loadExpenses() async {
    if (_isLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);
    if (data != null) {
      try {
        final List<dynamic> jsonList = jsonDecode(data);
        _expenses.clear();
        _expenses.addAll(jsonList.map((e) => Expense.fromJson(e as Map<String, dynamic>)));
      } catch (_) {
        // Ignore corrupted data
      }
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_expenses.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, data);
  }

  void addExpense(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
    _saveExpenses();
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
    _saveExpenses();
  }
}
