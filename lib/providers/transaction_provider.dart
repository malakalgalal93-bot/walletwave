
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/sample_transactions.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository _repository = TransactionRepository();

  List<Transaction> _transactions = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // تهيئة البيانات وتحميلها
  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final settingsBox = await Hive.openBox('walletwave_settings');

      final alreadySeeded = settingsBox.get(
        'sampleDataSeeded',
        defaultValue: false,
      );

      if (alreadySeeded != true) {
        for (final transaction in sampleTransactions) {
          await _repository.add(transaction);
        }

        await settingsBox.put('sampleDataSeeded', true);
      }

      _transactions = await _repository.getAll();
    } catch (e) {
      _errorMessage = 'Could not load transactions.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // تحميل المعاملات
  Future<void> loadTransactions() async {
    try {
      _transactions = await _repository.getAll();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Could not load transactions.';
    }

    notifyListeners();
  }

  // إضافة معاملة
  Future<void> addTransaction(Transaction transaction) async {
    await _repository.add(transaction);
    await loadTransactions();
  }

  // تعديل معاملة
  Future<void> updateTransaction(Transaction transaction) async {
    await _repository.update(transaction);
    await loadTransactions();
  }

  // حذف معاملة
  Future<void> deleteTransaction(String id) async {
    await _repository.delete(id);
    await loadTransactions();
  }
}
