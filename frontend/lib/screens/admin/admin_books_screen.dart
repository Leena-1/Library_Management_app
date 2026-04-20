import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../models/book_model.dart';
import '../../widgets/app_colors.dart';

// ─── Book Form Dialog (shared by AdminShell FAB and edit button) ─────────────
void showBookFormDialog(BuildContext context, {Book? book}) {
  final isEdit      = book != null;
  final titleCtrl   = TextEditingController(text: book?.title   ?? '');
  final authorCtrl  = TextEditingController(text: book?.author  ?? '');
  final catCtrl     = TextEditingController(text: book?.category ?? '');
  final totalCtrl   = TextEditingController(
      text: book != null ? '${book.totalCopies}' : '1');
  final availCtrl   = TextEditingController(
      text: book != null ? '${book.availableCopies}' : '1');
  final formKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    builder: (dCtx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                const Icon(Icons.menu_book, color: AppColors.adminColor),
                const SizedBox(width: 8),
                Text(isEdit ? 'Edit Book' : 'Add New Book',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 20),
              _dField(titleCtrl,  'Title',    Icons.title,
                  validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              _dField(authorCtrl, 'Author',   Icons.person,
                  validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              _dField(catCtrl,    'Category', Icons.category,
                  validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _dField(totalCtrl, 'Total', Icons.copy,
                    type: TextInputType.number,
                    validator: (v) =>
                        int.tryParse(v ?? '') == null ? 'Invalid' : null)),
                const SizedBox(width: 12),
                Expanded(child: _dField(availCtrl, 'Available',
                    Icons.check_circle_outline,
                    type: TextInputType.number,
                    validator: (v) =>
                        int.tryParse(v ?? '') == null ? 'Invalid' : null)),
              ]),
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                TextButton(
                    onPressed: () => Navigator.pop(dCtx),
                    child: const Text('Cancel')),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final token = Provider.of<AuthProvider>(context,
                        listen: false).token;
                    final data = {
                      'title':           titleCtrl.text.trim(),
                      'author':          authorCtrl.text.trim(),
                      'category':        catCtrl.text.trim(),
                      'totalCopies':     int.parse(totalCtrl.text),
                      'availableCopies': int.parse(availCtrl.text),
                    };
                    final bp =
                        Provider.of<BookProvider>(context, listen: false);
                    final bool ok;
                    if (isEdit) {
                      ok = await bp.updateBook(token, book!.id, data);
                    } else {
                      ok = await bp.addBook(token, data);
                    }
                    if (dCtx.mounted) Navigator.pop(dCtx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(ok
                            ? (isEdit ? 'Book updated!' : 'Book added!')
                            : 'Operation failed'),
                        backgroundColor: ok ? Colors.green : Colors.red,
                      ));
                    }
                  },
                  child: Text(isEdit ? 'Update' : 'Add Book'),
                ),
              ]),
            ]),
          ),
        ),
      ),
    ),
  );
}

Widget _dField(TextEditingController ctrl, String label, IconData icon,
    {String? Function(String?)? validator,
    TextInputType type = TextInputType.text}) {
  return TextFormField(
    controller: ctrl,
    keyboardType: type,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
  );
}

// ─── Books Screen ────────────────────────────────────────────────────────────
class AdminBooksScreen extends StatelessWidget {
  const AdminBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<BookProvider, AuthProvider>(
      builder: (context, bp, auth, _) {
        final books = bp.books;
        return Column(children: [
          // Stats bar
          Container(
            color: AppColors.adminColor.withOpacity(0.06),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              _chip('${books.length}', 'Total', Colors.indigo),
              const SizedBox(width: 8),
              _chip(
                  '${books.where((b) => b.availableCopies > 0).length}',
                  'Available',
                  Colors.green),
              const SizedBox(width: 8),
              _chip(
                  '${books.where((b) => b.availableCopies == 0).length}',
                  'Unavailable',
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
                        child: Text('No books',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: books.length,
                        itemBuilder: (_, i) =>
                            _AdminBookCard(book: books[i]),
                      ),
          ),
        ]);
      },
    );
  }

  Widget _chip(String val, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(val,
          style: TextStyle(
              fontWeight: FontWeight.bold, color: color, fontSize: 14)),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(color: color, fontSize: 11)),
    ]),
  );
}

class _AdminBookCard extends StatelessWidget {
  final Book book;
  const _AdminBookCard({required this.book});

  Color get _avColor {
    if (book.availableCopies == 0) return Colors.red;
    if (book.availableCopies <= 2) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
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
              color: AppColors.adminColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.menu_book_rounded,
                color: AppColors.adminColor, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(book.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('by ${book.author}',
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Row(children: [
                _pill(book.category, Colors.indigo),
                const SizedBox(width: 6),
                _pill(
                    '${book.availableCopies}/${book.totalCopies} avail.',
                    _avColor),
              ]),
            ]),
          ),
          Column(children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined,
                  color: Colors.blue, size: 20),
              tooltip: 'Edit',
              onPressed: () =>
                  showBookFormDialog(context, book: book),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.red, size: 20),
              tooltip: 'Delete',
              onPressed: () => _confirmDelete(context),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _pill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(text, style: TextStyle(fontSize: 10, color: color)),
  );

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text('Delete "${book.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              final token = Provider.of<AuthProvider>(context,
                      listen: false)
                  .token;
              final ok = await Provider.of<BookProvider>(context,
                      listen: false)
                  .deleteBook(token, book.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(
                      ok ? 'Book deleted' : 'Delete failed'),
                  backgroundColor:
                      ok ? Colors.green : Colors.red,
                ));
              }
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
