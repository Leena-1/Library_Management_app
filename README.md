# 📚 Library Management System

A full-stack Library Management System built with **Flutter** (frontend) and **Node.js + Express + MongoDB** (backend).  
Supports two roles — **Admin** and **User** — with a complete book issue and return-request workflow.

---

## 🗂 Project Structure

```
LibraryMS/
├── backend/          # Node.js + Express REST API
│   ├── config/
│   │   └── db.js                  # MongoDB connection
│   ├── controllers/
│   │   ├── authController.js      # Register / Login
│   │   ├── bookController.js      # Book CRUD
│   │   ├── issueController.js     # Issue / Return-request / Accept-return
│   │   └── userController.js      # User profile, admin user list
│   ├── middleware/
│   │   └── authMiddleware.js      # JWT protect + adminOnly guards
│   ├── models/
│   │   ├── userModel.js           # User schema (name, email, phone, role)
│   │   ├── bookModel.js           # Book schema
│   │   └── issueModel.js          # Issue schema (issued → return_requested → returned)
│   ├── routes/
│   │   ├── authRoutes.js
│   │   ├── bookRoutes.js
│   │   ├── issueRoutes.js
│   │   └── userRoutes.js
│   ├── utils/
│   │   └── generateToken.js       # JWT token generator
│   ├── seedAdmin.js               # One-time script to create head admin
│   ├── server.js
│   ├── package.json
│   └── .env
│
└── frontend/         # Flutter app
    └── lib/
        ├── main.dart
        ├── models/
        │   ├── user_model.dart
        │   ├── book_model.dart
        │   └── issue_model.dart
        ├── providers/
        │   ├── auth_provider.dart
        │   └── book_provider.dart
        ├── services/
        │   ├── api_service.dart
        │   ├── auth_service.dart
        │   ├── book_service.dart
        │   ├── issue_service.dart
        │   └── user_service.dart
        ├── screens/
        │   ├── auth/
        │   │   ├── role_select_screen.dart   # Choose User or Admin
        │   │   └── login_screen.dart         # Login (+ Register for users)
        │   ├── user/
        │   │   ├── user_shell.dart           # Bottom nav shell
        │   │   ├── user_books_screen.dart    # Browse & issue books
        │   │   ├── user_issues_screen.dart   # My issued books + request return
        │   │   └── user_profile_screen.dart  # View & edit profile
        │   └── admin/
        │       ├── admin_shell.dart          # Bottom nav shell
        │       ├── admin_books_screen.dart   # Book CRUD
        │       ├── admin_users_screen.dart   # User list + activity + accept return
        │       └── admin_subadmin_screen.dart# Create sub-admin accounts
        └── widgets/
            └── app_colors.dart              # Shared colours, input decorations
```

---

## ✨ Features

### 👤 User
| Feature | Description |
|---|---|
| Register / Login | Create account with name, email, phone, password |
| Browse Books | View all books with title, author, category, availability |
| Issue Book | One-tap issue with Issue ID shown in a dialog |
| My Issues | View currently issued, pending, and returned books |
| Request Return | Send a return request — admin must approve it |
| Profile | View and edit name, phone, password |

### 🔑 Admin
| Feature | Description |
|---|---|
| Login only | No self-registration; head admin seeded, sub-admins created by admin |
| Book Management | Add, edit, delete books |
| User List | Table of all users with ID, name, phone |
| User Activity | Per-user history showing issued, pending-return, and returned books with date/time |
| Accept Return | Approve a user's return request — increments book availability |
| Add Sub-Admin | Create additional admin accounts with custom credentials |

---

## 🔄 Return Workflow

```
User issues a book
       ↓
  status: "issued"
       ↓
User taps "Request Return"
       ↓
  status: "return_requested"
  (book copy NOT credited yet)
       ↓
Admin sees request in User Activity (highlighted in orange)
Admin physically verifies the book
Admin taps "Accept Return"
       ↓
  status: "returned"
  returnDate = now
  book.availableCopies += 1
```

---

## 🚀 Getting Started

