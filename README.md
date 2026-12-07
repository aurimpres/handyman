# Cum Dreg

Aplicație web Rails 8 care ghidează utilizatorii pas cu pas prin reparații casnice, cu asistență AI prin Google Gemini (AI Studio). Marca **Cum Dreg** („cum dreg [ceva]” = how do I fix it).

**Producție:** https://cumdreg.ro · **Staging:** https://handyman.aurim-dev.space
(aceeași aplicație, servită pe ambele domenii — vezi *Domenii & medii* mai jos.)

---

## Funcționalități

- **Ghiduri pas cu pas** pentru reparații casnice, cu band de categorie și feedback („👍 util").
- **Căutare AI** din text sau poză (Google Gemini) + **sesiuni de reparație** interactive cu safety-gates.
- **Cartea tehnică a casei** („Casa mea") — inventar + memento-uri de mentenanță pe email.
- **Cere un ghid** — utilizatorii cer ghiduri; adminul le generează cu AI și îi notifică.
- **Specialiști**: director public + **auto-aplicare** („Devino specialist") cu documente de verificare; adminul aprobă/respinge/suspendă.
- **Notificări pe email** cu preferințe per-categorie (mentenanță, cereri de ghid, activitate specialist/admin, noutăți) + **broadcast de noutăți** din panoul admin.
- **Autentificare în doi pași**: **TOTP obligatoriu pentru admini** (aplicație de autentificare + coduri de recuperare), **OTP pe email opțional** pentru utilizatori, „remember this device" 30 de zile.
- **Panou admin** gestionat, ascuns în spatele unei căi obscure configurabile (`ADMIN_PATH`).
- **Banner „în construcție"** la nivel de site, activabil din env (`SITE_NOTICE`).

---

## Stack

| Layer | Tehnologie |
|---|---|
| Framework | Ruby 3.3+, Rails 8, Hotwire (Turbo + Stimulus) |
| Assets | Propshaft + importmap (fără Node build) |
| CSS | Tailwind CSS v4 via `tailwindcss-rails` |
| Bază de date | PostgreSQL 17 cu extensia pgvector |
| Jobs / Cache | Solid Queue / Solid Cache (pe DB-ul principal) — worker rulat în Puma (`SOLID_QUEUE_IN_PUMA`) |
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

Imaginea Docker se construiește la **tag-uri de versiune** (`v*`), **nu** la push pe `master`:
1. `git tag vX.Y.Z && git push origin vX.Y.Z`
2. GitHub Actions construiește și publică `ghcr.io/aurimpres/handyman:latest` + `:vX.Y.Z`
3. Șterge versiunile vechi (păstrează ultimele 3)

> Deci: merge PR în `master` → `git tag vX.Y.Z && git push origin vX.Y.Z` → pe server `cd /var/www/handyman && git pull && bash docker/update.sh`.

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

### Domenii & medii (staging / producție)

Aceeași aplicație (un singur container) servește **ambele domenii** printr-o singură regulă Traefik:

| Domeniu | Mediu | Email |
|---|---|---|
| `cumdreg.ro` (+ `www`) | **producție** | real, prin **Resend** (`noreply@cumdreg.ro`) |
| `handyman.aurim-dev.space` | **staging** | prins de **mailcatcher** (nu pleacă nimic) |

Diferențierea se face **per-host** (`Current.host`, setat în `ApplicationController`): vezi `app/mailers/application_mailer.rb`. Dacă `PROD_SMTP_*` lipsește, totul cade înapoi pe mailcatcher.

- **Domeniul** `cumdreg.ro` e înregistrat la **RoTLD**, cu nameserverele delegate la **Cloudflare** (DNS + proxy).
- **⚠️ Cloudflare SSL/TLS trebuie setat pe `Flexible`** pentru fiecare zonă. Traefik servește aplicația doar pe entrypoint-ul `web` (**port 80**). O zonă nouă e implicit pe `Full` → Cloudflare lovește origin-ul pe `:443` unde nu există ruter → **404**. (Exact asta a pățit cumdreg.ro la lansare.)
- Doar `cumdreg.ro` e indexat de Google; staging-ul are `noindex` (vezi layout) + canonical către cumdreg.ro.

### Email (Resend)

Producția trimite tranzacțional prin **Resend** (SMTP). Domeniul `cumdreg.ro` e verificat în Resend (SPF/DKIM adăugate în Cloudflare prin „Auto configure”). Variabile în `.env` pe server:

```
PROD_SMTP_ADDRESS=smtp.resend.com
PROD_SMTP_PORT=587
PROD_SMTP_USERNAME=resend
PROD_SMTP_PASSWORD=re_...        # API key Resend
PROD_SMTP_DOMAIN=cumdreg.ro
# PROD_MAIL_FROM are default „Cum Dreg <noreply@cumdreg.ro>”
```

Staging folosește `SMTP_ADDRESS=mailcatcher` / `SMTP_PORT=1025` (vezi `docker-compose.prod.yml`).

### Variabile de mediu (ops / producție)

Pe lângă cele AI și SMTP, serverul folosește (toate trecute prin `docker-compose.prod.yml` din `.env`):

| Variabilă | Implicit | Descriere |
|---|---|---|
| `SOLID_QUEUE_IN_PUMA` | `true` (prod) | Rulează supervizorul Solid Queue în Puma. **Obligatoriu** — altfel joburile `deliver_later` și taskurile recurente (memento-uri, curățenie) nu se procesează. |
| `ADMIN_PATH` | `panou-9x2k` | Calea publică a panoului admin (anti brute-force). Setează o valoare secretă în `.env` pe server; helperele de rută rămân `admin_*_path`. |
| `AR_ENCRYPTION_PRIMARY_KEY` | — | Chei Active Record encryption care **criptează secretul TOTP** la rest. |
| `AR_ENCRYPTION_DETERMINISTIC_KEY` | — | ↳ Generează toate trei cu `bin/rails db:encryption:init`. |
| `AR_ENCRYPTION_KEY_DERIVATION_SALT` | — | ↳ **Obligatorii pentru 2FA** în producție (dev/test au fallback-uri). |
| `SITE_NOTICE` | *(gol)* | Mesaj pentru bannerul „în construcție" afișat pe tot site-ul. Gol = dezactivat. |

> **2FA la deploy:** după activare, **primul login de admin forțează înrolarea TOTP** (scanezi un QR, primești coduri de recuperare). Asigură-te că `AR_ENCRYPTION_*` sunt setate *înainte* de deploy, altfel secretul TOTP nu poate fi criptat/decriptat.

### Compose: dev vs prod

- **`docker-compose.yml`** = dev (`build: .` + mount `.:/rails` + `localhost:3002`).
- **`docker-compose.prod.yml`** = prod (imaginea ghcr, fără mount, `RAILS_SERVE_STATIC_FILES=true`, volum persistent `handyman_storage` pentru Active Storage, rutare Traefik pe port 3000). `docker/update.sh` folosește `-f docker-compose.prod.yml`.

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
cd /var/www/handyman
git pull                 # aduce docker-compose.prod.yml + sursa
bash docker/update.sh    # docker compose -f docker-compose.prod.yml pull web + up -d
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
  - "traefik.http.routers.handyman.rule=Host(`cumdreg.ro`) || Host(`www.cumdreg.ro`) || Host(`handyman.aurim-dev.space`)"
  - "traefik.http.routers.handyman.entrypoints=web"
  - "traefik.http.services.handyman.loadbalancer.server.port=3000"
```

**SSL:** Cloudflare **Flexible** pe fiecare zonă — Traefik ascultă doar pe portul 80 (entrypoint `web`). Vezi avertismentul din *Domenii & medii*.

**Rutare curentă pe server:**

| Domeniu | Serviciu | Status |
|---|---|---|
| `cumdreg.ro` + `www.cumdreg.ro` | handyman (producție) | activ |
| `handyman.aurim-dev.space` | handyman (staging) | activ |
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
  docker-publish.yml         # CI: build + push ghcr.io la tag-uri v*
  security.yml               # CI: Brakeman + bundler-audit (pe PR + master)
```

---

## Note de siguranță

- Ghidurile **nu** sunt sursa de adevăr. AI-ul **poate** inventa proceduri — verifică întotdeauna cu un specialist.
- Pașii cu `safety_gate: true` necesită confirmare explicită înainte de a avansa.
- Dacă AI detectează o situație periculoasă (`stop: true`), sesiunea se oprește.
- Promptul de sistem cere explicit recomandarea unui profesionist în caz de dubiu.

---

## Conformitate (GDPR & consimțământ)

- **Pagini legale/ajutor** (linkate în footer): `/confidentialitate` (GDPR), `/termeni` (include disclaimer-ul AI), `/cum-functioneaza`, `/credite`.
- **Consimțământ AI**: cerut la prima căutare AI — cookie pentru vizitatori anonimi; `users.ai_consent_at` + toggle în *Cont* pentru utilizatori logați (`AiConsentsController`).
- **Cookie banner**: doar cookie-uri esențiale (sesiune + preferințe).
- **Disclaimer „generat de AI”** afișat pe fiecare pagină de ghid.
- Conținutul legal este un draft — revizuiește-l cu un specialist înainte de uz comercial.
