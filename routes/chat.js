import express from 'express';
import { spawn } from 'child_process';

const router = express.Router();

router.post('/', (req, res) => {
  const { message } = req.body;
  if (!message) return res.status(400).json({ error: 'Message requis' });

  // Appelle le script Python
  const py = spawn('python3', ['script_gpt4all.py', message]);

  let output = '';
  let errorOutput = '';

  py.stdout.on('data', (data) => output += data.toString());
  py.stderr.on('data', (data) => errorOutput += data.toString());

  py.on('close', (code) => {
    if (code !== 0 || errorOutput) {
      return res.status(500).json({ error: 'Erreur GPT4All', details: errorOutput });
    }
    res.json({ reply: output.trim() });
  });
});

export default router;
