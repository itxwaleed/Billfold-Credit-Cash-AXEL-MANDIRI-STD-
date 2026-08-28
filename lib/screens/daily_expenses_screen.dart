import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/storage_service.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_card.dart';
import '../widgets/add_transaction_modal.dart';

class DailyExpensesScreen extends StatefulWidget {
  final StorageService storageService;

  const DailyExpensesScreen({
    super.key,
    required this.storageService,
  });

  @override
  State<DailyExpensesScreen> createState() => _DailyExpensesScreenState();
}

class _DailyExpensesScreenState extends State<DailyExpensesScreen> {
  String _searchQuery = '';
  TransactionType? _filterType;

  void _openAddTransaction(BuildContext context, [TransactionModel? tx]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddTransactionModal(
        storageService: widget.storageService,
        existingTransaction: tx,
      ),
    );
  }

  Map<String, List<TransactionModel>> _groupTransactionsByDate(List<TransactionModel> txs) {
    final Map<String, List<TransactionModel>> grouped = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final tx in txs) {
      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      String key;

      if (txDate == today) {
        key = 'Today';
      } else if (txDate == yesterday) {
        key = 'Yesterday';
      } else {
        key = DateFormat('EEEE, MMM dd, yyyy').format(tx.date);
      }

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(tx);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter transactions
    var filtered = widget.storageService.transactions.where((tx) {
      final matchesSearch = _searchQuery.isEmpty ||
          tx.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          tx.note.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesType = _filterType == null || tx.type == _filterType;
      return matchesSearch && matchesType;
    }).toList();

    final groupedMap = _groupTransactionsByDate(filtered);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Header
              Text(
                'Daily Breakdown',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 14),

              // Search Bar
              TextField(
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search transactions...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),

              // Solid Filter Chips Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('ALL', null, isDark),
                    const SizedBox(width: 8),
                    _buildFilterChip('EXPENSES', TransactionType.expense, isDark),
                    const SizedBox(width: 8),
                    _buildFilterChip('INCOME', TransactionType.income, isDark),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Transactions List grouped by day
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.search_off, size: 50, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              _searchQuery.isNotEmpty ? 'No matching results found' : 'No transactions recorded',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: groupedMap.keys.length,
                        itemBuilder: (context, index) {
                          final dateKey = groupedMap.keys.elementAt(index);
                          final dayTxs = groupedMap[dateKey]!;

                          // Calculate total daily balance
                          double dayTotal = 0;
                          for (var t in dayTxs) {
                            dayTotal += (t.type == TransactionType.income ? t.amount : -t.amount);
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Date Section Header Card
                              Container(
                                margin: const EdgeInsets.only(top: 8, bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      dateKey.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.8,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                    ),
                                    Text(
                                      '${dayTotal >= 0 ? '+' : ''}${widget.storageService.currencySymbol}${dayTotal.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: dayTotal >= 0 ? AppColors.income : AppColors.expense,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Items in this day
                              ...dayTxs.map(
                                (tx) => TransactionCard(
                                  transaction: tx,
                                  storageService: widget.storageService,
                                  onTap: () => _openAddTransaction(context, tx),
                                  onDelete: () => widget.storageService.deleteTransaction(tx.id),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, TransactionType? type, bool isDark) {
    final isSelected = _filterType == type;
    final color = type == TransactionType.expense
        ? AppColors.expense
        : (type == TransactionType.income ? AppColors.income : AppColors.primary);

    return GestureDetector(
      onTap: () => setState(() => _filterType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : (isDark ? AppColors.darkCard : AppColors.lightCard),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            color: isSelected
                ? Colors.white
                : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
          ),
        ),
      ),
    );
  }
}
