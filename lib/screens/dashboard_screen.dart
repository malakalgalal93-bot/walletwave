import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../widgets/budget_card.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late DateTime selectedMonth;

  @override
  void initState() {
    super.initState();
    selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  }

  List<Transaction> getMonthlyTransactions(List<Transaction> transactions) {
    return transactions.where((transaction) {
      return transaction.date.year == selectedMonth.year &&
          transaction.date.month == selectedMonth.month;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  void _previousMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
    });
  }

  void _showMessage(String message) {
    final colors = Theme.of(context).colorScheme;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: colors.surface,
          behavior: SnackBarBehavior.floating,
          content: Text(message, style: TextStyle(color: colors.onSurface)),
        ),
      );
  }

  Future<void> _addTransaction() async {
    final result = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
    );

    if (!mounted || result == null) return;

    try {
      await context.read<TransactionProvider>().addTransaction(result);

      if (!mounted) return;
      _showMessage('Transaction saved successfully.');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not save transaction.');
    }
  }

  Future<void> _editTransaction(Transaction transaction) async {
    final result = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddTransactionScreen(existingTransaction: transaction),
      ),
    );

    if (!mounted || result == null) return;

    try {
      await context.read<TransactionProvider>().updateTransaction(result);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not update transaction.');
    }
  }

  Future<void> _deleteTransaction(Transaction transaction) async {
    try {
      await context.read<TransactionProvider>().deleteTransaction(
        transaction.id,
      );

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      final colors = Theme.of(context).colorScheme;

      final snackBarController = messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          backgroundColor: colors.surface,
          behavior: SnackBarBehavior.floating,
          content: Text(
            '${transaction.title} deleted',
            style: TextStyle(color: colors.onSurface),
          ),
          action: SnackBarAction(
            label: 'Undo',
            textColor: colors.primary,
            onPressed: () async {
              try {
                await context.read<TransactionProvider>().addTransaction(
                  transaction,
                );
              } catch (e) {
                if (!mounted) return;
                _showMessage('Could not restore transaction.');
              }
            },
          ),
        ),
      );

      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          snackBarController.close();
        }
      });
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not delete transaction.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    final monthTransactions = getMonthlyTransactions(provider.transactions);

    final income = monthTransactions
        .where((t) => !t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final expenses = monthTransactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final balance = income - expenses;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        title: Text(
          'WalletWave',
          style: TextStyle(fontWeight: FontWeight.bold, color: colors.primary),
        ),
        elevation: 0,
      ),

      body: provider.isLoading
          ? Center(child: CircularProgressIndicator(color: colors.primary))
          : provider.errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    provider.errorMessage!,
                    style: TextStyle(color: colors.onSurface),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TransactionProvider>().initialize();
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _previousMonth,
                        icon: Icon(Icons.chevron_left, color: colors.primary),
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(selectedMonth),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colors.primary,
                        ),
                      ),
                      IconButton(
                        onPressed: _nextMonth,
                        icon: Icon(Icons.chevron_right, color: colors.primary),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  BalanceCard(
                    balance: balance,
                    income: income,
                    expenses: expenses,
                  ),

                  const SizedBox(height: 16),

                  BudgetCard(month: selectedMonth, expenses: expenses),

                  const SizedBox(height: 28),

                  Text(
                    'Transactions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (monthTransactions.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.receipt_long,
                              size: 50,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No transactions this month',
                              style: TextStyle(
                                color: theme.disabledColor,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: monthTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = monthTransactions[index];

                      return Dismissible(
                        key: ValueKey(transaction.id),
                        direction: DismissDirection.endToStart,

                        background: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.only(right: 20),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),

                        onDismissed: (_) {
                          _deleteTransaction(transaction);
                        },

                        child: Card(
                          color: theme.cardColor,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              _editTransaction(transaction);
                            },
                            child: TransactionTile(transaction: transaction),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: provider.isLoading || provider.errorMessage != null
            ? null
            : _addTransaction,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        child: const Icon(Icons.add),
      ),
    );
  }
}
