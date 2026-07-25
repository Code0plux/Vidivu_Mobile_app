# Backend Integration Guide - Vidivu App

## 🏗️ Backend Architecture Overview

### Tech Stack
- **Backend**: Node.js + Express.js
- **Database**: MongoDB (with Mongoose ODM)
- **Authentication**: JWT (JSON Web Tokens)
- **Storage**: AWS S3 (for file uploads)
- **Frontend**: Flutter (Dart)

---

## 📂 Backend Structure

```
backend/
├── models/          # MongoDB schemas (Company, User, Student, etc.)
├── controllers/     # Business logic (authController, companyController, etc.)
├── routes/          # API endpoints (auth.js, companyRoutes.js, etc.)
├── middleware/      # Auth, validation, file upload handlers
├── config/          # AWS S3 and other configurations
├── utils/           # JWT utilities, S3 helpers
└── server.js        # Main entry point
```

---

## 🔄 How Backend Works

### 1. **Server Entry Point** (`server.js`)

The server runs on **port 5002** (or from environment variable) and:
- Connects to MongoDB database
- Sets up CORS for cross-origin requests
- Registers all API routes
- Handles errors globally

**Key Routes:**
```javascript
/api/auth          → Authentication (login, register)
/api/companies     → Company CRUD operations
/api/students      → Student management
/api/projects      → Project guidance
/api/problems      → Problem solving
/api/roadmaps      → Senior roadmaps
/api/attendance    → Attendance tracking
/api/semesters     → Semester data
/api/upload        → File uploads to S3
```

### 2. **MVC Pattern Flow**

```
Request → Route → Middleware → Controller → Model → Database
                                    ↓
Response ← ← ← ← ← ← ← ← ← ← ← ← ← ←
```

**Example: Company API**

1. **Model** (`models/Company.js`):
```javascript
const CompanySchema = new mongoose.Schema({
  name: { type: String, required: true, unique: true },
  createdAt: { type: Date, default: Date.now }
});
```

2. **Controller** (`controllers/companyController.js`):
```javascript
export const getAllCompanies = async (req, res) => {
  const companies = await Company.find({}).sort({ name: 1 });
  res.status(200).json({ success: true, data: companies });
};
```

3. **Route** (`routes/companyRoutes.js`):
```javascript
router.get('/', getAllCompanies);      // GET /api/companies
router.post('/', addCompany);          // POST /api/companies
```

---

## 🔐 Authentication Flow

### Backend (JWT-based)

1. **Registration** (`POST /api/auth/register`):
   - User sends: email, password, firstName, lastName, role
   - Backend creates user in MongoDB
   - Returns JWT token + user data

2. **Login** (`POST /api/auth/login`):
   - User sends: email, password
   - Backend validates credentials
   - Returns JWT token + user data

3. **Protected Routes**:
   - Middleware checks JWT token in Authorization header
   - Extracts user info from token
   - Allows/denies access

### Flutter Integration

**File**: `lib/auth/data/auth_service.dart`

```dart
// Login Example
Future<User?> loginUser(String email, String password) async {
  final url = Uri.parse('${ApiUrl.baseUrl}/api/auth/login');
  
  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email, 'password': password}),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    await TokenService.saveToken(data['token']);  // Save JWT
    return User.fromJson(data['user']);
  }
}
```

---

## 🌐 Flutter ↔ Backend Communication

### 1. **API Base URL Configuration**

**File**: `lib/constant/api_url.dart`
```dart
class ApiUrl {
  static const String baseUrl = 'https://api.vidivu.tech';
  // For local testing: 'http://192.168.137.1:5002'
}
```

### 2. **HTTP Requests in Flutter**

Flutter uses the `http` package to make REST API calls:

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

// GET Request
final response = await http.get(
  Uri.parse('${ApiUrl.baseUrl}/api/companies'),
  headers: {'Authorization': 'Bearer $token'},
);

// POST Request
final response = await http.post(
  Uri.parse('${ApiUrl.baseUrl}/api/companies'),
  headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  },
  body: jsonEncode({'name': 'Google'}),
);

// Parse Response
if (response.statusCode == 200) {
  final data = jsonDecode(response.body);
  // Use data
}
```

### 3. **Token Management**

**File**: `lib/auth/data/token_service.dart`

- Stores JWT token in `SharedPreferences` (local storage)
- Retrieves token for authenticated requests
- Clears token on logout

```dart
// Save token
await TokenService.saveToken(token);

// Get token for API calls
final token = await TokenService.getToken();

