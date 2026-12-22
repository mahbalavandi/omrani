import 'package:flutter/material.dart';
import 'package:tankhah/core/widgets/backup_restore_dialog.dart';
import 'package:tankhah/features/documents/screens/documents_list_screen.dart';
import 'package:tankhah/features/documents/screens/issue_document_screen.dart';

class DocumentsWorkspaceScreen extends StatefulWidget {
  const DocumentsWorkspaceScreen({super.key});

  @override
  State<DocumentsWorkspaceScreen> createState() =>
      _DocumentsWorkspaceScreenState();
}

class _DocumentsWorkspaceScreenState extends State<DocumentsWorkspaceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<State<IssueDocumentScreen>> _issueKey = GlobalKey();
  final GlobalKey<State<DocumentsListScreen>> _documentsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> refreshData() async {
    final issueState = _issueKey.currentState;
    final documentsState = _documentsKey.currentState;
    if (issueState != null) {
      await (issueState as dynamic).refreshData();
    }
    if (documentsState != null) {
      await (documentsState as dynamic).refreshData();
    }
  }

  Future<void> _refreshCurrentTab() async {
    final state = _tabController.index == 0
        ? _issueKey.currentState
        : _documentsKey.currentState;
    if (state != null) await (state as dynamic).refreshData();
  }

  void _showDocuments() => _tabController.animateTo(1);

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width > 850;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('صدور سند'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'صدور سند مالی جدید'),
              Tab(text: 'اسناد صادرشده'),
            ],
          ),
          actions: [
            if (isDesktop)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Text(
                    'ذخیره (Ctrl+S) | ردیف جدید (Alt+N)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            if (!isDesktop)
              BackupRestoreAction(onDatabaseRestored: refreshData),
            IconButton(
              tooltip: 'به‌روزرسانی اطلاعات',
              onPressed: _refreshCurrentTab,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            IssueDocumentScreen(
              key: _issueKey,
              showAppBar: false,
              onOpenDocuments: _showDocuments,
            ),
            DocumentsListScreen(key: _documentsKey, showAppBar: false),
          ],
        ),
      ),
    );
  }
}
