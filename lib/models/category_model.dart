import 'package:flutter/material.dart';

enum CategoryType { expense, income, both }

class CategoryModel {
  final String id;
  final String name;
  final int iconCodePoint;
  final String colorHex; // Solid Hex Color String e.g. "FF10B981"
  final CategoryType type;
  final bool isDefault;

  CategoryModel({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorHex,
    required this.type,
    this.isDefault = false,
  });

  Color get color {
    final hex = colorHex.replaceAll('#', '');
    if (hex.length == 6) {
      return Color(int.parse('FF$hex', radix: 16));
    } else if (hex.length == 8) {
      return Color(int.parse(hex, radix: 16));
    }
    return const Color(0xFF6366F1);
  }

  static final Map<int, IconData> _iconMap = {
    Icons.restaurant.codePoint: Icons.restaurant,
    Icons.shopping_bag.codePoint: Icons.shopping_bag,
    Icons.home.codePoint: Icons.home,
    Icons.directions_car.codePoint: Icons.directions_car,
    Icons.sports_esports.codePoint: Icons.sports_esports,
    Icons.receipt_long.codePoint: Icons.receipt_long,
    Icons.medical_services.codePoint: Icons.medical_services,
    Icons.school.codePoint: Icons.school,
    Icons.flight_takeoff.codePoint: Icons.flight_takeoff,
    Icons.more_horiz.codePoint: Icons.more_horiz,
    Icons.account_balance_wallet.codePoint: Icons.account_balance_wallet,
    Icons.laptop_mac.codePoint: Icons.laptop_mac,
    Icons.trending_up.codePoint: Icons.trending_up,
    Icons.store.codePoint: Icons.store,
    Icons.card_giftcard.codePoint: Icons.card_giftcard,
    Icons.work.codePoint: Icons.work,
    Icons.fitness_center.codePoint: Icons.fitness_center,
    Icons.pets.codePoint: Icons.pets,
  };

  IconData get icon => _iconMap[iconCodePoint] ?? Icons.category;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconCodePoint': iconCodePoint,
      'colorHex': colorHex,
      'type': type.name,
      'isDefault': isDefault,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      iconCodePoint: json['iconCodePoint'] as int,
      colorHex: json['colorHex'] as String,
      type: CategoryType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => CategoryType.expense,
      ),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  // Pre-configured 2026 Solid Color Default Categories
  static List<CategoryModel> defaultCategories = [
    // Expense Categories
    CategoryModel(
      id: 'cat_food',
      name: 'Food & Dining',
      iconCodePoint: Icons.restaurant.codePoint,
      colorHex: 'FFEF4444', // Solid Crimson
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_shopping',
      name: 'Shopping',
      iconCodePoint: Icons.shopping_bag.codePoint,
      colorHex: 'FFEC4899', // Solid Hot Pink
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_housing',
      name: 'Housing & Rent',
      iconCodePoint: Icons.home.codePoint,
      colorHex: 'FF8B5CF6', // Solid Vibrant Purple
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_transport',
      name: 'Transportation',
      iconCodePoint: Icons.directions_car.codePoint,
      colorHex: 'FF3B82F6', // Solid Royal Blue
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_entertainment',
      name: 'Entertainment',
      iconCodePoint: Icons.sports_esports.codePoint,
      colorHex: 'FF06B6D4', // Solid Cyan
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_utilities',
      name: 'Bills & Utilities',
      iconCodePoint: Icons.receipt_long.codePoint,
      colorHex: 'FFF59E0B', // Solid Amber
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_health',
      name: 'Health & Fitness',
      iconCodePoint: Icons.medical_services.codePoint,
      colorHex: 'FF10B981', // Solid Emerald
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_education',
      name: 'Education',
      iconCodePoint: Icons.school.codePoint,
      colorHex: 'FF6366F1', // Solid Electric Indigo
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_travel',
      name: 'Travel & Vacation',
      iconCodePoint: Icons.flight_takeoff.codePoint,
      colorHex: 'FF14B8A6', // Solid Teal
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_misc',
      name: 'General & Misc',
      iconCodePoint: Icons.more_horiz.codePoint,
      colorHex: 'FF64748B', // Solid Slate Gray
      type: CategoryType.expense,
      isDefault: true,
    ),

    // Income Categories
    CategoryModel(
      id: 'cat_salary',
      name: 'Monthly Salary',
      iconCodePoint: Icons.account_balance_wallet.codePoint,
      colorHex: 'FF10B981', // Solid Vivid Emerald
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_freelance',
      name: 'Freelance & Side Gig',
      iconCodePoint: Icons.laptop_mac.codePoint,
      colorHex: 'FF3B82F6', // Solid Electric Blue
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_investment',
      name: 'Investments & Stocks',
      iconCodePoint: Icons.trending_up.codePoint,
      colorHex: 'FF8B5CF6', // Solid Violet
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_business',
      name: 'Business Revenue',
      iconCodePoint: Icons.store.codePoint,
      colorHex: 'FFF59E0B', // Solid Golden Amber
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_gift',
      name: 'Gifts & Rewards',
      iconCodePoint: Icons.card_giftcard.codePoint,
      colorHex: 'FFEC4899', // Solid Pink
      type: CategoryType.income,
      isDefault: true,
    ),
  ];
}