### Prerequisites
- [Node.js](https://nodejs.org/) v18+
- [MongoDB](https://www.mongodb.com/) running locally or Atlas URI
- [Flutter](https://flutter.dev/) SDK 3.x
- Android Emulator or physical device

---

### Backend Setup

```bash
cd backend
npm install
```

**Configure `.env`:**
```env
PORT=5000
MONGO_URI=mongodb://127.0.0.1:27017/libraryDB
JWT_SECRET=librarysecret123
```

**Seed the default head admin (run once):**
```bash
npm run seed
```
This creates:
| Field    | Value             |
|----------|-------------------|
| Name     | Admin             |
| Email    | admin@gmail.com   |
| Password | admin123          |
| Role     | admin             |

**Start the server:**
```bash
npm run dev       # development (nodemon)
npm start         # production
```

Server runs at `http://localhost:5000`

---

### Frontend Setup

```bash
cd frontend
flutter pub get
```

**Set your backend URL** in `lib/services/api_service.dart`:
```dart
// Android Emulator
static const String baseUrl = "http://10.0.2.2:5000/api";

// Physical Android device (use your machine's local IP)
static const String baseUrl = "http://192.168.x.x:5000/api";

// iOS Simulator
static const String baseUrl = "http://127.0.0.1:5000/api";
```

**Run the app:**
```bash
flutter run
```

---

## 🔌 API Endpoints

### Auth
| Method | Endpoint | Access | Description |
|---|---|---|---|
| POST | `/api/auth/register` | Public | Register user or admin |
| POST | `/api/auth/login` | Public | Login (validates role) |

### Books
| Method | Endpoint | Access | Description |
|---|---|---|---|
| GET | `/api/books` | Authenticated | Get all books |
| POST | `/api/books` | Admin | Add a book |
| PUT | `/api/books/:id` | Admin | Update a book |
| DELETE | `/api/books/:id` | Admin | Delete a book |

### Issues
| Method | Endpoint | Access | Description |
|---|---|---|---|
| POST | `/api/issues` | User | Issue a book |
| PUT | `/api/issues/request-return` | User | Send return request |
| PUT | `/api/issues/accept-return` | Admin | Accept return, credit book |
| GET | `/api/issues/my` | User | Own issue history |
| GET | `/api/issues/all` | Admin | All issues |
| GET | `/api/issues/user/:userId` | Admin | One user's issue history |

### Users
| Method | Endpoint | Access | Description |
|---|---|---|---|
| GET | `/api/users/profile` | Authenticated | Own profile |
| PUT | `/api/users/profile` | Authenticated | Update own profile |
| GET | `/api/users` | Admin | All users (role=user) |
| GET | `/api/users/:id` | Admin | One user |

---

## 🗄️ Database Schemas

### User
```js
{ name, email, phone, password (hashed), role: "user"|"admin", createdAt, updatedAt }
```

### Book
```js
{ title, author, category, totalCopies, availableCopies, createdAt, updatedAt }
```

### Issue
```js
{
  userId    → ref User,
  bookId    → ref Book,
  issueDate,
  returnDate,
  status: "issued" | "return_requested" | "returned"
}
```

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| Mobile Frontend | Flutter 3 + Dart |
| State Management | Provider |
| HTTP Client | `http` package |
| Local Storage | `shared_preferences` |
| Backend | Node.js + Express.js |
| Database | MongoDB + Mongoose |
| Authentication | JWT (jsonwebtoken) |
| Password Hashing | bcryptjs |

---

## 📱 Screenshots

| Role Select | User — Books | User — My Issues | Admin — Users | Admin — Accept Return |
|---|---|---|---|---|
| Choose User / Admin | Browse & issue books | View issued + pending | User list with activity | Return request with Accept button |

---

## 📝 Notes

- The `.env` file is included for local development convenience. Add `.env` to `.gitignore` before pushing to a public repo.
- JWT tokens expire in **30 days**.
- Sub-admins created via the Admin panel have identical privileges to the head admin.
- Book availability is only restored **after** admin accepts the return — not when the user requests it.

---

## 📄 License

MIT License — free to use and modify.
