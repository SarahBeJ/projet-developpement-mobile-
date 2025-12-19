import mongoose from 'mongoose';

const { Schema } = mongoose;

const MealSchema = new Schema(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    name: String,
    kcal: Number,
    proteins: Number,
    carbs: Number,
    fats: Number,
    date: { type: Date, default: Date.now }
  },
  { timestamps: true }
);

export default mongoose.model('Meal', MealSchema);
