import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../models/user_model.dart';
import '../../widgets/app_colors.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});
  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _form     = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure   = true;
  bool _saving    = false;
  bool _editing   = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user != null) {
      _nameCtrl.text  = user.name;
      _phoneCtrl.text = user.phone;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final data  = <String, dynamic>{
        'name':  _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
      };
      if (_passCtrl.text.isNotEmpty) data['password'] = _passCtrl.text;

      final res = await UserService().updateProfile(token, data);
      if (!mounted) return;

      if (res['_id'] != null) {
        // Update local user in provider
        final updated = UserModel.fromJson(res,
            token: Provider.of<AuthProvider>(context, listen: false).token);
        Provider.of<AuthProvider>(context, listen: false)
            .updateLocalUser(updated);
        _passCtrl.clear();
        setState(() => _editing = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: Colors.green,
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text((res['message'] ?? 'Update failed') as String),
          backgroundColor: Colors.red,
        ));
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Error updating profile'),
        backgroundColor: Colors.red,
      ));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    if (user == null) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        // Avatar
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(
            color: AppColors.userColor,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(
                color: AppColors.userColor.withOpacity(0.35),
                blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Center(
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              style: const TextStyle(color: Colors.white, fontSize: 36,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(user.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(user.email, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.userColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.person_rounded, size: 14, color: AppColors.userColor),
            const SizedBox(width: 4),
            const Text('User', style: TextStyle(
                color: AppColors.userColor, fontWeight: FontWeight.bold,
                fontSize: 12)),
          ]),
        ),

        const SizedBox(height: 6),
        // User ID display
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(children: [
            const Icon(Icons.badge_rounded, color: Colors.blue, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your User ID',
                    style: TextStyle(fontSize: 11, color: Colors.blue)),
                SelectableText(user.id,
                    style: const TextStyle(fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ],
            )),
          ]),
        ),
        const SizedBox(height: 24),

        // Profile card
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _form,
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                  const Text('Profile Details',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  TextButton.icon(
                    icon: Icon(_editing ? Icons.close : Icons.edit_rounded,
                        size: 16),
                    label: Text(_editing ? 'Cancel' : 'Edit'),
                    onPressed: () => setState(() {
                      _editing = !_editing;
                      if (!_editing) {
                        _nameCtrl.text  = user.name;
                        _phoneCtrl.text = user.phone;
                        _passCtrl.clear();
                      }
                    }),
                  ),
                ]),
                const Divider(),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameCtrl,
                  enabled: _editing,
                  decoration: inputDeco('Full Name', Icons.person_outline),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  initialValue: user.email,
                  enabled: false,
                  decoration: inputDeco('Email', Icons.email_outlined),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneCtrl,
                  enabled: _editing,
                  keyboardType: TextInputType.phone,
                  decoration: inputDeco('Phone Number', Icons.phone_outlined),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                if (_editing) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: inputDeco(
                      'New Password (optional)',
                      Icons.lock_outline,
                      suffix: IconButton(
                        icon: Icon(_obscure
                            ? Icons.visibility_off : Icons.visibility),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) =>
                        v!.isNotEmpty && v.length < 6
                            ? 'Min 6 characters' : null,
                  ),
                  const SizedBox(height: 24),
                  buildElevatedBtn('Save Changes',
                      _saving ? null : _save,
                      loading: _saving),
                ],
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
