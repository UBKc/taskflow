import jwt from 'jsonwebtoken';
import dotenv from 'dotenv';

dotenv.config();

// anahtar yoksa sunucu hic acilmasin
const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) throw new Error('JWT_SECRET tanımlı değil, backend/.env dosyasına ekle.');
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '1d';

export function signToken(payload) {
  return jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });
}

export function verifyToken(token) {
  return jwt.verify(token, JWT_SECRET);
}
