# Handyman Guide

Aplicație web Rails 8 care ghidează utilizatorii pas cu pas prin reparații casnice simple, cu analiză AI a pozelor prin Google Gemini (AI Studio).

**Live:** https://handyman.aurim-dev.space

---

## Stack

| Layer | Tehnologie |
|---|---|
| Framework | Ruby 3.3+, Rails 8, Hotwire (Turbo + Stimulus) |
| Assets | Propshaft + importmap (fără Node build) |
| CSS | Tailwind CSS v4 via `tailwindcss-rails` |
| Bază de date | PostgreSQL 17 cu extensia pgvector |
| Jobs / Cache | Solid Queue / Solid Cache (pe DB-ul principal) |
| Fișiere | Active Storage (local disk) |
| AI | `ruby_llm` ≥ 2.x cu Google Gemini (AI Studio) |
| Container | Docker + GitHub Container Registry (ghcr.io) |
| Hosting | Hetzner — Traefik v3 (Cloudflare proxy) + Docker Compose |
| PWA | manifest + service worker |

---

## Configurare Google Gemini

```bash
cp .env.example .env
# Setează GOOGLE_API_KEY cu cheia de la https://aistudio.google.com/app/apikey
```

Variabile AI:

| Variabilă | Implicit | Descriere |
|---|---|---|
| `GOOGLE_API_KEY` | — | Cheie Google AI Studio (obligatorie) |
| `AI_MODEL_FAST` | `gemini-3.5-flash-lite` | Model pentru ghidare și Q&A |
| `AI_MODEL_VISION` | `gemini-3.5-flash-lite` | Model pentru analiza pozelor |

> Modelele disponibile se pot lista cu:
> ```bash
> bin/rails runner "puts RubyLLM.models.select { |m| m.id.to_s.include?('gemini') }.map(&:id)"
> ```

---

## Setup local cu Docker (recomandat)

```bash
cp .env .env   # editează cu GOOGLE_API_KEY
docker compose up --build
```

La primul start, entrypoint-ul rulează automat:
- `active_storage:install`, `tailwindcss:build`
- `db:prepare` (create + migrate + seed)

Aplicația e disponibilă la **http://localhost:3002**.

### Fără Docker

```bash
bundle install
cp .env.example .env
bin/rails db:prepare
bin/dev   # Rails server + Tailwind watcher
```

---

## Deployment

### Flux CI/CD

Orice push pe `master` declanșează GitHub Actions care:
1. Construiește imaginea Docker
2. O publică pe `ghcr.io/aurimpres/handyman:latest` + tag scurt SHA
3. Șterge versiunile vechi (păstrează ultimele 3)

### Versioning

Releases se marchează cu tag-uri Git semantice (`vMAJOR.MINOR.PATCH`):

```bash
git tag v0.1.2
git push origin v0.1.2
```

CI construiește automat și publică imaginea cu tag-ul versiunii:
- `ghcr.io/aurimpres/handyman:latest`
- `ghcr.io/aurimpres/handyman:v0.1.2`

Serverul rulează întotdeauna `latest`. Tag-urile de versiune servesc ca referință și permit rollback:

```bash
# rollback la o versiune anterioară
ssh root@2.31.146.0
docker pull ghcr.io/aurimpres/handyman:v0.1.1
docker tag ghcr.io/aurimpres/handyman:v0.1.1 ghcr.io/aurimpres/handyman:latest
cd /opt/handyman && docker compose up -d
```

### ⚠️ Assets — de ce trebuie compilate la build time

Rails în producție servește **doar** fișiere fingerprint-ate din `public/assets/`
(ex. `tailwind-79e8188b.css`). Acestea **nu există** în repo — sunt generate de:

```dockerfile
RUN RAILS_ENV=production SECRET_KEY_BASE=dummy \
    bundle exec rails tailwindcss:build assets:precompile
```

Această comandă rulează în **Dockerfile** (build time), nu la runtime.
**Dacă o scoți din Dockerfile, toate asset-urile vor returna 404 în producție.**

În development, volumul `.:/rails` maschează această problemă — Rails servește
fișierele direct din sursă. De aceea eroarea apare doar pe server.

### Update pe server

```bash
ssh root@2.31.146.0
cd /opt/handyman
bash docker/update.sh   # docker compose pull + up -d
```

### Setup inițial pe server (o singură dată)

```bash
ssh root@2.31.146.0
mkdir -p /opt/handyman
git clone https://github.com/aurimpres/handyman.git /opt/handyman/app
cp /opt/handyman/app/docker-compose.yml /opt/handyman/docker-compose.yml
# Copiază și editează .env
cp /var/www/handyman/.env /opt/handyman/.env  # sau creează de la zero
# Autentificare ghcr.io (cu un PAT cu read:packages)
echo "TOKEN" | docker login ghcr.io -u aurimpres --password-stdin
# Pornire
cd /opt/handyman && bash docker/setup.sh
```

### Traefik — reverse proxy

Serverul folosește **Traefik v3** ca reverse proxy central, instalat la `/opt/traefik/`. Handyman nu expune niciun port pe host — containerul e pe rețeaua Docker externă `proxy` și declară rutarea prin label-uri în `docker-compose.yml`:

```yaml
networks:
  - proxy
labels:
  - "traefik.enable=true"
  - "traefik.http.routers.handyman.rule=Host(`handyman.aurim-dev.space`)"
  - "traefik.http.routers.handyman.entrypoints=web"
  - "traefik.http.services.handyman.loadbalancer.server.port=3000"
```

**SSL:** Cloudflare Flexible — Traefik ascultă pe portul 80.

**Rutare curentă pe server:**

| Domeniu | Serviciu | Status |
|---|---|---|
| `handyman.aurim-dev.space` | handyman | activ |
| `bot.aurim-dev.space` | whatsapp-ai | activ |
| `aurim-dev.space` | plane-web | activ |
| `mail.aurim-dev.space` | mailcatcher (intern plane-web) | activ |

Restart Traefik după modificări de config:
```bash
cd /opt/traefik && docker compose restart
```

---

## Structură proiect

```
app/
  controllers/
    guides_controller.rb
    repair_sessions_controller.rb
  models/
  services/
    repair_assistant.rb      # singurul punct de contact cu Gemini
  views/
    guides/                  # index + show
    repair_sessions/         # new + show (sesiune interactivă)
  assets/
    tailwind/application.css # sursă CSS (input pentru tailwindcss)
    builds/tailwind.css      # output compilat — generat la build, nu în git
config/
  environments/production.rb
  initializers/ruby_llm.rb
docker/
  setup.sh                   # instalare inițială pe server
  update.sh                  # update (pull + restart)
.github/workflows/
  docker-publish.yml         # CI: build + push ghcr.io pe master
```

---

## Note de siguranță

- Ghidurile **nu** sunt sursa de adevăr. AI-ul **poate** inventa proceduri — verifică întotdeauna cu un specialist.
- Pașii cu `safety_gate: true` necesită confirmare explicită înainte de a avansa.
- Dacă AI detectează o situație periculoasă (`stop: true`), sesiunea se oprește.
- Promptul de sistem cere explicit recomandarea unui profesionist în caz de dubiu.
