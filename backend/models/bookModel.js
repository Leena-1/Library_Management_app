const mongoose = require("mongoose");

const bookSchema = mongoose.Schema({
  title:           { type: String, required: true },
  author:          { type: String, required: true },
  category:        { type: String, required: true },
  totalCopies:     { type: Number, required: true, default: 1 },
  availableCopies: { type: Number, required: true, default: 1 },
}, { timestamps: true });

module.exports = mongoose.model("Book", bookSchema);
