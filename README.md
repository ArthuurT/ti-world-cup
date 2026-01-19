# ⚽ TI World Cup

Application PWA de pronostics pour la Coupe du Monde entre collègues.

## 🚀 Quick Start

### Prérequis

- [Docker](https://docs.docker.com/get-docker/) v24+
- [Docker Compose](https://docs.docker.com/compose/install/) v2+
- [Node.js](https://nodejs.org/) v20+ (pour le développement)

### Installation

```bash
# 1. Cloner le projet
git clone <repo-url>
cd ti-world-cup

# 2. Copier les fichiers d'environnement
cp .env.example .env

# 3. Lancer la stack
docker compose up -d

# 4. Accéder à l'application
open http://localhost
```

### URLs

| Service | URL | Description |
|---------|-----|-------------|
| **Application** | http://localhost | PWA TI World Cup |
| **Mailhog** | http://localhost:8025 | Emails interceptés (dev) |

## 📁 Structure du projet

```
ti-world-cup/
├── frontend/           # Application Vue.js 3
│   ├── src/
│   │   ├── assets/     # Styles, images
│   │   ├── components/ # Composants Vue
│   │   ├── pages/      # Pages/routes
│   │   ├── router/     # Vue Router
│   │   ├── services/   # API clients
│   │   ├── stores/     # Pinia stores
│   │   └── types/      # TypeScript types
│   ├── Dockerfile
│   └── package.json
├── supabase/
│   ├── migrations/     # Schema SQL
│   └── templates/      # Email templates
├── nginx/
│   └── nginx.conf      # Reverse proxy config
├── docs/               # Documentation
├── docker-compose.yml
└── README.md
```

## 🛠️ Développement

### Mode développement (avec HMR)

```bash
# 1. Démarrer les services backend
docker compose up -d db auth rest mailhog

# 2. Installer les dépendances frontend
cd frontend
npm install

# 3. Lancer le serveur de développement
npm run dev
```

L'application sera disponible sur http://localhost:5173 avec Hot Module Replacement.

### Commandes utiles

```bash
# Voir les logs
docker compose logs -f

# Arrêter les services
docker compose down

# Rebuild après modifications
docker compose up -d --build

# Accéder à la base de données
docker compose exec db psql -U postgres
```

## 🔐 Authentification

L'application utilise **Magic Link** (email sans mot de passe) :

1. L'utilisateur entre son email
2. Un lien de connexion est envoyé
3. Clic sur le lien → connecté !

**En développement**, les emails sont interceptés par Mailhog :
- Ouvrez http://localhost:8025
- Trouvez l'email et cliquez sur le lien

## 📊 Stack technique

| Couche | Technologie |
|--------|-------------|
| Frontend | Vue.js 3, TypeScript, Tailwind CSS |
| State | Pinia |
| Backend | Supabase (PostgreSQL, GoTrue, PostgREST) |
| Build | Vite |
| Tests | Vitest, Playwright |
| Deploy | Docker Compose |

## 📝 Documentation

- [Project Brief](docs/brief.md)
- [PRD](docs/prd.md)
- [Architecture](docs/architecture.md)
- [UI/UX Spec](docs/front-end-spec.md)

## 📄 License

Projet interne - Usage entreprise uniquement.

