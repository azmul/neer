# নীড় (Neer) — Web App

The patient web app: full feature parity with the Flutter mobile app, built with
**Next.js (App Router) + TypeScript + Tailwind v4 + TanStack Query**, talking to
the same Go/Gin backend at `/api/v1`.

Renders as a centered mobile-width column with the same design tokens
(pine/apricot/cream), Bengali fonts (Tiro Bangla + Hind Siliguri), and copy as
the mobile app.

## Features (parity with `mobile_app/`)

- Phone + OTP login (dev code shown), token in `localStorage`, auto-logout on 401
- Welcome → screening quiz → result plan
- Journey dashboard with **today card** (check-in + meds at a glance)
- Booking (doctors + slots → persisted appointment) → **Daily.co video call**
  (prebuilt iframe via `@daily-co/daily-js`)
- Care-coordinator chat
- Reports: list, **real file upload** (PDF/JPG/PNG), authenticated file view
- Learn library + article reader
- Tests selection, digital prescription, verified clinics, packages
- Daily symptom/mood **check-in** + history
- **Medication reminders**: mark doses taken, weekly adherence ring
- Partner invite (code from profile, copy-to-clipboard), profile + logout

## Run

```bash
# backend must be running on :8080 (see ../backend/README.md)
npm install
npm run dev          # http://localhost:3000
```

Configuration: `NEXT_PUBLIC_API_BASE_URL` (defaults to `http://localhost:8080`)
— see `.env.example`.

```bash
npm run build        # production build (type-checks all routes)
npm run start        # serve the production build
npm run lint         # eslint
```

## Structure

```
src/
├─ app/
│  ├─ login/ verify/           # public auth flow
│  └─ (app)/                   # RequireAuth guard
│     ├─ welcome/ quiz/ result/ partner/ article/[id]/ call/[id]/
│     └─ (tabs)/               # bottom tab bar shell
│        ├─ home/ book/ chat/ reports/ profile/          # 5 tabs
│        └─ subscribe/ tests/ prescription/ referral/
│           learn/ checkin/ medications/                 # keep the tab bar
├─ components/                 # ui.tsx (design system), tabbar, providers
└─ lib/                        # api.ts (typed client), auth.tsx, types.ts, bn.ts
```
