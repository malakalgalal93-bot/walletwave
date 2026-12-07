import 'package:shared_preferences/shared_preferences.dart';

class BudgetService {
  String _getKey(DateTime month) {
    return 'monthly_budget_${month.year}_${month.month}';
  }

  Future<double> getBudget(DateTime month) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_getKey(month)) ?? 0.0;
  }

  Future<void> saveBudget(DateTime month, double amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_getKey(month), amount);
  }
}