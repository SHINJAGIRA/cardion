// Need access to the users array from authController.
// This highlights the need for a shared store.
// I will create a shared 'store.js' and update controllers to use it.

const store = require('../store');
// Assuming I will create store.js that exports { users: [], transactions: [] }

exports.getBalance = (req, res) => {
    const { userId } = req.params;
    const user = store.users.find(u => u.id === userId);

    if (!user) {
        return res.status(404).json({ error: 'User not found' });
    }

    res.json({ balance: user.balance });
};
