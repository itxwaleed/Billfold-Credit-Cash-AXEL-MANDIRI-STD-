import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final StorageService storageService;

  const SettingsScreen({
    super.key,
    required this.storageService,
  });

  void _showCurrencyPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Active Currency',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: StorageService.availableCurrencies.length,
                  itemBuilder: (context, index) {
                    final curr = StorageService.availableCurrencies[index];
                    final isSelected = storageService.currencyCode == curr.code;

                    return ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      selected: isSelected,
                      selectedTileColor: isDark ? AppColors.darkSurface : AppColors.lightBackground,
                      leading: CircleAvatar(
                        backgroundColor: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.2),
                        child: Text(
                          curr.symbol,
                          style: TextStyle(
                            color: isSelected ? Colors.white : (isDark ? Colors.white : Colors.black),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(curr.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(curr.code),
                      trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                      onTap: () {
                        storageService.setCurrencyCode(curr.code);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSetBudgetDialog(BuildContext context) {
    final budgetController = TextEditingController(
      text: storageService.monthlyBudget.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Monthly Budget'),
        content: TextField(
          controller: budgetController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(storageService.currencySymbol, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            labelText: 'Target Monthly Budget',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(budgetController.text);
              if (val != null && val > 0) {
                storageService.setMonthlyBudget(val);
                Navigator.pop(ctx);
              }
            },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  }

  void _confirmResetData(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All App Data?'),
        content: const Text(
          'This will permanently delete all recorded income and expense transactions. Default categories will be restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () {
              storageService.resetAllData();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data has been reset.')),
              );
            },
            child: const Text('RESET DATA'),
          ),
        ],
      ),
    );
  }

  void _showThemePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final currentMode = storageService.themeMode;

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select App Theme',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: currentMode == ThemeMode.system ? AppColors.primary : Colors.grey.withOpacity(0.2),
                  child: Icon(
                    Icons.brightness_auto_rounded,
                    color: currentMode == ThemeMode.system ? Colors.white : (isDark ? Colors.white : Colors.black),
                  ),
                ),
                title: const Text('System Default', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Matches your phone device appearance settings'),
                trailing: currentMode == ThemeMode.system ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onTap: () {
                  storageService.setThemeMode(ThemeMode.system);
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: currentMode == ThemeMode.light ? AppColors.primary : Colors.grey.withOpacity(0.2),
                  child: Icon(
                    Icons.light_mode_rounded,
                    color: currentMode == ThemeMode.light ? Colors.white : (isDark ? Colors.white : Colors.black),
                  ),
                ),
                title: const Text('Light Theme', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Clean & crisp bright interface'),
                trailing: currentMode == ThemeMode.light ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onTap: () {
                  storageService.setThemeMode(ThemeMode.light);
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: currentMode == ThemeMode.dark ? AppColors.primary : Colors.grey.withOpacity(0.2),
                  child: Icon(
                    Icons.dark_mode_rounded,
                    color: currentMode == ThemeMode.dark ? Colors.white : (isDark ? Colors.white : Colors.black),
                  ),
                ),
                title: const Text('Dark Theme', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Sleek dark mode interface'),
                trailing: currentMode == ThemeMode.dark ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onTap: () {
                  storageService.setThemeMode(ThemeMode.dark);
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final themeSubtitle = storageService.themeMode == ThemeMode.system
        ? 'System Default'
        : (storageService.themeMode == ThemeMode.light ? 'Light Theme' : 'Dark Theme');

    final themeIcon = storageService.themeMode == ThemeMode.system
        ? Icons.brightness_auto_rounded
        : (storageService.themeMode == ThemeMode.light ? Icons.light_mode_rounded : Icons.dark_mode_rounded);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings & Storage',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 18),

              // 100% Offline Privacy Guarantee Box (Crucial for Play Store Review!)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.income, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.verified_user_outlined, color: AppColors.income, size: 24),
                        SizedBox(width: 10),
                        Text(
                          '100% Offline & Private',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'All your financial records are saved exclusively on your local device storage. No account required, zero network connections, and no tracking.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Preferences Section
              Text(
                'PREFERENCES',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 10),

              // App Theme Setting
              _buildSettingsCard(
                context: context,
                icon: themeIcon,
                iconColor: AppColors.primary,
                title: 'App Theme Mode',
                subtitle: themeSubtitle,
                onTap: () => _showThemePicker(context),
              ),
              const SizedBox(height: 10),

              // Currency Setting
              _buildSettingsCard(
                context: context,
                icon: Icons.attach_money,
                iconColor: AppColors.income,
                title: 'Default Currency',
                subtitle: '${storageService.activeCurrency.name} (${storageService.activeCurrency.symbol})',
                onTap: () => _showCurrencyPicker(context),
              ),
              const SizedBox(height: 10),

              // Monthly Budget Setting
              _buildSettingsCard(
                context: context,
                icon: Icons.pie_chart,
                iconColor: AppColors.warning,
                title: 'Monthly Target Budget',
                subtitle: '${storageService.currencySymbol}${storageService.monthlyBudget.toStringAsFixed(0)}',
                onTap: () => _showSetBudgetDialog(context),
              ),
              const SizedBox(height: 24),

              // Play Store Reviewer Tools & Demo Data Section
              Text(
                'DATA MANAGEMENT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 10),

              // Clear & Reset Data
              _buildSettingsCard(
                context: context,
                icon: Icons.delete_forever,
                iconColor: AppColors.expense,
                title: 'Reset All Data',
                subtitle: 'Delete all income, expense & custom category records',
                onTap: () => _confirmResetData(context),
              ),
              const SizedBox(height: 30),

              // App Version Details Footer
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Billfold Credit Cash v1.0.0 (Play Store Release)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Build for Offline Personal Finance',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: isDark ? AppColors.darkCard : AppColors.lightCard,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onTap: onTap,
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, size: 20),
      ),
    );
  }
}
