import mongoose from 'mongoose';

const { Schema } = mongoose;

const UserSchema = new Schema(
  {
    name: { type: String, default: '' },
    email: { type: String, unique: true, required: true },
    passwordHash: { type: String, required: true },
    height: Number,     // taille
    weight: Number,     // poids
    age: Number,
    sex: { type: String, enum: ['male', 'female'], default: 'male' },
  },
  { timestamps: true }
);

export default mongoose.model('User', UserSchema);
