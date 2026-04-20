import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../widgets/app_colors.dart';
import 'admin_books_screen.dart';
import 'admin_users_screen.dart';
import 'admin_subadmin_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _idx = 0;

  static const _pages = [
    AdminBooksScreen(),
    AdminUsersScreen(),
  ];
  static const _titles = ['Book Management', 'Users & Activity'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      Provider.of<BookProvider>(context, listen: false).fetchBooks(token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adminColor,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(children: [
          const Icon(Icons.admin_panel_settings_rounded, size: 24),
          const SizedBox(width: 8),
          Text(_titles[_idx],
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
        actions: [
          if (_idx == 0)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                final token = Provider.of<AuthProvider>(context,
                        listen: false)
                    .token;
                Provider.of<BookProvider>(context, listen: false)
                    .fetchBooks(token);
              },
            ),
          // ── Add Sub-Admin button ────────────────────────────────────
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Add Sub-Admin',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const AdminSubAdminScreen()),
            ),
          ),
          // ── Logout ──────────────────────────────────────────────────
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await auth.logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/', (_) => false);
              }
            },
          ),
        ],
      ),
      body: IndexedStack(index: _idx, children: _pages),
      floatingActionButton: _idx == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.adminColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add Book'),
              onPressed: () => showBookFormDialog(context),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.adminColor.withOpacity(0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon:
                Icon(Icons.menu_book, color: AppColors.adminColor),
            label: 'Books',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon:
                Icon(Icons.people_rounded, color: AppColors.adminColor),
            label: 'Users',
          ),
        ],
      ),
    );
  }
}
