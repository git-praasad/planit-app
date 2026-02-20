import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../providers/user_provider.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  String _selectedFilter = 'Monthly';

  void _showAddExpenseDialog() {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    bool isIncome = false;
    String category = 'Food & Drink';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF0F1338),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(
                  top: BorderSide(color: AppColors.glassBorder),
                  left: BorderSide(color: AppColors.glassBorder),
                  right: BorderSide(color: AppColors.glassBorder),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Add Transaction',
                    style: Theme.of(ctx)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 20),

                  // Income / Expense toggle
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() => isIncome = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: !isIncome
                                  ? AppColors.accentRed.withValues(alpha: 0.2)
                                  : AppColors.glassFill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: !isIncome
                                    ? AppColors.accentRed
                                    : AppColors.glassBorder,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Expense',
                                style: TextStyle(
                                  color: !isIncome
                                      ? AppColors.accentRed
                                      : AppColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setDialogState(() => isIncome = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isIncome
                                  ? AppColors.accentGreen.withValues(alpha: 0.2)
                                  : AppColors.glassFill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isIncome
                                    ? AppColors.accentGreen
                                    : AppColors.glassBorder,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Income',
                                style: TextStyle(
                                  color: isIncome
                                      ? AppColors.accentGreen
                                      : AppColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _dialogField('Name', 'e.g. Coffee Shop', nameCtrl, ctx),
                  const SizedBox(height: 12),
                  _dialogField('Amount', '0.00', amountCtrl, ctx, isNumber: true),
                  const SizedBox(height: 12),

                  // Category
                  Text('Category',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Food & Drink',
                      'Transport',
                      'Entertainment',
                      'Shopping',
                      'Income',
                      'Other'
                    ]
                        .map((c) => GestureDetector(
                              onTap: () => setDialogState(() => category = c),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: category == c
                                      ? AppColors.accentBlue
                                          .withValues(alpha: 0.2)
                                      : AppColors.glassFill,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: category == c
                                        ? AppColors.accentBlue
                                        : AppColors.glassBorder,
                                  ),
                                ),
                                child: Text(c,
                                    style: TextStyle(
                                      color: category == c
                                          ? AppColors.accentBlue
                                          : AppColors.textSecondary,
                                      fontSize: 12,
                                    )),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 24),

                  // Save
                  GestureDetector(
                    onTap: () {
                      final name = nameCtrl.text.trim();
                      final amount = double.tryParse(amountCtrl.text.trim());
                      if (name.isEmpty || amount == null || amount <= 0) return;

                      final categoryIcons = {
                        'Food & Drink': Icons.shopping_bag,
                        'Transport': Icons.directions_car,
                        'Entertainment': Icons.subscriptions,
                        'Shopping': Icons.shopping_cart,
                        'Income': Icons.attach_money,
                        'Other': Icons.receipt,
                      };

                      context.read<ExpenseProvider>().addExpense(Expense(
                            name: name,
                            amount: amount,
                            category: category,
                            icon: categoryIcons[category] ?? Icons.receipt,
                            iconColor: isIncome
                                ? AppColors.accentGreen
                                : AppColors.accentBlue,
                            date: DateTime.now(),
                            isIncome: isIncome,
                          ));
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: AppColors.blueGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Text('Save Transaction',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _dialogField(
      String label, String hint, TextEditingController ctrl, BuildContext ctx,
      {bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textMuted),
            filled: true,
            fillColor: AppColors.glassFill,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.glassBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.glassBorder),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final expProv = context.watch<ExpenseProvider>();
    final user = context.watch<UserProvider>().user;
    final filtered = expProv.filteredExpenses(_selectedFilter);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
              decoration:
                  const BoxDecoration(gradient: AppColors.backgroundGradient)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: AppColors.blueGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.currency_rupee,
                                color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'My Expenses',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Track your spending, ${user.firstName}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => context.push('/settings'),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.glassFill,
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: const Icon(Icons.settings_outlined,
                              color: AppColors.textSecondary, size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Balance Card
                  GlassContainer(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TOTAL BALANCE',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '₹${expProv.totalBalance.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _balanceStat(
                              'Income',
                              '₹${expProv.totalIncome.toStringAsFixed(0)}',
                              AppColors.accentGreen,
                              Icons.arrow_upward,
                            ),
                            const SizedBox(width: 24),
                            _balanceStat(
                              'Spent',
                              '₹${expProv.totalSpent.toStringAsFixed(0)}',
                              AppColors.accentRed,
                              Icons.arrow_downward,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Filter Chips
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ['Daily', 'Weekly', 'Monthly', 'Yearly']
                          .map((f) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedFilter = f),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: _selectedFilter == f
                                          ? AppColors.accentBlue
                                          : AppColors.glassFill,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: _selectedFilter == f
                                            ? AppColors.accentBlue
                                            : AppColors.glassBorder,
                                      ),
                                    ),
                                    child: Text(
                                      f,
                                      style: TextStyle(
                                        color: _selectedFilter == f
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Transactions Header with Add button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Transactions (${filtered.length})',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      GestureDetector(
                        onTap: _showAddExpenseDialog,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: AppColors.blueGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add, color: Colors.white, size: 16),
                              SizedBox(width: 4),
                              Text('Add',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Transactions List
                  if (filtered.isEmpty)
                    GlassContainer(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Text(
                          'No transactions for this period',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  else
                    ...filtered.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: Key(e.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) =>
                                expProv.deleteExpense(e.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: AppColors.accentRed.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(Icons.delete,
                                  color: AppColors.accentRed),
                            ),
                            child: GlassContainer(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: e.iconColor
                                          .withValues(alpha: 0.15),
                                      borderRadius:
                                          BorderRadius.circular(14),
                                    ),
                                    child: Icon(e.icon,
                                        color: e.iconColor, size: 22),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          e.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          e.formattedDate,
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    e.formattedAmount,
                                    style: TextStyle(
                                      color: e.isIncome
                                          ? AppColors.accentGreen
                                          : AppColors.accentRed,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceStat(
      String label, String amount, Color color, IconData icon) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 11)),
            Text(amount,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
          ],
        ),
      ],
    );
  }
}
