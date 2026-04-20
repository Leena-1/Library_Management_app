const mongoose = require("mongoose");

const issueSchema = mongoose.Schema({
  userId:     { type: mongoose.Schema.Types.ObjectId, ref: "User",  required: true },
  bookId:     { type: mongoose.Schema.Types.ObjectId, ref: "Book",  required: true },
  issueDate:  { type: Date, default: Date.now },
  returnDate: { type: Date, default: null },
  // Status flow:  issued → return_requested → returned
  status: {
    type: String,
    enum: ["issued", "return_requested", "returned"],
    default: "issued",
  },
}, { timestamps: true });

module.exports = mongoose.model("Issue", issueSchema);
