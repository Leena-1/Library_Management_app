const express = require("express");
const router  = express.Router();
const {
  issueBook,
  requestReturn,
  acceptReturn,
  getMyIssues,
  getUserIssues,
  getAllIssues,
} = require("../controllers/issueController");
const { protect, adminOnly } = require("../middleware/authMiddleware");

router.post("/",                protect,            issueBook);
router.put("/request-return",   protect,            requestReturn);   // user
router.put("/accept-return",    protect, adminOnly, acceptReturn);    // admin
router.get("/my",               protect,            getMyIssues);
router.get("/all",              protect, adminOnly, getAllIssues);
router.get("/user/:userId",     protect, adminOnly, getUserIssues);

module.exports = router;
