import { json } from '@sveltejs/kit';
import fs from 'fs';
import path from 'path';

const dbPath = path.resolve('data/db.json');

function readDb() {
  const data = fs.readFileSync(dbPath, 'utf-8');
  return JSON.parse(data);
}

export async function GET() {
  const db = readDb();
  const sortedUsers = db.users.sort((a: any, b: any) => b.impact - a.impact);
  
  // Re-rank
  sortedUsers.forEach((u: any, i: number) => u.rank = i + 1);
  
  return json(sortedUsers);
}
