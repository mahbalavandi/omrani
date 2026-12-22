import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:tankhah/core/widgets/backup_restore_dialog.dart';

import 'core/database/database_service.dart';
import 'features/base_definitions/screens/base_definitions_screen.dart';
import 'features/budget_allocation/screens/allocation_screen.dart';
import 'features/documents/screens/documents_workspace_screen.dart';
import 'features/documents/screens/work_items_screen.dart';
import 'features/persons/screens/persons_accounts_screen.dart';
import 'features/reports/screens/reports_screen.dart';
import 'features/settings/screens/settings_screen.dart';

class SwitchTabIntent extends Intent {
  final int index;
  const SwitchTabIntent(this.index);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.instance.database;
  runApp(const AccountingBudgetApp());
}

class AccountingBudgetApp extends StatelessWidget {
  const AccountingBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سامانه حسابداری و کنترل بودجه',
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        PersianMaterialLocalizations.delegate,
        PersianCupertinoLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        fontFamily: 'Vazirmatn',
      ),
      home: const MainShellScreen(),
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<State<DocumentsWorkspaceScreen>> _issueDocKey = GlobalKey();
  final GlobalKey<State<AllocationScreen>> _allocationKey = GlobalKey();
  final GlobalKey<State<ReportsScreen>> _reportsKey = GlobalKey();
  final GlobalKey<State<WorkItemsScreen>> _workItemsKey = GlobalKey();
  final GlobalKey<State<SettingsScreen>> _settingsKey = GlobalKey();
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    DocumentsWorkspaceScreen(key: _issueDocKey),
    AllocationScreen(key: _allocationKey),
    const PersonsAccountsScreen(),
    const BaseDefinitionsScreen(),
    ReportsScreen(key: _reportsKey),
    WorkItemsScreen(key: _workItemsKey),
    SettingsScreen(key: _settingsKey),
  ];

  final List<_NavDestination> _destinations = const [
    _NavDestination(
      title: 'صدور سند',
      shortcutLabel: 'F1',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
    ),
    _NavDestination(
      title: 'تخصیص و اصلاحیه',
      shortcutLabel: 'F2',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet,
    ),
    _NavDestination(
      title: 'اشخاص و حساب‌ها',
      shortcutLabel: 'F3',
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
    ),
    _NavDestination(
      title: 'تعاریف پایه',
      shortcutLabel: 'F4',
      icon: Icons.settings_suggest_outlined,
      selectedIcon: Icons.settings_suggest,
    ),
    _NavDestination(
      title: 'گزارش مانده‌ها',
      shortcutLabel: 'F5',
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics,
    ),
    _NavDestination(
      title: 'خدمات/خریدها',
      shortcutLabel: 'F6',
      icon: Icons.request_quote_outlined,
      selectedIcon: Icons.request_quote,
    ),
    _NavDestination(
      title: 'تنظیمات',
      shortcutLabel: 'F7',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
    ),
  ];

  void _selectTab(int index) {
    if (index >= 0 && index < _pages.length) {
      setState(() => _selectedIndex = index);
      if (index == 0) {
        (_issueDocKey.currentState as dynamic)?.refreshData();
      } else if (index == 1) {
        (_allocationKey.currentState as dynamic)?.refreshData();
      } else if (index == 4) {
        (_reportsKey.currentState as dynamic)?.refreshData();
      } else if (index == 5) {
        (_workItemsKey.currentState as dynamic)?.refreshData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 850;

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.f1): SwitchTabIntent(0),
        SingleActivator(LogicalKeyboardKey.f2): SwitchTabIntent(1),
        SingleActivator(LogicalKeyboardKey.f3): SwitchTabIntent(2),
        SingleActivator(LogicalKeyboardKey.f4): SwitchTabIntent(3),
        SingleActivator(LogicalKeyboardKey.f5): SwitchTabIntent(4),
        SingleActivator(LogicalKeyboardKey.f6): SwitchTabIntent(5),
        SingleActivator(LogicalKeyboardKey.f7): SwitchTabIntent(6),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          SwitchTabIntent: CallbackAction<SwitchTabIntent>(
            onInvoke: (intent) => _selectTab(intent.index),
          ),
        },
        child: Focus(
          autofocus: true,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Row(
                children: [
                  if (isDesktop)
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: _selectTab,
                      labelType: NavigationRailLabelType.all,
                      leading: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          children: [
                            Icon(
                              Icons.account_balance,
                              size: 32,
                              color: Colors.indigo,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'بودجه و سند',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: IconButton(
                              tooltip: 'پشتیبان‌گیری و بازیابی دیتابیس',
                              icon: const Icon(Icons.backup_outlined),
                              onPressed: _openBackupDialog,
                            ),
                          ),
                        ),
                      ),
                      destinations:
                          _destinations.map((d) {
                            return NavigationRailDestination(
                              icon: Icon(d.icon),
                              selectedIcon: Icon(d.selectedIcon),
                              label: Text('${d.title} (${d.shortcutLabel})'),
                            );
                          }).toList(),
                    ),
                  if (isDesktop) const VerticalDivider(width: 1),
                  Expanded(
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: _pages,
                    ),
                  ),
                ],
              ),
              bottomNavigationBar:
                  isDesktop
                      ? null
                      : NavigationBar(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: _selectTab,
                        destinations:
                            _destinations.map((d) {
                              return NavigationDestination(
                                icon: Icon(d.icon),
                                selectedIcon: Icon(d.selectedIcon),
                                label: d.title,
                              );
                            }).toList(),
                      ),
            ),
          ),
        ),
      ),
    );
  }

  void _openBackupDialog() {
    showDialog(
      context: context,
      builder:
          (_) => BackupRestoreDialog(
            onDatabaseRestored: () {
              (_issueDocKey.currentState as dynamic)?.refreshData();
              (_allocationKey.currentState as dynamic)?.refreshData();
              (_reportsKey.currentState as dynamic)?.refreshData();
              (_settingsKey.currentState as dynamic)?.refreshData();
            },
          ),
    );
  }
}

class _NavDestination {
  final String title;
  final String shortcutLabel;
  final IconData icon;
  final IconData selectedIcon;

  const _NavDestination({
    required this.title,
    required this.shortcutLabel,
    required this.icon,
    required this.selectedIcon,
  });
}
