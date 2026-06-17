const express = require('express');
const cookieParser = require('cookie-parser');
const path = require('path');
require('dotenv').config();

const { authenticateUser } = require('./routes/middleware');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(cookieParser());
app.use(express.static(path.join(__dirname, 'public')));

// Attach User Info to all Requests
app.use(authenticateUser);

// API Routes
app.use('/api/auth', require('./routes/auth'));
app.use('/api/rooms', require('./routes/rooms'));
app.use('/api/bookings', require('./routes/bookings'));
app.use('/api/payments', require('./routes/payments'));
app.use('/api/staff', require('./routes/staff'));
app.use('/api/ai', require('./routes/ai'));

// HTML Page Endpoints (Route Views)
app.get('/', (req, res) => {
  if (req.user) {
    return res.redirect('/dashboard');
  }
  res.sendFile(path.join(__dirname, 'views', 'login.html'));
});

app.get('/login', (req, res) => {
  if (req.user) {
    return res.redirect('/dashboard');
  }
  res.sendFile(path.join(__dirname, 'views', 'login.html'));
});

app.get('/register', (req, res) => {
  if (req.user) {
    return res.redirect('/dashboard');
  }
  res.sendFile(path.join(__dirname, 'views', 'register.html'));
});

app.get('/dashboard', (req, res) => {
  if (!req.user) {
    return res.redirect('/login');
  }
  res.sendFile(path.join(__dirname, 'views', 'dashboard.html'));
});

app.get('/rooms', (req, res) => {
  if (!req.user) {
    return res.redirect('/login');
  }
  res.sendFile(path.join(__dirname, 'views', 'rooms.html'));
});

app.get('/booking', (req, res) => {
  if (!req.user) {
    return res.redirect('/login');
  }
  res.sendFile(path.join(__dirname, 'views', 'booking.html'));
});

app.get('/staff', (req, res) => {
  if (!req.user) {
    return res.redirect('/login');
  }
  if (req.user.role !== 'admin') {
    return res.status(403).send('Access Denied: Only Admins can view Staff Operations.');
  }
  res.sendFile(path.join(__dirname, 'views', 'staff.html'));
});

// 404 Route Fallback
app.use((req, res) => {
  res.status(404).sendFile(path.join(__dirname, 'views', 'login.html'));
});

// Start the Server
app.listen(PORT, () => {
  console.log(`=========================================`);
  console.log(` SmartStay Server Running on port ${PORT} `);
  console.log(` Local URL: http://localhost:${PORT}      `);
  console.log(`=========================================`);
});
