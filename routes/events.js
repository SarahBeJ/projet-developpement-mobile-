import express from 'express';
import Event from '../models/Event.js';
import auth from '../middleware/auth.js';

const router = express.Router();

// Récupérer tous les événements (pour tout le monde)
router.get('/', auth, async (req, res) => {
  try {
    const events = await Event.find().sort({ createdAt: -1 });
    res.json(events);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Ajouter un événement (Seulement le Coach)
router.post('/', auth, async (req, res) => {
  try {
    // Optionnel: vérifier si req.role === 'coach' si tu as implémenté le rôle dans le token
    const newEvent = new Event({ description: req.body.description });
    await newEvent.save();
    res.status(201).json(newEvent);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

export default router;