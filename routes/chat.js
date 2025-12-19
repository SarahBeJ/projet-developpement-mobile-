import express from 'express';
import fetch from 'node-fetch';
import 'dotenv/config';

const router = express.Router();

router.post('/', async (req, res) => {
  const { message } = req.body;
  if (!message) return res.status(400).json({ error: 'Message is required' });

  try {
    const response = await fetch(
      'https://router.huggingface.co/models/EleutherAI/gpt-neo-125M',
      {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${process.env.HF_API_KEY}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ inputs: message, options: { wait_for_model: true } }),
      }
    );

    if (!response.ok) {
      const text = await response.text();
      return res.status(500).json({ error: 'Hugging Face request failed', details: text });
    }

    const data = await response.json();
    const reply = Array.isArray(data) && data[0]?.generated_text ? data[0].generated_text : "Je n'ai pas compris.";
    res.json({ reply });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Hugging Face request failed', details: err.message });
  }
});

export default router;
