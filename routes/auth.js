import express from 'express';
import User from '../models/User.js';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import authMiddleware from '../middleware/auth.js'; // <-- ajoute ceci

const router = express.Router();

// ---------------------------------
// SIGNUP
// ---------------------------------
router.post('/signup', async (req, res) => {
  try {
    const { name, email, password, height, weight, age, sex } = req.body;
    if (!email || !password) return res.status(400).json({ error: 'Email and password required' });

    const exists = await User.findOne({ email });
    if (exists) return res.status(400).json({ error: 'User already exists' });

    const salt = await bcrypt.genSalt(10);
    const hash = await bcrypt.hash(password, salt);

    const user = new User({ name, email, passwordHash: hash, height, weight, age, sex });
    await user.save();
    res.json({ message: 'User created', user: { id: user._id, email: user.email, name: user.name } });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------------------------------
// LOGIN
// ---------------------------------
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    // Vérifier si l'utilisateur existe
    const user = await User.findOne({ email });
    if (!user) return res.status(400).json({ error: 'User not found' });

    // Vérifier le mot de passe
    const valid = await bcrypt.compare(password, user.passwordHash);
    if (!valid) return res.status(400).json({ error: 'Invalid credentials' });

    // Générer le token en incluant le rôle
    const token = jwt.sign(
      { id: user._id, role: user.role },
      process.env.JWT_SECRET || 'secret',
      { expiresIn: '7d' }
    );

    // Retourner le token et les infos de l'utilisateur, y compris le rôle
    res.json({
      token,
      user: {
        id: user._id,
        email: user.email,
        name: user.name,
        role: user.role
      }
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});


// ---------------------------------
// GET USER PROFILE
// ---------------------------------
router.get('/profile', authMiddleware, async (req, res) => {
  try {
    // On utilise req.userId car c'est ce que ton middleware définit
    const user = await User.findById(req.userId).select('-passwordHash');
    
    if (!user) return res.status(404).json({ error: 'User not found' });
    res.json(user);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});
// ---------------------------------
// UPDATE USER PROFILE
// ---------------------------------
router.put('/profile', authMiddleware, async (req, res) => {
  try {
    const { name, email, height, weight, age, sex, password } = req.body;

    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ error: 'User not found' });

    if (name) user.name = name;
    if (email) user.email = email;
    if (height) user.height = height;
    if (weight) user.weight = weight;
    if (age) user.age = age;
    if (sex) user.sex = sex;

    if (password) {
      const salt = await bcrypt.genSalt(10);
      user.passwordHash = await bcrypt.hash(password, salt);
    }

    await user.save();
    res.json({ message: 'Profile updated', user: { id: user._id, email: user.email, name: user.name } });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

export default router;
