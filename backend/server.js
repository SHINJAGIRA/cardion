const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Ensure uploads directory exists
const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(uploadsDir);
}

// Basic Route
app.get('/', (req, res) => {
    res.json({ message: 'Cardion Backend is running!' });
});

// Import Controllers
const authController = require('./controllers/authController');
const tradeController = require('./controllers/tradeController');
const walletController = require('./controllers/walletController');

// Routes
app.post('/auth/login', authController.login);
app.post('/auth/register', authController.register);

app.post('/trade', tradeController.upload.single('image'), tradeController.submitTrade);
// Note: tradeController doesn't have getTransactions exposed in this demo yet? 
// Wait, I added it in previous step.

app.get('/wallet/:userId', walletController.getBalance);
app.get('/wallet/:userId/transactions', tradeController.getTransactions);
// Re-using tradeController for transaction history as per previous file content

app.listen(PORT, () => {
    console.log(`Server is running on http://localhost:${PORT}`);
    console.log(`For Android Emulator, use http://10.0.2.2:${PORT}`);
});
