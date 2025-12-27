const multer = require('multer');
const path = require('path');
const { v4: uuidv4 } = require('uuid');
// Circular dependency workaround or shared store needed for production, 
// using simple require for now assuming singleton behavior in Node cache for simplified example
// Ideally use a separate 'store.js' file.
// Let's create a simple in-memory store in a separate file next step to share state.
// For now, let's keep it simple and maybe merge stores later or just export.

const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'uploads/')
    },
    filename: function (req, file, cb) {
        cb(null, Date.now() + path.extname(file.originalname))
    }
});

exports.upload = multer({ storage: storage });

const store = require('../store');

// No local transactions array, using store.transactions

exports.submitTrade = (req, res) => {
    const { userId, cardType, amount, cardCode } = req.body;
    const file = req.file;

    if (!file) {
        return res.status(400).json({ error: 'Image is required' });
    }

    // Simulate Rate Calculation
    const rate = 0.75; // Mock rate
    const payoutAmount = parseFloat(amount) * rate;

    const transaction = {
        id: uuidv4(),
        userId,
        cardType,
        amount: parseFloat(amount),
        rate,
        payoutAmount,
        cardCode, // In prod, hash this!
        imageUrl: `http://10.0.2.2:3000/uploads/${file.filename}`,
        status: 'pending',
        timestamp: new Date()
    };

    store.transactions.push(transaction);

    // Verify/Deduct/Add balance logic would go here if this was an immediate sale
    // For 'Trade', it usually stays pending until admin approves.

    res.status(201).json({ transaction });
};

exports.getTransactions = (req, res) => {
    const { userId } = req.params;
    const userTx = store.transactions.filter(t => t.userId === userId);
    res.json(userTx);
};
