import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_colors.dart';
import '../admin/admin_shell.dart';
import '../user/user_shell.dart';

class LoginScreen extends StatefulWidget {
  final String role; // 'user' or 'admin'
  const LoginScreen({super.key, required this.role});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  // Admin uses only login tab; user gets both login + register
  late TabController _tabs;

  // Login fields
  final _lEmail   = TextEditingController();
  final _lPass    = TextEditingController();
  final _lForm    = GlobalKey<FormState>();
  bool  _lObscure = true;

  // Register fields (user only)
  final _rName    = TextEditingController();
  final _rEmail   = TextEditingController();
  final _rPhone   = TextEditingController();
  final _rPass    = TextEditingController();
  final _rForm    = GlobalKey<FormState>();
  bool  _rObscure = true;

  bool get _isAdmin => widget.role == 'admin';
  Color get _color  => _isAdmin ? AppColors.adminColor : AppColors.userColor;

  @override
  void initState() {
    super.initState();
    // Admin: 1 tab (Login only). User: 2 tabs (Login + Register)
    _tabs = TabController(length: _isAdmin ? 1 : 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _lEmail.dispose(); _lPass.dispose();
    _rName.dispose();  _rEmail.dispose();
    _rPhone.dispose(); _rPass.dispose();
    super.dispose();
  }

  void _navigate() {
    final dest = _isAdmin
        ? const AdminShell()
        : const UserShell();
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => dest), (_) => false);
  }

  void _login() async {
    if (!_lForm.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final ok = await auth.login(
        _lEmail.text.trim(), _lPass.text, widget.role);
    if (!mounted) return;
    if (ok) {
      _navigate();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.error ?? 'Login failed'),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _register() async {
    if (!_rForm.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final ok = await auth.register(
      _rName.text.trim(), _rEmail.text.trim(),
      _rPhone.text.trim(), _rPass.text, widget.role,
    );
    if (!mounted) return;
    if (ok) {
      _navigate();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.error ?? 'Registration failed'),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: _color,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isAdmin ? 'Admin Portal' : 'User Portal',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          child: Column(children: [
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Icon(
                _isAdmin
                    ? Icons.admin_panel_settings_rounded
                    : Icons.person_rounded,
                size: 40, color: _color,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _isAdmin ? 'Admin Login' : 'User Portal',
              style: const TextStyle(color: Colors.white,
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            if (_isAdmin) const SizedBox(height: 4),
            if (_isAdmin)
              const Text(
                'Default: admin@gmail.com / admin123',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
          ]),
        ),

        // White card body
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF0F2F8),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(children: [
              // Tab bar  ─ admin sees only "Login", user sees "Login | Register"
              if (!_isAdmin) ...[
                const SizedBox(height: 8),
                Container(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    controller: _tabs,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: _color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.grey,
                    labelStyle:
                        const TextStyle(fontWeight: FontWeight.bold),
                    tabs: const [
                      Tab(text: 'Login'),
                      Tab(text: 'Register'),
                    ],
                  ),
                ),
              ],

              Expanded(
                child: _isAdmin
                    // Admin: only login form (no TabBarView)
                    ? _buildLoginForm(auth)
                    // User: TabBarView with login + register
                    : TabBarView(
                        controller: _tabs,
                        children: [
                          _buildLoginForm(auth),
                          _buildRegisterForm(auth),
                        ],
                      ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildLoginForm(AuthProvider auth) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Form(
      key: _lForm,
      child: Column(children: [
        const SizedBox(height: 8),
        TextFormField(
          controller: _lEmail,
          keyboardType: TextInputType.emailAddress,
          decoration: inputDeco('Email', Icons.email_outlined, color: _color),
          validator: (v) => v!.isEmpty ? 'Enter email' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _lPass,
          obscureText: _lObscure,
          decoration: inputDeco(
            'Password', Icons.lock_outlined, color: _color,
            suffix: IconButton(
              icon: Icon(_lObscure
                  ? Icons.visibility_off : Icons.visibility),
              onPressed: () =>
                  setState(() => _lObscure = !_lObscure),
            ),
          ),
          validator: (v) => v!.isEmpty ? 'Enter password' : null,
        ),
        const SizedBox(height: 28),
        buildElevatedBtn(
          'Login',
          auth.isLoading ? null : _login,
          loading: auth.isLoading,
          color: _color,
        ),
      ]),
    ),
  );

  Widget _buildRegisterForm(AuthProvider auth) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Form(
      key: _rForm,
      child: Column(children: [
        const SizedBox(height: 8),
        TextFormField(
          controller: _rName,
          decoration: inputDeco('Full Name', Icons.person_outline,
              color: _color),
          validator: (v) => v!.isEmpty ? 'Enter name' : null,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _rEmail,
          keyboardType: TextInputType.emailAddress,
          decoration:
              inputDeco('Email', Icons.email_outlined, color: _color),
          validator: (v) => v!.isEmpty ? 'Enter email' : null,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _rPhone,
          keyboardType: TextInputType.phone,
          decoration: inputDeco('Phone Number', Icons.phone_outlined,
              color: _color),
          validator: (v) => v!.isEmpty ? 'Enter phone number' : null,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _rPass,
          obscureText: _rObscure,
          decoration: inputDeco(
            'Password', Icons.lock_outlined, color: _color,
            suffix: IconButton(
              icon: Icon(_rObscure
                  ? Icons.visibility_off : Icons.visibility),
              onPressed: () =>
                  setState(() => _rObscure = !_rObscure),
            ),
          ),
          validator: (v) =>
              v!.length < 6 ? 'Min 6 characters' : null,
        ),
        const SizedBox(height: 28),
        buildElevatedBtn(
          'Create Account',
          auth.isLoading ? null : _register,
          loading: auth.isLoading,
          color: _color,
        ),
      ]),
    ),
  );
}