// Use in headers
headers: {'Authorization': 'Bearer $token'}
```

---

## 📊 Complete Request-Response Flow

### Example: Fetching Companies

**1. Flutter Side** (Frontend):
```dart
// Service call
final response = await http.get(
  Uri.parse('https://api.vidivu.tech/api/companies'),
  headers: {'Authorization': 'Bearer eyJhbGc...'},
);

final companies = jsonDecode(response.body)['data'];
```

**2. Backend Side**:
```
Request arrives at: GET /api/companies
         ↓
Route: companyRoutes.js → getAllCompanies()
         ↓
Controller: companyController.js
         ↓
Model: Company.find({}) → MongoDB query
         ↓
Response: { success: true, data: [...] }
```

**3. Flutter receives JSON**:
```json
{
  "success": true,
  "data": [
    { "_id": "123", "name": "Google", "createdAt": "2024-01-01" },
    { "_id": "456", "name": "Amazon", "createdAt": "2024-01-02" }
  ]
}
```

---

## 🔑 Key Integration Points

### 1. **Models & Data Classes**

**Backend Model** (MongoDB Schema):
```javascript
// models/Company.js
const CompanySchema = new mongoose.Schema({
  name: String,
  createdAt: Date
});
```

**Flutter Model** (Dart Class):
```dart
// domain/company_model.dart
class Company {
  final String id;
  final String name;
  final DateTime createdAt;

  Company.fromJson(Map<String, dynamic> json)
    : id = json['_id'],
      name = json['name'],
      createdAt = DateTime.parse(json['createdAt']);
}
```

### 2. **Error Handling**

**Backend**:
```javascript
res.status(500).json({
  success: false,
  message: 'Failed to fetch companies',
  error: error.message
});
```

**Flutter**:
```dart
try {
  final response = await http.get(url);
  if (response.statusCode == 200) {
    // Success
  } else {
    throw Exception('Failed: ${response.body}');
  }
} catch (e) {
  print('Error: $e');
}
```

---

## 🛠️ Common API Patterns

### 1. **GET - Fetch Data**
```dart
// Flutter
final response = await http.get(Uri.parse('$baseUrl/api/students'));
```
```javascript
// Backend
router.get('/', async (req, res) => {
  const students = await Student.find({});
  res.json({ data: students });
});
```

### 2. **POST - Create Data**
```dart
// Flutter
await http.post(
  Uri.parse('$baseUrl/api/companies'),
  body: jsonEncode({'name': 'Microsoft'}),
);
```
```javascript
// Backend
router.post('/', async (req, res) => {
  const company = new Company(req.body);
  await company.save();
  res.status(201).json({ data: company });
});
```

### 3. **PUT - Update Data**
```dart
// Flutter
await http.put(
  Uri.parse('$baseUrl/api/students/$id'),
  body: jsonEncode({'name': 'Updated Name'}),
);
```

### 4. **DELETE - Remove Data**
```dart
// Flutter
await http.delete(Uri.parse('$baseUrl/api/companies/$id'));
```

---

## 🔒 Authentication in Requests

### Protected API Calls

**Flutter**:
```dart
final token = await TokenService.getToken();

final response = await http.get(
  Uri.parse('$baseUrl/api/students'),
  headers: {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  },
);
```

**Backend Middleware** (`middleware/auth.js`):
```javascript
export const authenticate = async (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ message: 'Unauthorized' });
  
  const decoded = jwt.verify(token, process.env.JWT_SECRET);
  req.user = await User.findById(decoded.userId);
  next();
};
```

---

## 📤 File Upload Flow (AWS S3)

**Flutter** → **Backend** → **AWS S3**

1. Flutter picks file
2. Sends to `/api/upload` endpoint
3. Backend uploads to S3 using AWS SDK
4. Returns S3 URL to Flutter
5. Flutter stores URL in database

---

## 🚀 Quick Start Guide

### Running Backend Locally

1. Navigate to backend folder:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

3. Create `.env` file:
```
PORT=5002
MONGODB_URI=mongodb://localhost:27017/vidivu
JWT_SECRET=your_secret_key
AWS_ACCESS_KEY_ID=your_key
AWS_SECRET_ACCESS_KEY=your_secret
```

4. Start server:
```bash
npm start
```

### Testing with Flutter

1. Update `api_url.dart`:
```dart
static const String baseUrl = 'http://YOUR_LOCAL_IP:5002';
```

2. Run Flutter app:
```bash
flutter run
```

---

## 📝 Summary

**Backend**: Node.js REST API with MongoDB
**Flutter**: HTTP client making REST calls
**Communication**: JSON over HTTP/HTTPS
**Auth**: JWT tokens in Authorization headers
**Pattern**: Request → Route → Controller → Model → Database → Response

The integration is straightforward REST API communication where Flutter acts as the HTTP client and the Node.js backend serves as the API server.
