import mongoose from 'mongoose';

const { Schema } = mongoose;

const ExerciseSchema = new Schema(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    name: String,
    muscles: [String],
    durationMin: Number,
    caloriesBurned: Number,
    date: { type: Date, default: Date.now }
  },
  { timestamps: true }
);

export default mongoose.model('Exercise', ExerciseSchema);
