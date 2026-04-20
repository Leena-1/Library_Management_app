const Issue    = require("../models/issueModel");
const Book     = require("../models/bookModel");
const mongoose = require("mongoose");

// ─── Helper: populate an issue fully ────────────────────────────────────────
const populateIssue = (query) =>
  query
    .populate("bookId", "title author category")
    .populate("userId", "name email phone");

// POST /api/issues  — user issues a book
exports.issueBook = async (req, res) => {
  try {
    const userId = req.user._id;
    const { bookId } = req.body;

    if (!mongoose.Types.ObjectId.isValid(bookId))
      return res.status(400).json({ message: "Invalid book ID" });

    const book = await Book.findById(bookId);
    if (!book)
      return res.status(404).json({ message: "Book not found" });
    if (book.availableCopies <= 0)
      return res.status(400).json({ message: "No copies available" });

    // Prevent duplicate active issue for same book by same user
    const already = await Issue.findOne({
      userId, bookId,
      status: { $in: ["issued", "return_requested"] },
    });
    if (already)
      return res.status(400).json({ message: "You already have this book issued" });

    const issue = await Issue.create({ userId, bookId });
    book.availableCopies -= 1;
    await book.save();

    const populated = await populateIssue(Issue.findById(issue._id));
    res.status(201).json(populated);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Server error" });
  }
};

// PUT /api/issues/request-return  — user sends return REQUEST (no book credit yet)
exports.requestReturn = async (req, res) => {
  try {
    const { issueId } = req.body;
    if (!mongoose.Types.ObjectId.isValid(issueId))
      return res.status(400).json({ message: "Invalid issue ID" });

    const issue = await Issue.findById(issueId);
    if (!issue)
      return res.status(404).json({ message: "Issue record not found" });
    if (issue.status === "return_requested")
      return res.status(400).json({ message: "Return already requested" });
    if (issue.status === "returned")
      return res.status(400).json({ message: "Book already returned" });

    // Only the owner can request return
    if (issue.userId.toString() !== req.user._id.toString())
      return res.status(403).json({ message: "Not authorized" });

    issue.status = "return_requested";
    await issue.save();

    res.json({ message: "Return request sent. Awaiting admin approval." });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Server error" });
  }
};

// PUT /api/issues/accept-return  — admin accepts the return, credits the book
exports.acceptReturn = async (req, res) => {
  try {
    const { issueId } = req.body;
    if (!mongoose.Types.ObjectId.isValid(issueId))
      return res.status(400).json({ message: "Invalid issue ID" });

    const issue = await Issue.findById(issueId);
    if (!issue)
      return res.status(404).json({ message: "Issue record not found" });
    if (issue.status !== "return_requested")
      return res.status(400).json({
        message: "No pending return request for this issue",
      });

    issue.status     = "returned";
    issue.returnDate = new Date();
    await issue.save();

    // Now credit the book copy back
    const book = await Book.findById(issue.bookId);
    if (book) {
      book.availableCopies += 1;
      await book.save();
    }

    res.json({ message: "Return accepted. Book marked as returned." });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Server error" });
  }
};

// GET /api/issues/my  — logged-in user sees only their own issues
exports.getMyIssues = async (req, res) => {
  try {
    const issues = await Issue.find({ userId: req.user._id })
      .populate("bookId", "title author category")
      .sort({ issueDate: -1 });
    res.json(issues);
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};

// GET /api/issues/user/:userId  — admin sees any user's history
exports.getUserIssues = async (req, res) => {
  try {
    const issues = await populateIssue(
      Issue.find({ userId: req.params.userId }).sort({ issueDate: -1 })
    );
    res.json(issues);
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};

// GET /api/issues/all  — admin sees all issues
exports.getAllIssues = async (req, res) => {
  try {
    const issues = await populateIssue(
      Issue.find().sort({ issueDate: -1 })
    );
    res.json(issues);
  } catch (err) {
    res.status(500).json({ message: "Server error" });
  }
};
