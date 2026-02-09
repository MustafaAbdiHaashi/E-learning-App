# E-Learning App Backend

A complete backend for the E-Learning application using Node.js, Express, and MongoDB.

## Features
- User Authentication (Register/Login) with JWT
- Role-based Access Control (Student, Teacher, Admin)
- Course Management (CRUD operations)
- Secure Password Hashing with BcryptJS
- Error Handling Middleware
- Environment Variable Configuration

## Setup

1. **Install Dependencies**
   ```bash
   npm install
   ```

2. **Configure Environment Variables**
   Create a `.env` file in the root directory and add the following:
   ```env
   PORT=5000
   MONGODB_URI=mongodb://localhost:27017/elearning_app
   JWT_SECRET=your_super_secret_jwt_key
   NODE_ENV=development
   ```

3. **Run the Server**
   ```bash
   # Development mode
   npm run dev

   # Production mode
   npm start
   ```

## Routes

### Auth
- `POST /api/auth/register` - Register a new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/profile` - Get user profile (Protected)

### Courses
- `GET /api/courses` - Get all courses
- `GET /api/courses/:id` - Get course by ID
- `POST /api/courses` - Create a course (Teacher/Admin only)
- `PUT /api/courses/:id` - Update a course (Owner/Admin only)
- `DELETE /api/courses/:id` - Delete a course (Owner/Admin only)
