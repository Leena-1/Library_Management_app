import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../models/issue_model.dart';
import '../../services/issue_service.dart';
import '../../widgets/app_colors.dart';

class UserIssuesScreen extends StatefulWidget {
  const UserIssuesScreen({super.key});
  @override
  UserIssuesScreenState createState() => UserIssuesScreenState();
}

class UserIssuesScreenState extends State<UserIssuesScreen> {
  List<IssueRecord> _issues = [];
  bool _loading = false;
  String? _error;
  bool _initialised = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_initialised) reload();
    });
  }

  Future<void> reload() async {
    _initialised = true;
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final result = await IssueService().getMyIssues(token);
      if (mounted) setState(() { _issues = result; _loading = false; });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load issued books';
          _loading = false;
        });
      }
    }
  }

  // ── User can only REQUEST a return — admin decides when to approve ──────────
  Future<void> _requestReturn(IssueRecord issue) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.send_rounded, color: AppColors.userColor),
          SizedBox(width: 8),
          Text('Request Return'),
        ]),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black87, fontSize: 14),
            children: [
              const TextSpan(text: 'Send a return request for '),
              TextSpan(
                text: '"${issue.bookTitle}"',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(
                text:
                    '?\n\nThe librarian will verify and approve your return.',
              ),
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
              backgroundColor: AppColors.userColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final token = Provider.of<AuthProvider>(context, listen: false).token;
    try {
      final res = await IssueService().requestReturn(token, issue.id);
      if (!mounted) return;
      final msg = (res['message'] ?? '') as String;
      final ok  = !msg.toLowerCase().contains('already') &&
                  !msg.toLowerCase().contains('error') &&
                  !msg.isEmpty;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg.isNotEmpty ? msg : 'Request sent'),
        backgroundColor: ok ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
      if (ok) reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Error sending request'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Three buckets
    final active    = _issues.where((i) => i.isIssued).toList();
    final pending   = _issues.where((i) => i.isReturnRequested).toList();
    final returned  = _issues.where((i) => i.isReturned).toList();

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.error_outline, size: 48, color: Colors.red),
        const SizedBox(height: 8),
        Text(_error!, style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
          onPressed: reload,
        ),
      ]));
    }
    if (_issues.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.bookmark_border_rounded,
            size: 72, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        const Text('No issued books yet',
            style: TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 6),
        const Text('Go to Books tab and issue a book',
            style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          icon: const Icon(Icons.refresh),
          label: const Text('Reload'),
          onPressed: reload,
        ),
      ]));
    }

    return RefreshIndicator(
      onRefresh: reload,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // ── Currently Issued ────────────────────────────────────────
          if (active.isNotEmpty) ...[
            _sectionHeader(
                'Currently Issued  (${active.length})', Colors.blue),
            ...active.map((i) => _IssueCard(
                issue: i, onRequestReturn: () => _requestReturn(i))),
            const SizedBox(height: 12),
          ],

          // ── Pending Admin Approval ───────────────────────────────────
          if (pending.isNotEmpty) ...[
            _sectionHeader(
                'Return Pending Approval  (${pending.length})',
                Colors.orange),
            ...pending.map((i) => _IssueCard(issue: i)),
            const SizedBox(height: 12),
          ],

          // ── Returned ────────────────────────────────────────────────
          if (returned.isNotEmpty) ...[
            _sectionHeader(
                'Returned  (${returned.length})', Colors.green),
            ...returned.map((i) => _IssueCard(issue: i)),
          ],
        ],
      ),
    );
  }

  Widget _sectionHeader(String text, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Container(
        width: 4, height: 18,
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(2)),
      ),
      const SizedBox(width: 8),
      Text(text,
          style: TextStyle(
              fontWeight: FontWeight.bold, color: color, fontSize: 13)),
    ]),
  );
}

// ─── Issue Card ──────────────────────────────────────────────────────────────
class _IssueCard extends StatelessWidget {
  final IssueRecord issue;
  final VoidCallback? onRequestReturn;
  const _IssueCard({required this.issue, this.onRequestReturn});

  // Status-based colours / labels / icons
  Color  get _statusColor {
    if (issue.isIssued)          return Colors.blue;
    if (issue.isReturnRequested) return Colors.orange;
    return Colors.green;
  }
  String get _statusLabel {
    if (issue.isIssued)          return 'Issued';
    if (issue.isReturnRequested) return 'Return Pending';
    return 'Returned';
  }
  IconData get _statusIcon {
    if (issue.isIssued)          return Icons.menu_book_rounded;
    if (issue.isReturnRequested) return Icons.hourglass_top_rounded;
    return Icons.check_circle_rounded;
  }

  String _day(DateTime dt)  => DateFormat('EEEE').format(dt.toLocal());
  String _date(DateTime dt) => DateFormat('dd MMM yyyy').format(dt.toLocal());
  String _time(DateTime dt) => DateFormat('hh:mm a').format(dt.toLocal());

  @override
  Widget build(BuildContext context) {
    final c = _statusColor;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.withOpacity(0.35), width: 1.5),
      ),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Book info + status badge ──────────────────────────────────
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 46, height: 52,
              decoration: BoxDecoration(
                color: c.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_statusIcon, color: c, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(issue.bookTitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('by ${issue.bookAuthor}',
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 12)),
                if (issue.bookCategory.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.userColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(issue.bookCategory,
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.userColor)),
                  ),
                ],
              ],
            )),
            const SizedBox(width: 8),
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: c.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.withOpacity(0.4)),
              ),
              child: Text(_statusLabel,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: c)),
            ),
          ]),

          const Divider(height: 20),

          // ── Issue date/time/day ───────────────────────────────────────
          _timeRow(
            icon: Icons.arrow_circle_up_rounded,
            color: Colors.blue,
            label: 'Issued',
            value:
                '${_day(issue.issueDate)}, ${_date(issue.issueDate)}  ·  ${_time(issue.issueDate)}',
          ),
          if (issue.isReturnRequested) ...[
            const SizedBox(height: 6),
            _timeRow(
              icon: Icons.hourglass_top_rounded,
              color: Colors.orange,
              label: 'Return Requested',
              value: 'Awaiting admin approval',
            ),
          ],
          if (issue.returnDate != null) ...[
            const SizedBox(height: 6),
            _timeRow(
              icon: Icons.arrow_circle_down_rounded,
              color: Colors.green,
              label: 'Returned',
              value:
                  '${_day(issue.returnDate!)}, ${_date(issue.returnDate!)}  ·  ${_time(issue.returnDate!)}',
            ),
          ],

          const SizedBox(height: 12),

          // ── Issue ID ──────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(children: [
              const Icon(Icons.fingerprint_rounded,
                  size: 18, color: AppColors.userColor),
              const SizedBox(width: 8),
              const Text('Issue ID:',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Expanded(
                child: SelectableText(issue.id,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userColor,
                        fontFamily: 'monospace')),
              ),
            ]),
          ),

          // ── "Request Return" button — only when status is "issued" ────
          if (issue.isIssued && onRequestReturn != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.send_rounded, size: 16),
                label: const Text('Request Return',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: onRequestReturn,
              ),
            ),
          ],

          // ── Pending notice — when return already requested ─────────
          if (issue.isReturnRequested) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(children: [
                const Icon(Icons.hourglass_top_rounded,
                    color: Colors.orange, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Return request sent.\nWaiting for admin approval.',
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _timeRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 15),
        const SizedBox(width: 6),
        Text('$label:  ',
            style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(value,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w500)),
        ),
      ]);
}
