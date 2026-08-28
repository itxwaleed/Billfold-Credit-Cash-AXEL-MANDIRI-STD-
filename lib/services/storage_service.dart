import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;

  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
  });
}

class StorageService extends ChangeNotifier {
  static const String _keyTransactions = 'billfold_transactions_v1';
  static const String _keyCategories = 'billfold_categories_v1';
  static const String _keyCurrency = 'billfold_currency_code_v1';
  static const String _keyMonthlyBudget = 'billfold_monthly_budget_v1';
  static const String _keyThemeMode = 'billfold_theme_mode_v1';

  static const List<CurrencyInfo> availableCurrencies = [
    CurrencyInfo(code: 'USD', symbol: '\$', name: 'US Dollar'),
    CurrencyInfo(code: 'EUR', symbol: '€', name: 'Euro'),
    CurrencyInfo(code: 'GBP', symbol: '£', name: 'British Pound'),
    CurrencyInfo(code: 'INR', symbol: '₹', name: 'Indian Rupee'),
    CurrencyInfo(code: 'PKR', symbol: 'Rs', name: 'Pakistani Rupee'),
    CurrencyInfo(code: 'CAD', symbol: 'CA\$', name: 'Canadian Dollar'),
    CurrencyInfo(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar'),
    CurrencyInfo(code: 'JPY', symbol: '¥', name: 'Japanese Yen'),
    CurrencyInfo(code: 'AED', symbol: 'AED', name: 'UAE Dirham'),
    CurrencyInfo(code: 'SAR', symbol: 'SAR', name: 'Saudi Riyal'),
  ];

  late SharedPreferences _prefs;
  bool _isInitialized = false;

  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];
  String _currencyCode = 'USD';
  double _monthlyBudget = 2500.0;
  ThemeMode _themeMode = ThemeMode.system;

  bool get isInitialized => _isInitialized;
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<CategoryModel> get categories =>
      _categories.isNotEmpty ? List.unmodifiable(_categories) : List.unmodifiable(CategoryModel.defaultCategories);
  String get currencyCode => _currencyCode;
  double get monthlyBudget => _monthlyBudget;
  ThemeMode get themeMode => _themeMode;

  CurrencyInfo get activeCurrency {
    return availableCurrencies.firstWhere(
      (c) => c.code == _currencyCode,
      orElse: () => availableCurrencies.first,
    );
  }

