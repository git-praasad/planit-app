import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class Expense {
  final String id;
  final String name;
  final double amount;
  final String category;
  final IconData icon;
  final Color iconColor;
  final DateTime date;
  final bool isIncome;

  Expense({
    String? id,
    required this.name,
    required this.amount,
    required this.category,
    this.icon = Icons.receipt,
    this.iconColor = Colors.blue,
    required this.date,
    this.isIncome = false,
  }) : id = id ?? const Uuid().v4();

  double get signedAmount => isIncome ? amount : -amount;

  String get formattedAmount {
    if (isIncome) return '+₹${amount.toStringAsFixed(2)}';
    return '-₹${amount.toStringAsFixed(2)}';
  }

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final txDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(txDay).inDays;

    final h = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final amPm = date.hour >= 12 ? 'PM' : 'AM';
    final m = date.minute.toString().padLeft(2, '0');
    final timeStr = '$h:$m $amPm';

    if (diff == 0) return 'Today, $timeStr';
    if (diff == 1) return 'Yesterday, $timeStr';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, $timeStr';
  }

  // Icon/color name mappings for serialization
  static const _iconMap = {
    'shopping_bag': Icons.shopping_bag,
    'directions_car': Icons.directions_car,
    'subscriptions': Icons.subscriptions,
    'shopping_cart': Icons.shopping_cart,
    'attach_money': Icons.attach_money,
    'receipt': Icons.receipt,
  };

  static const _colorMap = {
    'green': Color(0xFF00C853),
    'blue': Color(0xFF448AFF),
    'red': Color(0xFFFF5252),
    'orange': Color(0xFFFF9100),
    'purple': Color(0xFFE040FB),
  };

  static String _iconToString(IconData icon) {
    for (final entry in _iconMap.entries) {
      if (entry.value.codePoint == icon.codePoint) return entry.key;
    }
    return 'receipt';
  }

  static IconData _stringToIcon(String key) {
    return _iconMap[key] ?? Icons.receipt;
  }

  static String _colorToString(Color color) {
    // Match by closest known color
    if (color.toARGB32() == const Color(0xFF00C853).toARGB32()) return 'green';
    if (color.toARGB32() == const Color(0xFFFF5252).toARGB32()) return 'red';
    if (color.toARGB32() == const Color(0xFFFF9100).toARGB32()) return 'orange';
    if (color.toARGB32() == const Color(0xFFE040FB).toARGB32()) return 'purple';
    return 'blue';
  }

  static Color _stringToColor(String key) {
    return _colorMap[key] ?? const Color(0xFF448AFF);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'category': category,
      'icon': _iconToString(icon),
      'iconColor': _colorToString(iconColor),
      'date': date.toIso8601String(),
      'isIncome': isIncome,
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      icon: _stringToIcon(json['icon'] as String? ?? 'receipt'),
      iconColor: _stringToColor(json['iconColor'] as String? ?? 'blue'),
      date: DateTime.parse(json['date'] as String),
      isIncome: json['isIncome'] as bool? ?? false,
    );
  }
}
