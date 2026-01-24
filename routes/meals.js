import express from 'express';
import Meal from '../models/Meal.js';
import auth from '../middleware/auth.js';

const router = express.Router();

// Create meal
router.post('/', auth, async (req, res) => {
  try {
    const data = { ...req.body, userId: req.userId };
    const meal = new Meal(data);
    await meal.save();
    res.json(meal);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

/// Get ALL meals for everyone
router.get('/', auth, async (req, res) => {
  try {
    // On retire le filtre userId pour récupérer TOUS les repas de la collection
    const meals = await Meal.find({}).sort({ date: -1 });
    res.json(meals);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Delete meal
router.delete('/:id', auth, async (req, res) => {
  try {
    const m = await Meal.findOneAndDelete({ _id: req.params.id, userId: req.userId });
    if (!m) return res.status(404).json({ error: 'Not found' });
    res.json({ message: 'Deleted' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

export default router;