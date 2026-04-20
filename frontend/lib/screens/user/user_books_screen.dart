import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../models/book_model.dart';
import '../../services/issue_service.dart';
import '../../widgets/app_colors.dart';

class UserBooksScreen extends StatelessWidget {
  const UserBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<BookProvider, AuthProvider>(
      builder: (context, bp, auth, _) {
        final books = bp.books;
        return Column(children: [
          // Stats
          Container(
            color: AppColors.userColor.withOpacity(0.06),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            child: Row(children: [
              _Chip('${books.length}', 'Total', Colors.indigo),
              const SizedBox(width: 8),
              _Chip(
                  '${books.where((b) => b.availableCopies > 0).length}',
                  'Available',
                  Colors.green),
              const SizedBox(width: 8),
              _Chip(
                  '${books.where((b) => b.availableCopies == 0).length}',
                  'Out',
                  Colors.red),
            ]),
          ),
          // Search
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) =>
                  Provider.of<BookProvider>(context, listen: false)
                      .setSearch(v),
              decoration: InputDecoration(
                hintText: 'Search title, author, category...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          // List
          Expanded(
            child: bp.isLoading
                ? const Center(child: CircularProgressIndicator())
                : books.isEmpty
                    ? const Center(
                        child: Text('No books found',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12),
                        itemCount: books.length,
                        itemBuilder: (_, i) =>
                            _BookTile(book: books[i], token: auth.token),
                      ),
          ),
        ]);
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String value, label;
  final Color color;
  const _Chip(this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(value, style: TextStyle(
          fontWeight: FontWeight.bold, color: color, fontSize: 15)),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(color: color, fontSize: 11)),
    ]),
  );
}

class _BookTile extends StatefulWidget {
  final Book book;
  final String token;
  const _BookTile({required this.book, required this.token});
  @override
  State<_BookTile> createState() => _BookTileState();
}

class _BookTileState extends State<_BookTile> {
  bool _issuing = false;

  Color get _avColor {
    if (widget.book.availableCopies == 0) return Colors.red;
    if (widget.book.availableCopies <= 2) return Colors.orange;
    return Colors.green;
  }

  void _issue() async {
    setState(() => _issuing = true);
    try {
      final res = await IssueService().issueBook(
          widget.token, widget.book.id);
      if (!mounted) return;

      if (res['_id'] != null) {
        // Refresh book list to update availability
        Provider.of<BookProvider>(context, listen: false)
            .fetchBooks(widget.token);

        final issueId = res['_id'] as String;
        final now = DateTime.now();
        final dayName  = DateFormat('EEEE').format(now);
        final dateStr  = DateFormat('dd MMM yyyy').format(now);
        final timeStr  = DateFormat('hh:mm a').format(now);

        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            contentPadding: const EdgeInsets.all(0),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              // Green header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: const Column(children: [
                  Icon(Icons.check_circle_rounded,
                      color: Colors.white, size: 48),
                  SizedBox(height: 8),
                  Text('Book Issued Successfully!',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  // Book name
                  Row(children: [
                    const Icon(Icons.menu_book_rounded,
                        size: 18, color: AppColors.userColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(widget.book.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 26),
                    child: Text('by ${widget.book.author}',
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 12)),
                  ),
                  const Divider(height: 20),

                  // Date/time
                  _dRow(Icons.calendar_today_rounded, Colors.blue,
                      'Issued:', '$dayName, $dateStr  ·  $timeStr'),
                  const SizedBox(height: 12),

                  // Issue ID
                  const Text('Issue ID (copy to return later):',
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(
                          ClipboardData(text: issueId));
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(
                        content: Text('Issue ID copied!'),
                        duration: Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                      ));
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.userColor.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color:
                                AppColors.userColor.withOpacity(0.3)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.fingerprint_rounded,
                            size: 18,
                            color: AppColors.userColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SelectableText(issueId,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.userColor,
                                  fontFamily: 'monospace')),
                        ),
                        const Icon(Icons.copy_rounded,
                            size: 16, color: Colors.grey),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('Tap ID to copy  ·  Also visible in My Issues',
                      style: TextStyle(
                          fontSize: 10, color: Colors.grey)),
                ]),
              ),
            ]),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.userColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Got it!'),
                ),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              (res['message'] ?? 'Failed to issue book') as String),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Error issuing book'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
    if (mounted) setState(() => _issuing = false);
  }

  Widget _dRow(IconData icon, Color color, String label, String value) =>
      Row(children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Text('$label ',
            style: TextStyle(
                color: color, fontSize: 12,
                fontWeight: FontWeight.bold)),
        Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 12))),
      ]);

  @override
  Widget build(BuildContext context) {
    final avail = widget.book.availableCopies > 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 48, height: 56,
            decoration: BoxDecoration(
              color: AppColors.userColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.menu_book_rounded,
                color: AppColors.userColor, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(widget.book.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('by ${widget.book.author}',
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Row(children: [
                _tag(widget.book.category, Colors.indigo),
                const SizedBox(width: 6),
                _tag(
                    '${widget.book.availableCopies}/${widget.book.totalCopies} avail.',
                    _avColor),
              ]),
            ]),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 72,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: avail
                    ? Colors.green
                    : Colors.grey.shade300,
                foregroundColor:
                    avail ? Colors.white : Colors.grey,
                padding:
                    const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: avail && !_issuing ? _issue : null,
              child: _issuing
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white))
                  : Text(avail ? 'Issue' : 'N/A',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _tag(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(text,
        style: TextStyle(fontSize: 10, color: color)),
  );
}
