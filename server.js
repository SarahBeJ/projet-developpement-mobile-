import express from 'express';
import cors from 'cors';
import mongoose from 'mongoose';
import dotenv from 'dotenv';

// Charger les variables d'environnement
dotenv.config();

// Import des routes
import authRouter from './routes/auth.js';
import mealsRouter from './routes/meals.js';
import exercisesRouter from './routes/exercises.js';

const app = express();

/* =======================
   Middlewares globaux
======================= */
app.use(cors());              // Autoriser Flutter (web/mobile)
app.use(express.json());      // Parser le JSON

/* =======================
   Routes API
======================= */
app.use('/api/auth', authRouter);          // login / register / profile
app.use('/api/meals', mealsRouter);        // CRUD meals
app.use('/api/exercises', exercisesRouter); // CRUD exercises

/* =======================
   Variables & Connexion DB
======================= */
const PORT = process.env.PORT || 4000;
const MONGO_URI =
  process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/sport_nutrition_project';

mongoose
  .connect(MONGO_URI)
  .then(() => {
    console.log('✅ MongoDB connected');
    app.listen(PORT, () =>
      console.log(`🚀 Server running on http://localhost:${PORT}`)
    );
  })
  .catch((err) => {
    console.error('❌ MongoDB connection error:', err.message);
  });
