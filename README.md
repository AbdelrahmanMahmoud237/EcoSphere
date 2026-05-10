# 🌿 EcoSphere

**A full-stack sustainability platform — Web + Mobile**  
*Submission for Coolest Projects 2026*

EcoSphere turns climate action into a competitive, rewarding experience. Track CO₂ savings, verify electricity bills with AI, and compete on a global leaderboard — all from a beautiful dark-mode interface.

---

## 📱 Mobile App (Flutter)

Located in `/mobile/ecosphere_app`

### Features
- **Background GPS Tracking** — Persists while minimized via a foreground service with live notification (Android 14+ compliant)
- **AI Motion Classification** — Accelerometer-fused engine classifies walking, cycling, or motorized travel in real time
- **Anti-Spoofing** — Displacement validation (2.5 m minimum) + bounce-variance heuristics prevent fake movement
- **Gemini Vision Bill Analysis** — Photograph your electricity bill; Google Gemini 1.5 Flash extracts kWh, reduction %, and CO₂ offset automatically
- **Carbon Engine** — Calculates CO₂ savings vs. driving baseline per session
- **Supabase Auth + Leaderboard** — Account system with email auth, global rankings, XP, levels, and achievements
- **HyperOS Capsule Support** — Notification configured for Xiaomi HyperOS Dynamic Capsule display

### Tech Stack
| Layer | Technology |
|---|---|
| Framework | Flutter 3.x (Dart) |
| Background | `flutter_background_service` |
| GPS | `geolocator` |
| Sensors | `sensors_plus` |
| AI Vision | Google Gemini 1.5 Flash REST API |
| Auth + DB | Supabase (`supabase_flutter`) |
| Notifications | `flutter_local_notifications` |

### Setup

1. **Get a Gemini API key** (free) → [aistudio.google.com/app/apikey](https://aistudio.google.com/app/apikey)  
   Paste it in `lib/gemini_service.dart`:
   ```dart
   static const _apiKey = 'YOUR_KEY_HERE';
   ```

2. **Create a Supabase project** (free) → [supabase.com](https://supabase.com)  
   Paste URL + anon key in `lib/auth_service.dart`:
   ```dart
   const kSupabaseUrl  = 'https://xxxx.supabase.co';
   const kSupabaseAnon = 'eyJ...';
   ```
   Then run the SQL schema from `mobile/supabase_schema.sql` in the Supabase SQL Editor.

3. **Run the app:**
   ```bash
   cd mobile/ecosphere_app
   flutter pub get
   flutter run
   ```

---

## 🌐 Web App (SvelteKit)

Located in `/src`

### Features
- **Personal Impact Dashboard** — Real-time CO₂, recycling, and energy savings
- **Eco-Action Logger** — Log daily green actions (transport, diet, waste, etc.)
- **Global Leaderboard** — Community competition with badges
- **Premium Dark UI** — Glassmorphism, animated gradients, micro-interactions

### Tech Stack
| Layer | Technology |
|---|---|
| Framework | SvelteKit (Svelte 5) |
| Styling | Tailwind CSS v4 |
| Backend | Supabase (PostgreSQL) |

### Setup

```bash
npm install
npm run dev
# → http://localhost:5173
```

---

## 🗂️ Project Structure

```
CoolestProject/
├── src/                    # SvelteKit web app
│   ├── routes/             # Pages
│   └── lib/                # Shared components + Supabase client
├── mobile/
│   └── ecosphere_app/      # Flutter mobile app
│       ├── lib/            # Dart source
│       │   ├── main.dart
│       │   ├── background_service.dart   # GPS + sensor tracking
│       │   ├── gemini_service.dart       # Bill AI analysis
│       │   ├── auth_service.dart         # Supabase auth
│       │   ├── cloud_store.dart          # Leaderboard + profile sync
│       │   └── ...
│       └── android/        # Android config + manifest
└── README.md
```

---

## 📋 Supabase Schema

```sql
-- Run in Supabase SQL Editor
create table profiles (
  id uuid references auth.users primary key,
  username text not null default 'Eco Warrior',
  total_co2_kg float default 0,
  total_green_km float default 0,
  level int default 1,
  xp int default 0,
  created_at timestamptz default now()
);

create table sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references profiles(id) on delete cascade,
  mode text, distance_km float default 0,
  duration_s int default 0, co2_saved_kg float default 0,
  ai_confidence float default 0, verification_tag text,
  created_at timestamptz default now()
);

create table achievements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references profiles(id) on delete cascade,
  badge_key text not null, unlocked_at timestamptz default now(),
  unique(user_id, badge_key)
);

-- Atomic stat update
create or replace function increment_profile_stats(
  p_user_id uuid, p_co2 float, p_km float, p_xp int
) returns void language sql as $$
  update profiles set
    total_co2_kg = total_co2_kg + p_co2,
    total_green_km = total_green_km + p_km,
    xp = xp + p_xp,
    level = greatest(1, (xp + p_xp) / 100 + 1)
  where id = p_user_id;
$$;

-- RLS
alter table profiles enable row level security;
alter table sessions enable row level security;
alter table achievements enable row level security;
create policy "Public profiles" on profiles for select using (true);
create policy "Own profile" on profiles for all using (auth.uid() = id);
create policy "Own sessions" on sessions for all using (auth.uid() = user_id);
create policy "Own achievements" on achievements for all using (auth.uid() = user_id);
```

---

Built with ❤️ by **Abdelrahman Mahmoud** for Coolest Projects 2026
