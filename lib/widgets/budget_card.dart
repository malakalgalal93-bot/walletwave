import 'package:flutter/material.dart';
import '../services/budget_service.dart';

class BudgetCard extends StatefulWidget {
  final DateTime month;
  final double expenses;

  const BudgetCard({super.key, required this.month, required this.expenses});

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  final BudgetService _budgetService = BudgetService();

  double budget = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBudget();
  }

  @override
  void didUpdateWidget(covariant BudgetCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.month.year != widget.month.year ||
        oldWidget.month.month != widget.month.month) {
      _loadBudget();
    }
  }

  Future<void> _loadBudget() async {
    final value = await _budgetService.getBudget(widget.month);

    if (!mounted) return;

    setState(() {
      budget = value;
      isLoading = false;
    });
  }

  Future<void> _editBudget() async {
    String enteredAmount = budget > 0 ? budget.toString() : '';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Set Monthly Budget'),
          content: TextFormField(
            initialValue: enteredAmount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Budget Amount',
              hintText: 'Enter your budget',
            ),
            onChanged: (value) {
              enteredAmount = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = double.tryParse(enteredAmount.trim());

                if (value != null && value > 0) {
                  Navigator.of(dialogContext).pop(enteredAmount);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted || result == null) return;

    final amount = double.tryParse(result.trim());

    if (amount == null || amount <= 0) return;

    await _budgetService.saveBudget(widget.month, amount);

    if (!mounted) return;

    setState(() {
      budget = amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = budget > 0
        ? (widget.expenses / budget).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final isOverLimit = budget > 0 && widget.expenses > budget;

    final isWarning = budget > 0 && widget.expenses / budget > 0.8;

    final progressColor = isWarning ? Colors.red : Colors.green;

    return Card(
      color: Theme.of(context).cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Monthly Budget',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: _editBudget,
                  icon: const Icon(Icons.edit),
                ),
              ],
            ),

            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (budget == 0)
              const Text('Set your monthly budget to get started.')
            else ...[
              Text(
                '${widget.expenses.toStringAsFixed(2)} / ${budget.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 12),

              LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                color: progressColor,
                borderRadius: BorderRadius.circular(10),
              ),

              const SizedBox(height: 10),

              if (isWarning)
                Text(
                  isOverLimit
                      ? 'You have exceeded your monthly budget!'
                      : 'Warning: You have used more than 80% of your budget.',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                Text(
                  '${(widget.expenses / budget * 100).toStringAsFixed(1)}% of budget used',
                  style: const TextStyle(color: Colors.green),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
