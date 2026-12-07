import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../providers/transaction_provider.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  final List<Color> chartColors = const [
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.pink,
    Colors.amber,
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    final now = DateTime.now();

    final monthlyExpenses = provider.transactions.where((transaction) {
      return transaction.isExpense &&
          transaction.date.year == now.year &&
          transaction.date.month == now.month;
    }).toList();

    final Map<String, double> categoryExpenses = {};

    for (final transaction in monthlyExpenses) {
      categoryExpenses[transaction.category] =
          (categoryExpenses[transaction.category] ?? 0) +
              transaction.amount;
    }

    final totalExpenses = categoryExpenses.values.fold<double>(
      0,
      (sum, amount) => sum + amount,
    );

    final categories = categoryExpenses.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        centerTitle: true,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null
              ? Center(child: Text(provider.errorMessage!))
              : totalExpenses == 0
                  ? const Center(
                      child: Text('No expenses this month'),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Monthly Expenses',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  const Text(
                                    'Total Expenses',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    totalExpenses.toStringAsFixed(2),
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Expenses by Category',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 230,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 35,
                                sections: List.generate(
                                  categories.length,
                                  (index) {
                                    final entry = categories[index];

                                    return PieChartSectionData(
                                      value: entry.value,
                                      color: chartColors[
                                          index % chartColors.length],
                                      title:
                                          '${(entry.value / totalExpenses * 100).toStringAsFixed(0)}%',
                                      radius: 75,
                                      titleStyle: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Category Details',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(categories.length, (index) {
                            final entry = categories[index];

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: chartColors[
                                    index % chartColors.length],
                                radius: 10,
                              ),
                              title: Text(entry.key),
                              trailing: Text(
                                entry.value.toStringAsFixed(2),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
    );
  }
}