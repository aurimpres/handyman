# Handyman Guide

Aplicație web Rails 8 care ghidează utilizatorii pas cu pas prin reparații casnice simple, cu analiză AI a pozelor prin Google Gemini (AI Studio).

---

## Stack

| Layer | Tehnologie |
|---|---|
| Framework | Ruby 3.3+, Rails 8, Hotwire (Turbo + Stimulus) |
| Assets | Propshaft + importmap (fără Node build) |
| CSS | Tailwind CSS via `tailwindcss-rails` |
| Bază de date | PostgreSQL 16+ cu extensia pgvector |
| Căutare semantică | `neighbor` gem |
| Jobs / Cache / Cable | Solid Queue / Solid Cache / Solid Cable |
| Fișiere | Active Storage (local disk) |
| AI | `ruby_llm` ≥ 1.7 cu Google Gemini (AI Studio) |
| Server | Hetzner — Puma + nginx + PM2 |
| PWA | manifest + service worker |
| Teste | Minitest + WebMock (fără apeluri AI reale) |

---

## Configurare Google Gemini

### 1. Obține cheia API

Mergi la <https://aistudio.google.com/app/apikey> și copiază cheia existentă (sau creează una nouă).

### 2. Setează variabilele de mediu

```bash
cp .env.example .env
# editează .env și pune GOOGLE_API_KEY=AIzaSy...
```

### 3. Verifică modelele disponibile

```bash
bin/rails runner "puts RubyLLM.models.select { |m| m.id.to_s.include?('gemini') }.map(&:id)"
```

Variabile AI:

| Variabilă | Implicit | Descriere |
|---|---|---|
| `GOOGLE_API_KEY` | — | Cheie Google AI Studio (obligatorie) |
| `AI_MODEL_FAST` | `gemini-1.5-flash` | Model pentru ghidare și Q&A |
| `AI_MODEL_VISION` | `gemini-1.5-pro` | Model pentru analiza pozelor |

---

## Setup local (development)

```bash
# 1. Dependențe
git clone git@github.com:aurimpres/handyman.git
cd handyman
bundle install

# 2. Variabile de mediu
cp .env.example .env     # editează cu datele tale

# 3. Bază de date (necesită PostgreSQL 16+ cu pgvector)
bin/rails db:create db:migrate

# 4. Solid Queue / Cache / Cable (doar prima dată)
bin/rails solid_queue:install:migrations db:migrate
bin/rails solid_cache:install:migrations db:migrate
bin/rails solid_cable:install:migrations db:migrate

# 5. Date inițiale (după Etapa 2)
bin/rails db:seed

# 6. Pornire (Rails + Tailwind watcher)
bin/dev
```

> **PostgreSQL + pgvector pe Ubuntu/Debian:**
> ```bash
> sudo apt install postgresql-16 postgresql-16-pgvector
> ```

---

## Teste

```bash
bin/rails test
```

Toate apelurile AI sunt mock-uite cu WebMock — testele nu fac niciodată apeluri reale la Gemini.

---

## Deploy pe Hetzner (root@2.31.146.0)

### Setup inițial pe server (o singură dată)

```bash
ssh root@2.31.146.0

# Clonează repo-ul
git clone git@github.com:aurimpres/handyman.git /var/www/handyman
cd /var/www/handyman

# Copiază și editează .env
cp .env.example .env
nano .env   # setează GOOGLE_API_KEY, DB_*, SECRET_KEY_BASE, RAILS_ENV=production

# Instalare gems + migrații + assets
bundle install --deployment
RAILS_ENV=production bin/rails db:create db:migrate
RAILS_ENV=production bin/rails solid_queue:install:migrations db:migrate
RAILS_ENV=production bin/rails solid_cache:install:migrations db:migrate
RAILS_ENV=production bin/rails solid_cable:install:migrations db:migrate
RAILS_ENV=production bin/rails assets:precompile tailwindcss:build db:seed

# Pornire cu PM2
pm2 start "bundle exec puma -C config/puma.rb" --name handyman
pm2 save
```

### nginx config (adaugă în `/etc/nginx/sites-available/handyman`)

```nginx
server {
    listen 80;
    server_name handyman.example.ro;   # înlocuiește cu domeniul tău

    root /var/www/handyman/public;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /cable {
        proxy_pass http://127.0.0.1:3000/cable;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "Upgrade";
    }

    location ~* \.(css|js|png|jpg|ico|woff2?)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

### Deploy normal (de pe mașina locală)

```bash
bash bin/deploy           # deploy master
bash bin/deploy my-branch # deploy un branch specific
```

---

## Structură proiect

```
app/
  controllers/
  models/
  services/
    repair_assistant.rb      # singurul punct de contact cu AI
  prompts/
    system_prompt.md         # prompt de sistem – versionat în git
  views/
  javascript/controllers/   # Stimulus controllers
  assets/stylesheets/       # Tailwind + CSS custom
config/
  puma.rb
  initializers/ruby_llm.rb  # configurare Gemini API key
bin/
  deploy                    # script deploy SSH pe Hetzner
db/migrate/
test/
  services/repair_assistant_test.rb
```

---

## Note de siguranță

- Ghidurile sunt sursa de adevăr. AI-ul **nu inventează** proceduri.
- Pașii cu `safety_gate: true` necesită confirmare explicită (UI + server).
- Dacă AI detectează o `StopCondition`, sesiunea trece în `stopped` și nu se poate continua.
- Promptul de sistem cere explicit recomandarea unui profesionist în caz de dubiu.
- Rate limiting: 30 de apeluri AI / oră / sesiune sau IP.
