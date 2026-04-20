const Book = require("../models/bookModel");

// GET /api/books  — any authenticated user
exports.getBooks = async (req, res) => {
  try {
    const books = await Book.find().sort({ createdAt: -1 });
    res.json(books);
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};

// POST /api/books  — admin only
exports.addBook = async (req, res) => {
  try {
    const { title, author, category, totalCopies, availableCopies } = req.body;
    if (!title || !author || !category) {
      return res.status(400).json({ message: "Title, author and category are required" });
    }
    const book = await Book.create({
      title, author, category,
      totalCopies:     totalCopies     || 1,
      availableCopies: availableCopies || 1,
    });
    res.status(201).json(book);
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};

// PUT /api/books/:id  — admin only
exports.updateBook = async (req, res) => {
  try {
    const book = await Book.findByIdAndUpdate(req.params.id, req.body, { new: true });
    if (!book) return res.status(404).json({ message: "Book not found" });
    res.json(book);
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};

// DELETE /api/books/:id  — admin only
exports.deleteBook = async (req, res) => {
  try {
    const book = await Book.findByIdAndDelete(req.params.id);
    if (!book) return res.status(404).json({ message: "Book not found" });
    res.json({ message: "Book deleted" });
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};
