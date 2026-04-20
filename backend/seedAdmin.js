/**
 * Run once to create the default head admin:
 *   node seedAdmin.js
 *
 * Credentials:
 *   name:     Admin
 *   email:    admin@gmail.com
 *   password: admin123
 *   role:     admin
 */
const mongoose = require("mongoose");
const bcrypt   = require("bcryptjs");
const dotenv   = require("dotenv");
const User     = require("./models/userModel");

dotenv.config();

(async () => {
  await mongoose.connect(process.env.MONGO_URI);
  console.log("Connected to MongoDB");

  const existing = await User.findOne({ email: "admin@gmail.com" });
  if (existing) {
    console.log("Head admin already exists. Skipping.");
    await mongoose.disconnect();
    return;
  }

  const hashed = await bcrypt.hash("admin123", 10);
  await User.create({
    name:     "Admin",
    email:    "admin@gmail.com",
    phone:    "",
    password: hashed,
    role:     "admin",
  });

  console.log("✅ Head admin created:");
  console.log("   Email:    admin@gmail.com");
  console.log("   Password: admin123");
  await mongoose.disconnect();
})();
