import mongoose from 'mongoose';

const EventSchema = new mongoose.Schema({
  description: { type: String, required: true },
  createdAt: { type: Date, default: Date.now },
  authorName: { type: String, default: 'Coach' }
});

export default mongoose.model('Event', EventSchema);