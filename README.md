# Object Exchange

A separate two-phase group exercise website.

## Backend setup
1. Create a **new** project at https://supabase.com/dashboard.
2. Run `supabase.sql` in the new project's SQL Editor.
3. In Project Settings → API, copy the Project URL and public anon/publishable key.
4. Copy `.env.example` to `.env`, then fill in the values.

This starter uses open MVP database/storage policies for a trusted workshop. Anyone with the public project key can read and write the starter tables and images. Do not use it for confidential material or a public production audience without adding authenticated room membership and stricter server-side authorization.

## Run
```bash
npm install
npm run dev
```
Create a room and share the generated room link.

## Deploy free
Push the folder to GitHub, import it at https://vercel.com/new, and set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` as Vercel environment variables.
