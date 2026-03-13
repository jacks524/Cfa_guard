# CFA-GARD

Application de detection de faux billets CFA :
- Backend API: Django REST + TensorFlow/OpenCV + PostgreSQL + Redis
- Frontend: Flutter (mobile + web)

## 1) Prerequis

### Sans Docker
- Python 3.10+
- Flutter SDK 3.x
- PostgreSQL local
- Redis local

### Avec Docker
- Docker Engine

## 2) Lancer le backend

Le modele IA doit etre present ici:
- `cfagard_backend/core_ia/model/mobilenetv2_cfa.h5`

Si absent, l'endpoint `/api/analyser/` retourne `503`.

### A. Sans Docker

```bash
cd cfagard_backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Configurer les variables d'environnement (ou garder les valeurs par defaut):

```bash
export POSTGRES_DB=cfagard
export POSTGRES_USER=cfagard
export POSTGRES_PASSWORD=cfagard
export POSTGRES_HOST=127.0.0.1
export POSTGRES_PORT=5432
export REDIS_URL=redis://127.0.0.1:6379/1
```

Creer la base et l'utilisateur PostgreSQL si necessaire, puis migrer:

```bash
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

### B. Avec Docker

Le Docker backend demarre automatiquement:
- PostgreSQL local au conteneur
- Redis local au conteneur
- Migrations Django
- Gunicorn

```bash
cd cfagard_backend
docker build -t cfagard-backend .
docker run --rm -p 8000:8000 -p 5432:5432 -p 6379:6379 cfagard-backend
```

## 3) Swagger / Documentation API

Une fois le backend lance:
- Swagger UI: `http://localhost:8000/swagger/`
- ReDoc: `http://localhost:8000/redoc/`
- Schema OpenAPI JSON: `http://localhost:8000/swagger.json`

Endpoint principal:
- `POST /api/analyser/` (multipart/form-data, champ `image`)

## 4) Lancer le frontend Flutter

### A. Sans Docker (mobile)

```bash
cd cfagard_mobile
flutter pub get
flutter run
```

Note Android emulator:
- l'API pointe vers `http://10.0.2.2:8000`

Pour appareil physique, adaptez `baseUrl` dans:
- `cfagard_mobile/lib/services/api_service.dart`

### B. Sans Docker (web)

```bash
cd cfagard_mobile
flutter config --enable-web
flutter pub get
flutter run -d web-server --web-port 8080
```

### C. Avec Docker (frontend web auto)

```bash
cd cfagard_mobile
docker build -t cfagard-frontend .
docker run --rm -p 8080:80 cfagard-frontend
```

Puis ouvrez:
- `http://localhost:8080`

## 5) Demarrage complet en une commande (Docker Compose)

Depuis la racine du projet:

```bash
docker compose up --build
```

URLs:
- Frontend web: `http://localhost:8080`
- Backend API: `http://localhost:8000`
- Swagger: `http://localhost:8000/swagger/`

Arreter:

```bash
docker compose down
```

## 6) Demarrage complet en Docker (2 terminaux)

Terminal 1:
```bash
cd cfagard_backend
docker build -t cfagard-backend .
docker run --rm -p 8000:8000 -p 5432:5432 -p 6379:6379 cfagard-backend
```

Terminal 2:
```bash
cd cfagard_mobile
docker build -t cfagard-frontend .
docker run --rm -p 8080:80 cfagard-frontend
```

## 7) Verification rapide

- Backend health: `http://localhost:8000/`
- Swagger: `http://localhost:8000/swagger/`
- Frontend web: `http://localhost:8080`
- Analyse: via application Flutter (camera/galerie)
