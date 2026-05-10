import { json } from '@sveltejs/kit';
import fs from 'fs';
import path from 'path';

const dbPath = path.resolve('data/db.json');

function readDb() {
  const data = fs.readFileSync(dbPath, 'utf-8');
  return JSON.parse(data);
}

function writeDb(data: any) {
  fs.writeFileSync(dbPath, JSON.stringify(data, null, 2));
}

export async function GET() {
  const db = readDb();
  return json(db.actions.sort((a: any, b: any) => new Date(b.timestamp).getTime() - new Date(a.timestamp).getTime()));
}

export async function POST({ request }) {
  const body = await request.json();
  const db = readDb();
  
  const newAction = {
    id: `act-${Date.now()}`,
    userId: 'user-1', // Default to current user for demo
    ...body,
    timestamp: new Date().toISOString()
  };
  
  db.actions.push(newAction);
  
  // Update user impact
  const user = db.users.find((u: any) => u.id === 'user-1');
  if (user) {
    user.impact += body.impact;
    user.actions_count += 1;
  }
  
  writeDb(db);
  
  return json(newAction);
}
