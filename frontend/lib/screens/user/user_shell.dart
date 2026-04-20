import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../widgets/app_colors.dart';
import 'user_books_screen.dart';
import 'user_issues_screen.dart';
import 'user_profile_screen.dart';

class UserShell extends StatefulWidget {
  const UserShell({super.key});
  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int _idx = 0;
  final _issuesKey = GlobalKey<UserIssuesScreenState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      Provider.of<BookProvider>(context, listen: false).fetchBooks(token);
      // Load issues immediately on shell load
      _issuesKey.currentState?.reload();
    });
  }

  void _onTabChange(int i) {
    setState(() => _idx = i);
    // Reload issues every time user taps My Issues tab
    if (i == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _issuesKey.currentState?.reload();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.userColor,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(children: [
          const Icon(Icons.local_library_rounded, size: 24),
          const SizedBox(width: 8),
          Text(_titles[_idx],
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () {
              final token =
                  Provider.of<AuthProvider>(context, listen: false).token;
              if (_idx == 0) {
                Provider.of<BookProvider>(context, listen: false)
                    .fetchBooks(token);
              } else if (_idx == 1) {
                _issuesKey.currentState?.reload();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
              }
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _idx,
        children: [
          const UserBooksScreen(),
          UserIssuesScreen(key: _issuesKey),
          const UserProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: _onTabChange,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.userColor.withOpacity(0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: AppColors.userColor),
            label: 'Books',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon:
                Icon(Icons.bookmark_rounded, color: AppColors.userColor),
            label: 'My Issues',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon:
                Icon(Icons.person_rounded, color: AppColors.userColor),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  static const _titles = ['Book Library', 'My Issued Books', 'My Profile'];
}
