# LAAB Studio Pilates — Staff Manager

Frontend React/Vite per il progetto Supabase `ymttzsoxywuonwthwmzk`.

## Configurazione locale

1. Installa Node.js 20 o superiore.
2. Copia `.env.example` in `.env`.
3. Inserisci `VITE_SUPABASE_URL` e la **publishable key** Supabase.
4. Esegui `npm install` e poi `npm run dev`.
5. Verifica la build con `npm run build`.

Non inserire mai `service_role`, secret key o password nel frontend, in Git o nelle variabili `VITE_*`.

## Pubblicazione su Vercel

- Importa il progetto in Vercel da un repository Git.
- Framework: Vite; comando build: `npm run build`; directory output: `dist`.
- Imposta le variabili `VITE_SUPABASE_URL` e `VITE_SUPABASE_PUBLISHABLE_KEY` nelle impostazioni del progetto Vercel.
- Dopo il deploy, configura in Supabase Auth > URL Configuration il dominio pubblico Vercel come Site URL e Redirect URL consentito.
- Esegui prima i test con account di prova per amministratrice e istruttrice.

`vercel.json` include la riscrittura SPA e alcuni header di sicurezza.

## Stato e limiti

Questa è una prima interfaccia applicativa: login email/password, viste amministratrice/istruttrice, lettura turni/presenze/compensi/documenti/comunicazioni, inviti istruttrici, impostazione PIN e tariffe, creazione turni e tipologie lezione, correzioni presenze, upload documenti e pubblicazione avvisi.

Il progetto non è ancora pubblicato su un dominio e non è stato collaudato end-to-end con account istruttrici. L'installazione delle dipendenze e la build non sono state verificate in questo ambiente; prima del rilascio sono necessari build, test dei flussi con account reali, test delle email di invito e verifica delle policy Storage.

## Pubblicazione gratuita su Cloudflare Pages

- Framework preset: **Vite**
- Build command: `npm run build`
- Build output directory: `dist`
- Node.js: `22`
- Environment variables (Production e Preview):
  - `VITE_SUPABASE_URL` = URL del progetto Supabase
  - `VITE_SUPABASE_PUBLISHABLE_KEY` = chiave publishable Supabase (mai usare la service-role key nel frontend)

La cartella `public` contiene `_redirects` per il routing SPA e `_headers` con intestazioni di sicurezza. Cloudflare copia questi file nella cartella `dist` durante la build.

Per la pubblicazione: collegare il repository GitHub a Cloudflare Pages, impostare i valori sopra e avviare il primo deploy. In alternativa, eseguire la build e caricare la cartella `dist` con Direct Upload.
