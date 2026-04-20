import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../services/issue_service.dart';
import '../../models/user_model.dart';
import '../../models/issue_model.dart';
import '../../widgets/app_colors.dart';

// ─── Users List ──────────────────────────────────────────────────────────────
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<UserModel> _users = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      _users = await UserService().getAllUsers(token);
    } catch (_) {
      _error = 'Failed to load users';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: Colors.red),
                  const SizedBox(height: 8),
                  Text(_error!),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _load, child: const Text('Retry')),
                ]))
              : _users.isEmpty
                  ? const Center(
                      child: Text('No users registered',
                          style: TextStyle(color: Colors.grey)))
                  : Column(children: [
                      // Header row
                      Container(
                        color: AppColors.adminColor.withOpacity(0.08),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(children: [
                          const Icon(Icons.people_rounded,
                              color: AppColors.adminColor, size: 18),
                          const SizedBox(width: 8),
                          Text('${_users.length} registered users',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.adminColor)),
                        ]),
                      ),
                      // Table header
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        color: Colors.grey.shade100,
                        child: const Row(children: [
                          Expanded(
                              flex: 3,
                              child: Text('Name',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey))),
                          Expanded(
                              flex: 2,
                              child: Text('Phone',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey))),
                          SizedBox(
                              width: 80,
                              child: Text('Activity',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.grey))),
                        ]),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView.separated(
                          itemCount: _users.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (_, i) =>
                              _UserRow(user: _users[i]),
                        ),
                      ),
                    ]),
    );
  }
}

class _UserRow extends StatelessWidget {
  final UserModel user;
  const _UserRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(
              builder: (_) => UserDetailScreen(user: user))),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 12),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: AppColors.adminColor.withOpacity(0.15),
            radius: 20,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              style: const TextStyle(
                  color: AppColors.adminColor,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
              flex: 3,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(user.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(user.id,
                    style: const TextStyle(
                        fontSize: 10, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ])),
          Expanded(
              flex: 2,
              child: Text(
                user.phone.isNotEmpty ? user.phone : '—',
                style: const TextStyle(fontSize: 12),
              )),
          SizedBox(
            width: 80,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    AppColors.adminColor.withOpacity(0.1),
                foregroundColor: AppColors.adminColor,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          UserActivityScreen(user: user))),
              child: const Text('Activity',
                  style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── User Detail Screen ──────────────────────────────────────────────────────
class UserDetailScreen extends StatelessWidget {
  final UserModel user;
  const UserDetailScreen({super.key, required this.user});

  Widget _row(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Icon(icon, size: 20, color: AppColors.adminColor),
      const SizedBox(width: 12),
      Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(value,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w500)),
      ])),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adminColor,
        foregroundColor: Colors.white,
        title: Text(user.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.adminColor,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Text(user.name,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                _row(Icons.badge_rounded, 'User ID', user.id),
                const Divider(),
                _row(Icons.email_outlined, 'Email', user.email),
                const Divider(),
                _row(Icons.phone_outlined, 'Phone',
                    user.phone.isNotEmpty ? user.phone : 'N/A'),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.adminColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.history_rounded),
              label: const Text('View Activity',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          UserActivityScreen(user: user))),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── User Activity Screen ────────────────────────────────────────────────────
class UserActivityScreen extends StatefulWidget {
  final UserModel user;
  const UserActivityScreen({super.key, required this.user});
  @override
  State<UserActivityScreen> createState() => _UserActivityScreenState();
}

