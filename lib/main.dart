import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:tankhah/core/widgets/backup_restore_dialog.dart';
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';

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
  final GlobalKey<State<PersonsAccountsScreen>> _personsKey = GlobalKey();
  final GlobalKey<State<BaseDefinitionsScreen>> _definitionsKey = GlobalKey();
  final GlobalKey<State<ReportsScreen>> _reportsKey = GlobalKey();
  final GlobalKey<State<WorkItemsScreen>> _workItemsKey = GlobalKey();
  final GlobalKey<State<SettingsScreen>> _settingsKey = GlobalKey();
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    DocumentsWorkspaceScreen(key: _issueDocKey),
    AllocationScreen(key: _allocationKey),
    PersonsAccountsScreen(key: _personsKey),
    BaseDefinitionsScreen(key: _definitionsKey),
    ReportsScreen(key: _reportsKey),
    WorkItemsScreen(key: _workItemsKey),
    SettingsScreen(key: _settingsKey),
  ];

  void _selectTab(int index) {
    if (index >= 0 && index < _pages.length) {
      setState(() => _selectedIndex = index);
      if (index == 0) {
        (_issueDocKey.currentState as dynamic)?.refreshData();
      } else if (index == 1) {
        (_allocationKey.currentState as dynamic)?.refreshData();
      } else if (index == 2) {
        (_personsKey.currentState as dynamic)?.refreshData();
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
            child: AppNavigationScope(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              onBackup: _openBackupDialog,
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
                        destinations: AppNavigationDestination.items.map((d) {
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
      builder: (_) => BackupRestoreDialog(
        onDatabaseRestored: () async {
          await (_issueDocKey.currentState as dynamic)?.refreshData();
          await (_allocationKey.currentState as dynamic)?.refreshData();
          await (_personsKey.currentState as dynamic)?.refreshData();
          await (_definitionsKey.currentState as dynamic)?.refreshData();
          await (_reportsKey.currentState as dynamic)?.refreshData();
          await (_workItemsKey.currentState as dynamic)?.refreshData();
          await (_settingsKey.currentState as dynamic)?.refreshData();
        },
      ),
    );
  }
}
