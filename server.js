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
import chatRouter from './routes/chat.js';
import eventsRouter from './routes/events.js';

import { Server } from "socket.io";
import http from "http";

const server = http.createServer(app);
const io = new Server(server, { cors: { origin: "*" } });

io.on("connection", (socket) => {
  console.log("Utilisateur connecté :", socket.id);

  // Rejoindre une "room" spécifique (ex: l'ID de l'utilisateur)
  socket.on("join", (userId) => {
    socket.join(userId);
  });

  // Envoyer un message
  socket.on("send_message", (data) => {
    // data = { to: "ID_DESTINATAIRE", message: "Hello", from: "MON_ID" }
    io.to(data.to).emit("receive_message", data);
  });
});

server.listen(5000, () => console.log("Serveur chat sur port 5000"));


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
app.use('/api/chat', chatRouter);
app.use('/api/events',eventsRouter);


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