class _UserActivityScreenState extends State<UserActivityScreen> {
  List<IssueRecord> _issues = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final token =
          Provider.of<AuthProvider>(context, listen: false).token;
      _issues =
          await IssueService().getUserIssues(token, widget.user.id);
    } catch (_) {
      _error = 'Failed to load activity';
    }
    if (mounted) setState(() => _loading = false);
  }

  // Admin approves the return request
  Future<void> _acceptReturn(IssueRecord issue) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.check_circle_rounded, color: Colors.green),
          SizedBox(width: 8),
          Text('Accept Return'),
        ]),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black87, fontSize: 14),
            children: [
              const TextSpan(text: 'Confirm that '),
              TextSpan(
                text: widget.user.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ' has physically returned '),
              TextSpan(
                text: '"${issue.bookTitle}"',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                  text:
                      '?\n\nThis will mark the book as returned and add one copy back to availability.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Accept Return'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final token =
        Provider.of<AuthProvider>(context, listen: false).token;
    try {
      final res = await IssueService().acceptReturn(token, issue.id);
      if (!mounted) return;
      final msg = (res['message'] ?? 'Done') as String;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ));
      _load(); // Refresh this list
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Error accepting return'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final issued   = _issues.where((i) => i.isIssued).toList();
    final pending  = _issues.where((i) => i.isReturnRequested).toList();
    final returned = _issues.where((i) => i.isReturned).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adminColor,
        foregroundColor: Colors.white,
        title: Text('${widget.user.name} — Activity'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : _issues.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.history_rounded,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('No activity for this user',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ))
                    : ListView(
                        padding: const EdgeInsets.all(14),
                        children: [
                          // Summary chips
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            _sumChip('Total',
                                '${_issues.length}', Colors.indigo),
                            _sumChip('Issued',
                                '${issued.length}', Colors.blue),
                            _sumChip('Pending Return',
                                '${pending.length}', Colors.orange),
                            _sumChip('Returned',
                                '${returned.length}', Colors.green),
                          ]),
                          const SizedBox(height: 16),

                          // ── Pending return requests FIRST (most urgent) ──
                          if (pending.isNotEmpty) ...[
                            _sectionLabel(
                                '⚠ Return Requests  (${pending.length})',
                                Colors.orange),
                            ...pending.map((i) => _ActivityCard(
                                  issue: i,
                                  onAcceptReturn: () => _acceptReturn(i),
                                )),
                            const SizedBox(height: 12),
                          ],

                          // ── Currently Issued ────────────────────────────
                          if (issued.isNotEmpty) ...[
                            _sectionLabel(
                                'Currently Issued  (${issued.length})',
                                Colors.blue),
                            ...issued.map((i) => _ActivityCard(issue: i)),
                            const SizedBox(height: 12),
                          ],

                          // ── Returned ────────────────────────────────────
                          if (returned.isNotEmpty) ...[
                            _sectionLabel(
                                'Returned  (${returned.length})',
                                Colors.green),
                            ...returned
                                .map((i) => _ActivityCard(issue: i)),
                          ],
                        ],
                      ),
      ),
    );
  }

  Widget _sumChip(String label, String val, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Text('$label: $val',
        style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 12)),
  );

  Widget _sectionLabel(String text, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Container(
        width: 4, height: 18,
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(2)),
      ),
      const SizedBox(width: 8),
      Text(text,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 13)),
    ]),
  );
}

// ─── Activity Card ───────────────────────────────────────────────────────────
class _ActivityCard extends StatelessWidget {
  final IssueRecord issue;
  final VoidCallback? onAcceptReturn;
  const _ActivityCard({required this.issue, this.onAcceptReturn});

  Color get _color {
    if (issue.isIssued)          return Colors.blue;
    if (issue.isReturnRequested) return Colors.orange;
    return Colors.green;
  }

  String get _label {
    if (issue.isIssued)          return 'Issued';
    if (issue.isReturnRequested) return 'Return Pending';
    return 'Returned';
  }

  IconData get _icon {
    if (issue.isIssued)          return Icons.menu_book_rounded;
    if (issue.isReturnRequested) return Icons.hourglass_top_rounded;
    return Icons.check_circle_rounded;
  }

  String _fmtDate(DateTime dt) =>
      DateFormat('EEE, dd MMM yyyy').format(dt.toLocal());
  String _fmtTime(DateTime dt) =>
      DateFormat('hh:mm a').format(dt.toLocal());

  @override
  Widget build(BuildContext context) {
    final c = _color;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.withOpacity(0.35), width: 1.2),
      ),
      // Highlight pending cards
      color: issue.isReturnRequested
          ? Colors.orange.shade50
          : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Book info + status
          Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: c.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_icon, color: c, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              Text(issue.bookTitle,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text('${issue.bookAuthor}  ·  ${issue.bookCategory}',
                  style: const TextStyle(
                      fontSize: 11, color: Colors.grey)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: c.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.withOpacity(0.4)),
              ),
              child: Text(_label,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: c)),
            ),
          ]),

          const Divider(height: 16),

          // Issued date
          _timeRow(Icons.arrow_circle_up_rounded, Colors.blue,
              'Issued',
              _fmtDate(issue.issueDate),
              _fmtTime(issue.issueDate)),

          // Return date (if returned)
          if (issue.returnDate != null) ...[
            const SizedBox(height: 6),
            _timeRow(Icons.arrow_circle_down_rounded, Colors.green,
                'Returned',
                _fmtDate(issue.returnDate!),
                _fmtTime(issue.returnDate!)),
          ],

          // ── Accept Return button — only for pending requests ─────────
          if (issue.isReturnRequested && onAcceptReturn != null) ...[
            const SizedBox(height: 12),
            // Prominent banner
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded,
                    color: Colors.orange, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'User has requested to return this book.\n'
                    'Please verify physically before accepting.',
                    style: TextStyle(fontSize: 11, color: Colors.orange),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.check_circle_rounded, size: 18),
                label: const Text('Accept Return',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: onAcceptReturn,
              ),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _timeRow(IconData icon, Color color, String action,
      String date, String time) {
    return Row(children: [
      Icon(icon, color: color, size: 15),
      const SizedBox(width: 6),
      Text('$action:  ',
          style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12)),
      Expanded(
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
          Text(date, style: const TextStyle(fontSize: 12)),
          Text(time,
              style: const TextStyle(
                  fontSize: 12, color: Colors.grey)),
        ]),
      ),
    ]);
  }
}
