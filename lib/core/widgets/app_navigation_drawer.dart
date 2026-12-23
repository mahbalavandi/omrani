import 'package:flutter/material.dart';

import 'backup_restore_dialog.dart';

class AppNavigationDestination {
  final String title;
  final String shortcutLabel;
  final IconData icon;
  final IconData selectedIcon;

  const AppNavigationDestination({
    required this.title,
    required this.shortcutLabel,
    required this.icon,
    required this.selectedIcon,
  });

  static const items = [
    AppNavigationDestination(
      title: 'صدور سند',
      shortcutLabel: 'F1',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
    ),
    AppNavigationDestination(
      title: 'تخصیص و اصلاحیه',
      shortcutLabel: 'F2',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet,
    ),
    AppNavigationDestination(
      title: 'اشخاص و حساب‌ها',
      shortcutLabel: 'F3',
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
    ),
    AppNavigationDestination(
      title: 'تعاریف پایه',
      shortcutLabel: 'F4',
      icon: Icons.settings_suggest_outlined,
      selectedIcon: Icons.settings_suggest,
    ),
    AppNavigationDestination(
      title: 'گزارش مانده‌ها',
      shortcutLabel: 'F5',
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics,
    ),
    AppNavigationDestination(
      title: 'خدمات/خریدها',
      shortcutLabel: 'F6',
      icon: Icons.request_quote_outlined,
      selectedIcon: Icons.request_quote,
    ),
    AppNavigationDestination(
      title: 'تنظیمات',
      shortcutLabel: 'F7',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
    ),
  ];
}

class AppNavigationScope extends InheritedWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onBackup;

  const AppNavigationScope({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onBackup,
    required super.child,
  });

  static AppNavigationScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppNavigationScope>();

  @override
  bool updateShouldNotify(AppNavigationScope oldWidget) =>
      selectedIndex != oldWidget.selectedIndex ||
      onDestinationSelected != oldWidget.onDestinationSelected ||
      onBackup != oldWidget.onBackup;
}

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final navigation = AppNavigationScope.maybeOf(context);
    if (navigation == null) return const Drawer();

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Icon(Icons.account_balance, size: 40, color: Colors.indigo),
                  SizedBox(height: 8),
                  Text(
                    'بودجه و سند',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (var index = 0;
                      index < AppNavigationDestination.items.length;
                      index++)
                    _destinationTile(
                      context,
                      navigation,
                      index,
                      AppNavigationDestination.items[index],
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: const Text('پشتیبان‌گیری و بازیابی دیتابیس'),
              onTap: () {
                Navigator.of(context).pop();
                navigation.onBackup();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _destinationTile(
    BuildContext context,
    AppNavigationScope navigation,
    int index,
    AppNavigationDestination destination,
  ) {
    final selected = navigation.selectedIndex == index;
    return ListTile(
      selected: selected,
      leading: Icon(selected ? destination.selectedIcon : destination.icon),
      title: Text('${destination.title} (${destination.shortcutLabel})'),
      onTap: () {
        Navigator.of(context).pop();
        navigation.onDestinationSelected(index);
      },
    );
  }
}

Widget? appNavigationDrawer(BuildContext context) {
  final isDesktop = MediaQuery.sizeOf(context).width > 850;
  return isDesktop || AppNavigationScope.maybeOf(context) == null
      ? null
      : const AppNavigationDrawer();
}
