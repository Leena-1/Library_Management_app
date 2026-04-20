class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final int totalCopies;
  final int availableCopies;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.totalCopies,
    required this.availableCopies,
  });

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    id:              (json['_id']             ?? '') as String,
    title:           (json['title']           ?? '') as String,
    author:          (json['author']          ?? '') as String,
    category:        (json['category']        ?? '') as String,
    totalCopies:     (json['totalCopies']     ?? 0)  as int,
    availableCopies: (json['availableCopies'] ?? 0)  as int,
  );

  Map<String, dynamic> toJson() => {
    'title': title, 'author': author, 'category': category,
    'totalCopies': totalCopies, 'availableCopies': availableCopies,
  };
}
