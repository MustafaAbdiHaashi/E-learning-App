# E-Learning Platform

A full-stack e-learning application built with Flutter for the frontend and Node.js/Express for the backend.

## Features

- 🎓 **Course Management**: Browse, enroll, and manage courses
- 👥 **User Roles**: Support for students, teachers, and admins
- 🔐 **Authentication**: Secure login and signup with JWT
- 💬 **Messaging**: In-app messaging system
- 💳 **Payments**: Course enrollment with payment tracking
- 📊 **Dashboard**: Role-based dashboards for different user types
- 📱 **Responsive Design**: Beautiful UI built with Flutter

## Tech Stack

### Frontend
- **Flutter** - Cross-platform mobile framework
- **Dart** - Programming language
- **Provider** - State management
- **Go Router** - Navigation

### Backend
- **Node.js** - Runtime environment
- **Express.js** - Web framework
- **MongoDB** - Database
- **Mongoose** - ODM
- **JWT** - Authentication
- **Bcrypt** - Password hashing

## Project Structure

```
flutter/
├── backend/          # Node.js backend
│   ├── controllers/  # Request handlers
│   ├── models/       # Database models
│   ├── routes/       # API routes
│   └── server.js     # Entry point
└── flutter/          # Flutter frontend
    ├── lib/
    │   ├── models/   # Data models
    │   ├── screens/  # UI screens
    │   ├── services/ # API services
    │   └── main.dart # Entry point
    └── pubspec.yaml
```

## Getting Started

### Prerequisites
- Node.js (v14 or higher)
- Flutter SDK (v3.0 or higher)
- MongoDB (local or Atlas)

### Backend Setup

1. Navigate to the backend directory:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

3. Create a `.env` file:
```env
PORT=5000
MONGODB_URI=your_mongodb_connection_string
JWT_SECRET=your_jwt_secret
```

4. Start the server:
```bash
npm start
```

The backend will run on `http://localhost:5000`

### Frontend Setup

1. Navigate to the flutter directory:
```bash
cd flutter
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## API Endpoints

### Authentication
- `POST /api/auth/signup` - Register new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/me` - Get current user

### Courses
- `GET /api/courses` - Get all courses
- `GET /api/courses/:id` - Get course by ID
- `POST /api/courses` - Create course (teacher/admin)
- `PUT /api/courses/:id` - Update course (teacher/admin)
- `DELETE /api/courses/:id` - Delete course (teacher/admin)

### Enrollments
- `POST /api/enrollments` - Enroll in course
- `GET /api/enrollments/user/:userId` - Get user enrollments

### Messages
- `GET /api/messages` - Get user messages
- `POST /api/messages` - Send message

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License.

## Contact

For any questions or support, please contact the development team.
