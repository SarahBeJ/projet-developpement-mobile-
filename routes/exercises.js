import express from 'express';
import Exercise from '../models/Exercise.js';
import auth from '../middleware/auth.js';

const router = express.Router();

// Create exercise
router.post('/', auth, async (req, res) => {
  try {
    const data = { ...req.body, userId: req.userId };
    const ex = new Exercise(data);
    await ex.save();
    res.json(ex);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Get exercises for user
router.get('/', auth, async (req, res) => {
  try {
    const list = await Exercise.find({ userId: req.userId }).sort({ date: -1 });
    res.json(list);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

export default router;
