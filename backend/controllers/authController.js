const { v4: uuidv4 } = require('uuid');
const store = require('../store');

exports.register = (req, res) => {
    const { email, password, name } = req.body;

    if (store.users.find(u => u.email === email)) {
        return res.status(400).json({ error: 'User already exists' });
    }

    const user = {
        id: uuidv4(),
        email,
        password, // In prod, hash this!
        name,
        balance: 0.0,
        createdAt: new Date()
    };

    store.users.push(user);
    res.status(201).json({ user });
};

exports.login = (req, res) => {
    const { email, password } = req.body;
    const user = store.users.find(u => u.email === email && u.password === password);

    if (!user) {
        return res.status(401).json({ error: 'Invalid credentials' });
    }

    res.json({ user });
};

// Internal helper to get user by ID (for other controllers)
exports.getUserById = (id) => store.users.find(u => u.id === id);
exports.updateBalance = (id, amount) => {
    const user = store.users.find(u => u.id === id);
    if (user) user.balance += amount;
};
