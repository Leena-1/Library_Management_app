class IssueRecord {
  final String id;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final String bookCategory;
  final String userId;
  final String userName;
  final String userEmail;
  final String userPhone;
  final DateTime issueDate;
  final DateTime? returnDate;
  // Status flow:  "issued" → "return_requested" → "returned"
  final String status;

  IssueRecord({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    required this.bookCategory,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.issueDate,
    this.returnDate,
    required this.status,
  });

  bool get isIssued          => status == 'issued';
  bool get isReturnRequested => status == 'return_requested';
  bool get isReturned        => status == 'returned';
  bool get isActive          => status == 'issued' || status == 'return_requested';

  factory IssueRecord.fromJson(Map<String, dynamic> json) {
    final book = json['bookId'];
    final String bookId, bookTitle, bookAuthor, bookCategory;
    if (book is Map) {
      bookId       = (book['_id']      ?? '') as String;
      bookTitle    = (book['title']    ?? '') as String;
      bookAuthor   = (book['author']   ?? '') as String;
      bookCategory = (book['category'] ?? '') as String;
    } else {
      bookId = (book ?? '') as String;
      bookTitle = bookAuthor = bookCategory = '';
    }

    final user = json['userId'];
    final String userId, userName, userEmail, userPhone;
    if (user is Map) {
      userId    = (user['_id']   ?? '') as String;
      userName  = (user['name']  ?? '') as String;
      userEmail = (user['email'] ?? '') as String;
      userPhone = (user['phone'] ?? '') as String;
    } else {
      userId = (user ?? '') as String;
      userName = userEmail = userPhone = '';
    }

    return IssueRecord(
      id:           (json['_id']    ?? '') as String,
      bookId:       bookId,
      bookTitle:    bookTitle,
      bookAuthor:   bookAuthor,
      bookCategory: bookCategory,
      userId:       userId,
      userName:     userName,
      userEmail:    userEmail,
      userPhone:    userPhone,
      issueDate:  DateTime.tryParse(json['issueDate'] ?? '') ?? DateTime.now(),
      returnDate: json['returnDate'] != null
          ? DateTime.tryParse(json['returnDate'] as String)
          : null,
      status: (json['status'] ?? 'issued') as String,
    );
  }
}