  String get currencySymbol => activeCurrency.symbol;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadCategories();
    await _loadTransactions();
    _loadSettings();
    _isInitialized = true;
    notifyListeners();
  }

  // --- Category Persistence ---
  Future<void> _loadCategories() async {
    final rawJson = _prefs.getString(_keyCategories);
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(rawJson);
        _categories = decoded.map((item) => CategoryModel.fromJson(item)).toList();
      } catch (e) {
        _categories = List.from(CategoryModel.defaultCategories);
      }
    } else {
      _categories = List.from(CategoryModel.defaultCategories);
      await _saveCategories();
    }
  }

  Future<void> _saveCategories() async {
    final rawJson = jsonEncode(_categories.map((c) => c.toJson()).toList());
    await _prefs.setString(_keyCategories, rawJson);
    notifyListeners();
  }

  Future<void> addCategory(CategoryModel category) async {
    _categories.add(category);
    await _saveCategories();
  }

  Future<void> updateCategory(CategoryModel category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      await _saveCategories();
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    _categories.removeWhere((c) => c.id == categoryId && !c.isDefault);
    await _saveCategories();
  }

  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  // --- Transaction Persistence ---
  Future<void> _loadTransactions() async {
    final rawJson = _prefs.getString(_keyTransactions);
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(rawJson);
        _transactions = decoded.map((item) => TransactionModel.fromJson(item)).toList();
        // Sort descending by date
        _transactions.sort((a, b) => b.date.compareTo(a.date));
      } catch (e) {
        _transactions = [];
      }
    } else {
      _transactions = [];
    }
  }

  Future<void> _saveTransactions() async {
    // Sort descending by date
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    final rawJson = jsonEncode(_transactions.map((t) => t.toJson()).toList());
    await _prefs.setString(_keyTransactions, rawJson);
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    _transactions.add(transaction);
    await _saveTransactions();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      await _saveTransactions();
    }
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((t) => t.id == id);
    await _saveTransactions();
  }

  // --- Settings Persistence ---
  void _loadSettings() {
    _currencyCode = _prefs.getString(_keyCurrency) ?? 'USD';
    _monthlyBudget = _prefs.getDouble(_keyMonthlyBudget) ?? 2500.0;
    final themeStr = _prefs.getString(_keyThemeMode) ?? 'system';
    if (themeStr == 'light') {
      _themeMode = ThemeMode.light;
    } else if (themeStr == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    String themeStr = 'system';
    if (mode == ThemeMode.light) themeStr = 'light';
    if (mode == ThemeMode.dark) themeStr = 'dark';
    await _prefs.setString(_keyThemeMode, themeStr);
    notifyListeners();
  }

  Future<void> setCurrencyCode(String code) async {
    _currencyCode = code;
    await _prefs.setString(_keyCurrency, code);
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double amount) async {
    _monthlyBudget = amount;
    await _prefs.setDouble(_keyMonthlyBudget, amount);
    notifyListeners();
  }

  // --- Reset & Demo Data ---
  Future<void> resetAllData() async {
    _transactions.clear();
    _categories = List.from(CategoryModel.defaultCategories);
    await _prefs.remove(_keyTransactions);
    await _saveCategories();
    notifyListeners();
  }

  Future<void> populateDemoData() async {
    final now = DateTime.now();

    _transactions = [
      TransactionModel(
        id: 'tx_demo_1',
        title: 'Monthly Salary',
        amount: 3200.00,
        type: TransactionType.income,
        categoryId: 'cat_salary',
        date: DateTime(now.year, now.month, 1, 9, 0),
        paymentMethod: 'Bank Transfer',
        note: 'Direct Deposit',
      ),
      TransactionModel(
        id: 'tx_demo_2',
        title: 'Grocery Supermarket',
        amount: 145.80,
        type: TransactionType.expense,
        categoryId: 'cat_food',
        date: DateTime(now.year, now.month, now.day, 14, 30),
        paymentMethod: 'Card',
        note: 'Weekly essentials',
      ),
      TransactionModel(
        id: 'tx_demo_3',
        title: 'Freelance Project',
        amount: 650.00,
        type: TransactionType.income,
        categoryId: 'cat_freelance',
        date: DateTime(now.year, now.month, now.day - 1, 11, 15),
        paymentMethod: 'Digital Wallet',
        note: 'Website UI Design',
      ),
      TransactionModel(
        id: 'tx_demo_4',
        title: 'Electricity & Gas Bill',
        amount: 98.50,
        type: TransactionType.expense,
        categoryId: 'cat_utilities',
        date: DateTime(now.year, now.month, now.day - 2, 16, 45),
        paymentMethod: 'Card',
        note: 'Utility payments',
      ),
      TransactionModel(
        id: 'tx_demo_5',
        title: 'New Wireless Earbuds',
        amount: 120.00,
        type: TransactionType.expense,
        categoryId: 'cat_shopping',
        date: DateTime(now.year, now.month, now.day - 3, 18, 20),
        paymentMethod: 'Card',
        note: 'Tech accessory',
      ),
      TransactionModel(
        id: 'tx_demo_6',
        title: 'Uber Ride City Center',
        amount: 24.50,
        type: TransactionType.expense,
        categoryId: 'cat_transport',
        date: DateTime(now.year, now.month, now.day - 4, 20, 10),
        paymentMethod: 'Digital Wallet',
        note: 'Commute',
      ),
      TransactionModel(
        id: 'tx_demo_7',
        title: 'Cinema & Snacks',
        amount: 42.00,
        type: TransactionType.expense,
        categoryId: 'cat_entertainment',
        date: DateTime(now.year, now.month, now.day - 5, 21, 00),
        paymentMethod: 'Cash',
        note: 'Weekend movie',
      ),
    ];

    await _saveTransactions();
  }

  // Helper Analytics Calculations
  double get totalIncome {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get netBalance => totalIncome - totalExpense;

  double getMonthlyIncome(int year, int month) {
    return _transactions
        .where((t) => t.type == TransactionType.income && t.date.year == year && t.date.month == month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double getMonthlyExpense(int year, int month) {
    return _transactions
        .where((t) => t.type == TransactionType.expense && t.date.year == year && t.date.month == month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  Map<String, double> getMonthlyExpensesByCategory(int year, int month) {
    final Map<String, double> categoryTotals = {};
    final monthlyExpenses = _transactions.where(
      (t) => t.type == TransactionType.expense && t.date.year == year && t.date.month == month,
    );

    for (final tx in monthlyExpenses) {
      categoryTotals[tx.categoryId] = (categoryTotals[tx.categoryId] ?? 0) + tx.amount;
    }
    return categoryTotals;
  }
}
