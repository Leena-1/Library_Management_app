import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_colors.dart';

class AdminSubAdminScreen extends StatefulWidget {
  const AdminSubAdminScreen({super.key});
  @override
  State<AdminSubAdminScreen> createState() => _AdminSubAdminScreenState();
}

class _AdminSubAdminScreenState extends State<AdminSubAdminScreen> {
  final _form     = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure   = true;
  bool _saving    = false;
  String? _success;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _addSubAdmin() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _saving = true; _success = null; _error = null; });

    try {
      // Call register endpoint with role = "admin"
      // Only an existing admin can do this (the backend accepts role=admin in register)
      final res = await AuthService().register(
        _nameCtrl.text.trim(),
        _emailCtrl.text.trim(),
        '',     // phone — optional for admin
        _passCtrl.text,
        'admin',
      );

      if (!mounted) return;
      if (res['token'] != null) {
        setState(() {
          _success =
              'Sub-admin "${_nameCtrl.text.trim()}" created successfully!';
        });
        _nameCtrl.clear();
        _emailCtrl.clear();
        _passCtrl.clear();
      } else {
        setState(() {
          _error = (res['message'] ?? 'Failed to create sub-admin') as String;
        });
      }
    } catch (_) {
      setState(() { _error = 'Connection error'; });
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adminColor,
        foregroundColor: Colors.white,
        title: const Text('Add Sub-Admin',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.adminColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.adminColor.withOpacity(0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppColors.adminColor, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Creating a Sub-Admin',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.adminColor)),
                      SizedBox(height: 4),
                      Text(
                        'Sub-admins have the same privileges as the main admin. '
                        'They can manage books and view all users.',
                        style: TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Form card
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _form,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('Sub-Admin Details',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _nameCtrl,
                    decoration: inputDeco(
                        'Username', Icons.person_outline,
                        color: AppColors.adminColor),
                    validator: (v) =>
                        v!.isEmpty ? 'Enter username' : null,
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDeco('Email', Icons.email_outlined,
                        color: AppColors.adminColor),
                    validator: (v) =>
                        v!.isEmpty ? 'Enter email' : null,
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: inputDeco(
                      'Password',
                      Icons.lock_outline,
                      color: AppColors.adminColor,
                      suffix: IconButton(
                        icon: Icon(_obscure
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) =>
                        v!.length < 6 ? 'Min 6 characters' : null,
                  ),
                  const SizedBox(height: 24),

                  buildElevatedBtn(
                    'Create Sub-Admin',
                    _saving ? null : _addSubAdmin,
                    loading: _saving,
                    color: AppColors.adminColor,
                  ),
                ]),
              ),
            ),
          ),

          // Success / Error messages
          if (_success != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade300),
              ),
              child: Row(children: [
                const Icon(Icons.check_circle_rounded,
                    color: Colors.green, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(_success!,
                      style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade300),
              ),
              child: Row(children: [
                const Icon(Icons.error_outline_rounded,
                    color: Colors.red, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(_error!,
                      style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ],
        ]),
      ),
    );
  }
}
