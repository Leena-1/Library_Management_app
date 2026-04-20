import 'package:flutter/material.dart';
import 'login_screen.dart';

class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A237E), Color(0xFF283593), Color(0xFF3949AB)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      )],
                    ),
                    child: const Icon(Icons.local_library_rounded,
                        size: 58, color: Color(0xFF1A237E)),
                  ),
                  const SizedBox(height: 24),
                  const Text('Library Management',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                        color: Colors.white, letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  const Text('Select how you want to continue',
                    style: TextStyle(color: Colors.white70, fontSize: 15)),
                  const SizedBox(height: 56),

                  // User card
                  _RoleCard(
                    role: 'user',
                    icon: Icons.person_rounded,
                    title: 'I am a User',
                    subtitle: 'Browse books, issue & return',
                    color: const Color(0xFF1565C0),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen(role: 'user'))),
                  ),
                  const SizedBox(height: 20),

                  // Admin card
                  _RoleCard(
                    role: 'admin',
                    icon: Icons.admin_panel_settings_rounded,
                    title: 'I am an Admin',
                    subtitle: 'Manage books, users & activity',
                    color: const Color(0xFF4A148C),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen(role: 'admin'))),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String role, title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.role,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.13),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(
                      color: Colors.white, fontSize: 18,
                      fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(
                      color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white60, size: 18),
          ],
        ),
      ),
    );
  }
}
