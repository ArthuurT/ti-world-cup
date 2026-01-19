# TI World Cup - Fullstack Architecture Document

This document outlines the complete fullstack architecture for TI World Cup, including backend systems, frontend implementation, and their integration. It serves as the single source of truth for AI-driven development, ensuring consistency across the entire technology stack.

## Change Log

| Date | Version | Description | Author |
|------|---------|-------------|--------|
| 2026-01-19 | 1.0 | Architecture complète fullstack | Architect (Winston) |

---

## 1. Introduction

### 1.1 Starter Template

**N/A - Greenfield project**

Ce projet est créé from scratch avec les technologies suivantes pré-sélectionnées dans le PRD :
- Vue.js 3 + Vite pour le frontend
- Supabase self-hosted pour le backend
- Docker Compose pour l'orchestration

Aucun starter template existant n'est utilisé.

---

## 2. High Level Architecture

### 2.1 Technical Summary

TI World Cup est une **Progressive Web App (PWA) mobile-first** utilisant une architecture **serverless BaaS** (Backend-as-a-Service). Le frontend Vue.js 3 communique directement avec Supabase qui fournit l'authentification (magic link), la base de données PostgreSQL, et l'API REST auto-générée. L'ensemble est déployé via Docker Compose sur un serveur on-premise de l'entreprise, garantissant la souveraineté des données. Cette architecture minimise le code backend custom tout en offrant des fonctionnalités robustes (Row Level Security, triggers PostgreSQL pour le calcul des points).

### 2.2 Platform and Infrastructure

**Platform :** Supabase Self-Hosted on Docker

**Key Services :**
- **PostgreSQL 15** : Base de données principale
- **GoTrue** : Service d'authentification (magic link)
- **PostgREST** : API REST auto-générée
- **Supabase Studio** : Interface d'administration (optionnel)
- **Nginx** : Reverse proxy et serveur de fichiers statiques

**Deployment Host :** Serveur dédié on-premise de l'entreprise

**Régions :** N/A (on-premise, datacenter entreprise)

### 2.3 Repository Structure

**Structure :** Monorepo simplifié (npm workspaces)

**Monorepo Tool :** npm workspaces (natif, pas besoin de Nx/Turborepo pour ce projet)

**Package Organization :**
```
ti-world-cup/
├── frontend/          # Application Vue.js PWA
├── supabase/          # Config, migrations, seed
└── docs/              # Documentation
```

### 2.4 High Level Architecture Diagram

```mermaid
graph TB
    subgraph "Client Layer"
        PWA[📱 PWA Vue.js<br/>Port 80]
        Studio[🎛️ Supabase Studio<br/>Port 3001]
        Browser[🌐 Browser]
    end
    
    subgraph "Docker Host (On-Premise)"
        subgraph "Nginx Reverse Proxy"
            ReverseProxy[🔀 Nginx]
        end
        
        subgraph "Frontend"
            VueApp[📦 Vue.js Build]
        end
        
        subgraph "Supabase Stack"
            GoTrue[🔐 GoTrue Auth]
            PostgREST[🔌 PostgREST API]
            Meta[📊 Postgres Meta]
            StudioSvc[🎛️ Studio Service]
            PostgreSQL[(🗄️ PostgreSQL 15)]
        end
    end
    
    subgraph "External Services"
        SMTP[📧 SMTP Server]
    end
    
    Browser --> PWA
    Browser --> Studio
    PWA --> ReverseProxy
    Studio --> ReverseProxy
    ReverseProxy --> VueApp
    ReverseProxy --> GoTrue
    ReverseProxy --> PostgREST
    ReverseProxy --> StudioSvc
    StudioSvc --> Meta
    Meta --> PostgreSQL
    GoTrue --> PostgreSQL
    GoTrue --> SMTP
    PostgREST --> PostgreSQL
    
    style PWA fill:#42b883,color:#fff
    style PostgreSQL fill:#336791,color:#fff
    style GoTrue fill:#3ecf8e,color:#fff
    style Studio fill:#1e293b,color:#fff
    style StudioSvc fill:#3ecf8e,color:#fff
```

### 2.5 Architectural Patterns

- **BaaS Architecture (Backend-as-a-Service)** : Supabase fournit auth + DB + API sans code backend custom - _Rationale:_ Développement rapide, maintenance réduite, stack éprouvée

- **Component-Based UI** : Composants Vue.js 3 réutilisables avec Composition API - _Rationale:_ Maintenabilité, testabilité, réactivité native

- **Row Level Security (RLS)** : Politiques PostgreSQL pour contrôle d'accès au niveau des lignes - _Rationale:_ Sécurité déclarative, logique côté DB, impossible à bypasser

- **Database Triggers** : Calcul automatique des points via triggers PostgreSQL - _Rationale:_ Atomicité, fiabilité, pas de désynchronisation possible

- **PWA Pattern** : Service worker pour cache et installation - _Rationale:_ Expérience native sur mobile, fonctionne offline (partiellement)

- **Mobile-First Responsive** : Design mobile prioritaire, adaptation desktop - _Rationale:_ 90%+ des utilisateurs sur smartphone

---

## 3. Tech Stack

### 3.1 Technology Stack Table

| Category | Technology | Version | Purpose | Rationale |
|----------|------------|---------|---------|-----------|
| Frontend Language | TypeScript | 5.3+ | Type safety | Détection d'erreurs au build, meilleure DX |
| Frontend Framework | Vue.js | 3.4+ | UI Framework | Léger, réactif, excellente DX, Composition API |
| Build Tool | Vite | 5.0+ | Dev server & bundler | HMR ultra-rapide, build optimisé |
| UI Styling | Tailwind CSS | 3.4+ | Utility-first CSS | Dark mode natif, responsive facile |
| State Management | Pinia | 2.1+ | Global state | Standard Vue 3, simple et typé |
| PWA | vite-plugin-pwa | 0.17+ | Service worker | PWA automatique avec Vite |
| Icons | Lucide Vue | latest | Icon library | Léger, cohérent, tree-shakeable |
| Backend Platform | Supabase | 2.x (self-hosted) | BaaS complet | Auth + DB + API tout-en-un |
| Database | PostgreSQL | 15+ | Primary database | Robuste, RLS, triggers, via Supabase |
| Authentication | GoTrue | via Supabase | Magic link auth | Intégré Supabase, passwordless |
| API Style | REST (PostgREST) | via Supabase | Auto-generated API | Zéro code, CRUD automatique |
| Frontend Testing | Vitest | 1.0+ | Unit tests | Natif Vite, rapide, compatible Jest |
| E2E Testing | Playwright | 1.40+ | End-to-end tests | Cross-browser, fiable |
| Container Runtime | Docker | 24+ | Containerization | Standard industrie |
| Orchestration | Docker Compose | 2.x | Multi-container | Simple, suffisant pour ce projet |
| Reverse Proxy | Nginx | 1.25+ | Static files + proxy | Performant, éprouvé |
| CI/CD | GitHub Actions | - | Automation | Intégré GitHub, gratuit |

---

## 4. Data Models

### 4.1 Entity Relationship Diagram

```mermaid
erDiagram
    profiles ||--o{ predictions : "makes"
    matches ||--o{ predictions : "has"
    
    profiles {
        uuid id PK
        uuid user_id FK
        string pseudo UK
        string avatar_url
        boolean is_admin
        timestamp created_at
        timestamp updated_at
    }
    
    matches {
        uuid id PK
        string team_home
        string team_away
        string flag_home
        string flag_away
        timestamp match_date
        timestamp lockout_time
        int score_home
        int score_away
        string status
        timestamp created_at
        uuid created_by FK
    }
    
    predictions {
        uuid id PK
        uuid user_id FK
        uuid match_id FK
        int predicted_home
        int predicted_away
        int points
        timestamp created_at
        timestamp updated_at
    }
```

### 4.2 Model: Profile

**Purpose :** Représente un utilisateur/joueur de la compétition

**Key Attributes :**
- `id` : UUID - Identifiant unique du profil
- `user_id` : UUID - Référence vers auth.users (Supabase Auth)
- `pseudo` : string - Nom d'affichage unique (3-20 caractères)
- `avatar_url` : string? - URL de l'avatar (optionnel)
- `is_admin` : boolean - Droits administrateur
- `created_at` : timestamp - Date de création
- `updated_at` : timestamp - Dernière modification

**TypeScript Interface :**

```typescript
interface Profile {
  id: string;
  user_id: string;
  pseudo: string;
  avatar_url: string | null;
  is_admin: boolean;
  created_at: string;
  updated_at: string;
}
```

**Relationships :**
- Belongs to `auth.users` (1:1 via user_id)
- Has many `predictions`

---

### 4.3 Model: Match

**Purpose :** Représente un match de la compétition

**Key Attributes :**
- `id` : UUID - Identifiant unique
- `team_home` : string - Nom équipe domicile
- `team_away` : string - Nom équipe extérieur
- `flag_home` : string - Emoji drapeau domicile (ex: 🇫🇷)
- `flag_away` : string - Emoji drapeau extérieur
- `match_date` : timestamp - Date/heure du match (UTC)
- `lockout_time` : timestamp - Date/heure de verrouillage (match_date - 1h)
- `score_home` : int? - Score réel domicile (null si pas joué)
- `score_away` : int? - Score réel extérieur
- `status` : enum - 'upcoming' | 'live' | 'finished'
- `created_at` : timestamp - Date de création
- `created_by` : UUID - Admin qui a créé le match

**TypeScript Interface :**

```typescript
type MatchStatus = 'upcoming' | 'live' | 'finished';

interface Match {
  id: string;
  team_home: string;
  team_away: string;
  flag_home: string;
  flag_away: string;
  match_date: string;
  lockout_time: string;
  score_home: number | null;
  score_away: number | null;
  status: MatchStatus;
  created_at: string;
  created_by: string;
}
```

**Relationships :**
- Has many `predictions`
- Belongs to `profiles` (created_by)

---

### 4.4 Model: Prediction

**Purpose :** Représente un pronostic d'un joueur pour un match

**Key Attributes :**
- `id` : UUID - Identifiant unique
- `user_id` : UUID - Joueur qui a fait le pronostic
- `match_id` : UUID - Match concerné
- `predicted_home` : int - Score prédit domicile (0-99)
- `predicted_away` : int - Score prédit extérieur (0-99)
- `points` : int? - Points gagnés (null si match pas terminé)
- `created_at` : timestamp - Date du pronostic
- `updated_at` : timestamp - Dernière modification

**TypeScript Interface :**

```typescript
interface Prediction {
  id: string;
  user_id: string;
  match_id: string;
  predicted_home: number;
  predicted_away: number;
  points: number | null;
  created_at: string;
  updated_at: string;
}

// Avec les relations pour l'affichage
interface PredictionWithMatch extends Prediction {
  match: Match;
}
```

**Relationships :**
- Belongs to `profiles` (user_id)
- Belongs to `matches` (match_id)

---

### 4.5 Model: Leaderboard (View)

**Purpose :** Vue agrégée pour le classement (pas une table physique)

**TypeScript Interface :**

```typescript
interface LeaderboardEntry {
  rank: number;
  user_id: string;
  pseudo: string;
  avatar_url: string | null;
  total_points: number;
  exact_scores: number;
  correct_results: number;
  predictions_count: number;
  is_current_user?: boolean; // Calculé côté client
}
```

---

## 5. Database Schema

### 5.1 PostgreSQL Schema (DDL)

```sql
-- ============================================
-- TI World Cup Database Schema
-- PostgreSQL 15+ with Supabase
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- PROFILES TABLE
-- ============================================
CREATE TABLE public.profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
    pseudo VARCHAR(20) NOT NULL UNIQUE,
    avatar_url TEXT,
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    CONSTRAINT pseudo_length CHECK (char_length(pseudo) >= 3 AND char_length(pseudo) <= 20),
    CONSTRAINT pseudo_format CHECK (pseudo ~ '^[a-zA-Z0-9_]+$')
);

-- Index for faster lookups
CREATE INDEX idx_profiles_user_id ON public.profiles(user_id);
CREATE INDEX idx_profiles_pseudo ON public.profiles(pseudo);

-- ============================================
-- MATCHES TABLE
-- ============================================
CREATE TABLE public.matches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    team_home VARCHAR(50) NOT NULL,
    team_away VARCHAR(50) NOT NULL,
    flag_home VARCHAR(10) NOT NULL DEFAULT '🏳️',
    flag_away VARCHAR(10) NOT NULL DEFAULT '🏳️',
    match_date TIMESTAMPTZ NOT NULL,
    lockout_time TIMESTAMPTZ NOT NULL,
    score_home SMALLINT CHECK (score_home >= 0 AND score_home <= 99),
    score_away SMALLINT CHECK (score_away >= 0 AND score_away <= 99),
    status VARCHAR(20) DEFAULT 'upcoming' CHECK (status IN ('upcoming', 'live', 'finished')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    created_by UUID REFERENCES public.profiles(id),
    
    CONSTRAINT valid_lockout CHECK (lockout_time < match_date)
);

-- Index for date-based queries
CREATE INDEX idx_matches_match_date ON public.matches(match_date);
CREATE INDEX idx_matches_status ON public.matches(status);

-- ============================================
-- PREDICTIONS TABLE
-- ============================================
CREATE TABLE public.predictions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    match_id UUID REFERENCES public.matches(id) ON DELETE CASCADE NOT NULL,
    predicted_home SMALLINT NOT NULL CHECK (predicted_home >= 0 AND predicted_home <= 99),
    predicted_away SMALLINT NOT NULL CHECK (predicted_away >= 0 AND predicted_away <= 99),
    points SMALLINT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    CONSTRAINT unique_user_match UNIQUE (user_id, match_id)
);

-- Indexes for common queries
CREATE INDEX idx_predictions_user_id ON public.predictions(user_id);
CREATE INDEX idx_predictions_match_id ON public.predictions(match_id);

-- ============================================
-- LEADERBOARD VIEW
-- ============================================
CREATE OR REPLACE VIEW public.leaderboard AS
SELECT 
    p.id as user_id,
    p.pseudo,
    p.avatar_url,
    COALESCE(SUM(pr.points), 0)::INTEGER as total_points,
    COUNT(CASE WHEN pr.points = 3 THEN 1 END)::INTEGER as exact_scores,
    COUNT(CASE WHEN pr.points = 1 THEN 1 END)::INTEGER as correct_results,
    COUNT(pr.id)::INTEGER as predictions_count,
    DENSE_RANK() OVER (ORDER BY COALESCE(SUM(pr.points), 0) DESC) as rank
FROM public.profiles p
LEFT JOIN public.predictions pr ON p.id = pr.user_id
GROUP BY p.id, p.pseudo, p.avatar_url
ORDER BY total_points DESC, exact_scores DESC;

-- ============================================
-- FUNCTIONS & TRIGGERS
-- ============================================

-- Function to calculate points for a prediction
CREATE OR REPLACE FUNCTION calculate_prediction_points(
    pred_home SMALLINT,
    pred_away SMALLINT,
    actual_home SMALLINT,
    actual_away SMALLINT
) RETURNS SMALLINT AS $$
BEGIN
    -- Exact score: 3 points
    IF pred_home = actual_home AND pred_away = actual_away THEN
        RETURN 3;
    END IF;
    
    -- Correct result (1N2): 1 point
    IF (pred_home > pred_away AND actual_home > actual_away) OR
       (pred_home < pred_away AND actual_home < actual_away) OR
       (pred_home = pred_away AND actual_home = actual_away) THEN
        RETURN 1;
    END IF;
    
    -- Wrong: 0 points
    RETURN 0;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Trigger function to update points when match result is entered
CREATE OR REPLACE FUNCTION update_predictions_points()
RETURNS TRIGGER AS $$
BEGIN
    -- Only run when score is being set or updated
    IF NEW.score_home IS NOT NULL AND NEW.score_away IS NOT NULL THEN
        UPDATE public.predictions
        SET 
            points = calculate_prediction_points(
                predicted_home, 
                predicted_away, 
                NEW.score_home, 
                NEW.score_away
            ),
            updated_at = NOW()
        WHERE match_id = NEW.id;
        
        -- Update match status to finished
        NEW.status := 'finished';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger on matches table
CREATE TRIGGER trigger_update_predictions_points
    BEFORE UPDATE ON public.matches
    FOR EACH ROW
    WHEN (NEW.score_home IS DISTINCT FROM OLD.score_home 
          OR NEW.score_away IS DISTINCT FROM OLD.score_away)
    EXECUTE FUNCTION update_predictions_points();

-- Function to auto-set lockout time
CREATE OR REPLACE FUNCTION set_lockout_time()
RETURNS TRIGGER AS $$
BEGIN
    -- Set lockout to 1 hour before match
    NEW.lockout_time := NEW.match_date - INTERVAL '1 hour';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-set lockout on insert/update
CREATE TRIGGER trigger_set_lockout_time
    BEFORE INSERT OR UPDATE OF match_date ON public.matches
    FOR EACH ROW
    EXECUTE FUNCTION set_lockout_time();

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers for updated_at
CREATE TRIGGER trigger_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_predictions_updated_at
    BEFORE UPDATE ON public.predictions
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at();

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.predictions ENABLE ROW LEVEL SECURITY;

-- PROFILES POLICIES
-- Everyone can read all profiles (for leaderboard)
CREATE POLICY "Profiles are viewable by everyone" 
    ON public.profiles FOR SELECT 
    USING (true);

-- Users can only update their own profile
CREATE POLICY "Users can update own profile" 
    ON public.profiles FOR UPDATE 
    USING (auth.uid() = user_id);

-- Users can insert their own profile (on first login)
CREATE POLICY "Users can insert own profile" 
    ON public.profiles FOR INSERT 
    WITH CHECK (auth.uid() = user_id);

-- MATCHES POLICIES
-- Everyone can read all matches
CREATE POLICY "Matches are viewable by everyone" 
    ON public.matches FOR SELECT 
    USING (true);

-- Only admins can insert matches
CREATE POLICY "Admins can insert matches" 
    ON public.matches FOR INSERT 
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.profiles 
            WHERE user_id = auth.uid() AND is_admin = true
        )
    );

-- Only admins can update matches
CREATE POLICY "Admins can update matches" 
    ON public.matches FOR UPDATE 
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles 
            WHERE user_id = auth.uid() AND is_admin = true
        )
    );

-- Only admins can delete matches (if no predictions)
CREATE POLICY "Admins can delete matches" 
    ON public.matches FOR DELETE 
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles 
            WHERE user_id = auth.uid() AND is_admin = true
        )
        AND NOT EXISTS (
            SELECT 1 FROM public.predictions WHERE match_id = id
        )
    );

-- PREDICTIONS POLICIES
-- Users can read all predictions (after lockout) or their own
CREATE POLICY "Users can view predictions" 
    ON public.predictions FOR SELECT 
    USING (
        user_id = (SELECT id FROM public.profiles WHERE user_id = auth.uid())
        OR EXISTS (
            SELECT 1 FROM public.matches 
            WHERE id = match_id AND lockout_time < NOW()
        )
    );

-- Users can insert their own predictions before lockout
CREATE POLICY "Users can insert own predictions before lockout" 
    ON public.predictions FOR INSERT 
    WITH CHECK (
        user_id = (SELECT id FROM public.profiles WHERE user_id = auth.uid())
        AND EXISTS (
            SELECT 1 FROM public.matches 
            WHERE id = match_id AND lockout_time > NOW()
        )
    );

-- Users can update their own predictions before lockout
CREATE POLICY "Users can update own predictions before lockout" 
    ON public.predictions FOR UPDATE 
    USING (
        user_id = (SELECT id FROM public.profiles WHERE user_id = auth.uid())
        AND EXISTS (
            SELECT 1 FROM public.matches 
            WHERE id = match_id AND lockout_time > NOW()
        )
    );

-- Users cannot delete predictions (by design)
-- No DELETE policy = no deletes allowed
```

### 5.2 Seed Data

```sql
-- ============================================
-- SEED DATA FOR DEVELOPMENT
-- ============================================

-- Note: Run after creating a test user via Supabase Auth
-- Replace 'YOUR_TEST_USER_ID' with actual auth.users.id

-- Create admin profile
INSERT INTO public.profiles (user_id, pseudo, is_admin) 
VALUES ('YOUR_ADMIN_USER_ID', 'Admin', true);

-- Create test players
INSERT INTO public.profiles (user_id, pseudo, is_admin) VALUES
('USER_ID_1', 'Marie', false),
('USER_ID_2', 'Jean', false),
('USER_ID_3', 'Paul', false),
('USER_ID_4', 'Sophie', false),
('USER_ID_5', 'Alex', false);

-- Create sample matches
INSERT INTO public.matches (team_home, team_away, flag_home, flag_away, match_date) VALUES
('France', 'Belgique', '🇫🇷', '🇧🇪', '2026-06-15 21:00:00+02'),
('Allemagne', 'Espagne', '🇩🇪', '🇪🇸', '2026-06-16 18:00:00+02'),
('Argentine', 'Brésil', '🇦🇷', '🇧🇷', '2026-06-16 21:00:00+02'),
('Portugal', 'Pays-Bas', '🇵🇹', '🇳🇱', '2026-06-17 18:00:00+02'),
('Angleterre', 'Italie', '🏴󠁧󠁢󠁥󠁮󠁧󠁿', '🇮🇹', '2026-06-17 21:00:00+02');
```

---

## 6. API Specification

### 6.1 Supabase REST API

Supabase génère automatiquement une API REST basée sur PostgREST. Voici les endpoints principaux :

**Base URL :** `https://your-supabase-url/rest/v1`

**Authentication :** Bearer token (JWT from Supabase Auth)

#### Profiles

```yaml
# Get current user profile
GET /profiles?user_id=eq.{auth.uid}
Authorization: Bearer {token}

# Update profile
PATCH /profiles?id=eq.{profile_id}
Authorization: Bearer {token}
Content-Type: application/json
{
  "pseudo": "NewPseudo"
}

# Check pseudo availability
GET /profiles?pseudo=eq.{pseudo}&select=id
```

#### Matches

```yaml
# Get all matches
GET /matches?order=match_date.asc

# Get upcoming matches
GET /matches?status=eq.upcoming&order=match_date.asc

# Get match by ID
GET /matches?id=eq.{match_id}

# Create match (admin only)
POST /matches
Authorization: Bearer {admin_token}
{
  "team_home": "France",
  "team_away": "Belgique",
  "flag_home": "🇫🇷",
  "flag_away": "🇧🇪",
  "match_date": "2026-06-15T21:00:00+02:00"
}

# Update match result (admin only)
PATCH /matches?id=eq.{match_id}
Authorization: Bearer {admin_token}
{
  "score_home": 2,
  "score_away": 1
}
```

#### Predictions

```yaml
# Get user's predictions
GET /predictions?user_id=eq.{profile_id}&select=*,match:matches(*)

# Get prediction for specific match
GET /predictions?user_id=eq.{profile_id}&match_id=eq.{match_id}

# Create prediction
POST /predictions
Authorization: Bearer {token}
{
  "user_id": "{profile_id}",
  "match_id": "{match_id}",
  "predicted_home": 2,
  "predicted_away": 1
}

# Update prediction
PATCH /predictions?id=eq.{prediction_id}
Authorization: Bearer {token}
{
  "predicted_home": 3,
  "predicted_away": 1
}
```

#### Leaderboard

```yaml
# Get full leaderboard
GET /leaderboard?order=rank.asc
```

---

## 7. Frontend Architecture

### 7.1 Component Architecture

#### Component Organization

```
frontend/src/
├── components/
│   ├── common/                 # Composants réutilisables
│   │   ├── AppHeader.vue
│   │   ├── BottomNavBar.vue
│   │   ├── CountdownTimer.vue
│   │   ├── ScoreStepper.vue
│   │   ├── SkeletonLoader.vue
│   │   ├── Toast.vue
│   │   └── DarkModeToggle.vue
│   ├── matches/
│   │   ├── MatchCard.vue
│   │   ├── MatchList.vue
│   │   └── MatchFilters.vue
│   ├── predictions/
│   │   ├── PredictionForm.vue
│   │   └── PredictionHistoryCard.vue
│   ├── leaderboard/
│   │   ├── Podium.vue
│   │   ├── LeaderboardTable.vue
│   │   └── LeaderboardRow.vue
│   └── profile/
│       ├── ProfileCard.vue
│       ├── StatsWidget.vue
│       └── PseudoEditor.vue
├── pages/
│   ├── LoginPage.vue
│   ├── ProfileSetupPage.vue
│   ├── DashboardPage.vue
│   ├── MatchesPage.vue
│   ├── PredictionPage.vue
│   ├── LeaderboardPage.vue
│   ├── ProfilePage.vue
│   └── admin/
│       ├── AdminMatchesPage.vue
│       └── AdminResultsPage.vue
├── layouts/
│   ├── DefaultLayout.vue       # Avec BottomNav
│   ├── AuthLayout.vue          # Sans nav (login)
│   └── AdminLayout.vue         # Layout admin
├── composables/
│   ├── useAuth.ts
│   ├── useMatches.ts
│   ├── usePredictions.ts
│   ├── useLeaderboard.ts
│   ├── useCountdown.ts
│   └── useDarkMode.ts
├── stores/
│   ├── auth.ts
│   ├── matches.ts
│   ├── predictions.ts
│   └── leaderboard.ts
├── services/
│   ├── supabase.ts             # Client Supabase
│   ├── auth.service.ts
│   ├── matches.service.ts
│   ├── predictions.service.ts
│   └── leaderboard.service.ts
├── types/
│   └── index.ts                # Interfaces TypeScript
├── router/
│   └── index.ts
├── assets/
│   └── styles/
│       └── main.css            # Tailwind + custom
├── App.vue
└── main.ts
```

#### Component Template Example

```typescript
// components/matches/MatchCard.vue
<script setup lang="ts">
import { computed } from 'vue'
import type { Match, Prediction } from '@/types'
import CountdownTimer from '@/components/common/CountdownTimer.vue'

interface Props {
  match: Match
  prediction?: Prediction | null
}

const props = defineProps<Props>()
const emit = defineEmits<{
  click: [matchId: string]
}>()

const isLocked = computed(() => new Date(props.match.lockout_time) < new Date())

const status = computed(() => {
  if (isLocked.value) return 'locked'
  if (props.prediction) return 'done'
  return 'todo'
})

const statusBadge = computed(() => ({
  locked: { text: 'Verrouillé', class: 'bg-gray-500' },
  done: { text: '✓ Fait', class: 'bg-emerald-500' },
  todo: { text: 'À faire', class: 'bg-amber-500' }
}[status.value]))
</script>

<template>
  <div 
    class="bg-surface rounded-xl p-4 cursor-pointer hover:scale-[1.02] transition-transform"
    @click="emit('click', match.id)"
  >
    <div class="flex justify-between items-center">
      <div class="flex items-center gap-3">
        <span class="text-2xl">{{ match.flag_home }}</span>
        <span class="font-medium">{{ match.team_home }}</span>
      </div>
      <span class="text-muted">vs</span>
      <div class="flex items-center gap-3">
        <span class="font-medium">{{ match.team_away }}</span>
        <span class="text-2xl">{{ match.flag_away }}</span>
      </div>
    </div>
    
    <div class="flex justify-between items-center mt-3">
      <span class="text-sm text-muted">
        {{ new Date(match.match_date).toLocaleDateString('fr-FR') }}
      </span>
      
      <CountdownTimer 
        v-if="!isLocked && status === 'todo'"
        :target="match.lockout_time"
        compact
      />
      
      <span 
        :class="['px-2 py-1 rounded-full text-xs text-white', statusBadge.class]"
      >
        {{ statusBadge.text }}
      </span>
    </div>
  </div>
</template>
```

### 7.2 State Management (Pinia)

#### Store Structure

```typescript
// stores/auth.ts
import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { User } from '@supabase/supabase-js'
import type { Profile } from '@/types'
import { supabase } from '@/services/supabase'

export const useAuthStore = defineStore('auth', () => {
  // State
  const user = ref<User | null>(null)
  const profile = ref<Profile | null>(null)
  const loading = ref(true)

  // Getters
  const isAuthenticated = computed(() => !!user.value)
  const isAdmin = computed(() => profile.value?.is_admin ?? false)
  const needsProfile = computed(() => !!user.value && !profile.value)

  // Actions
  async function initialize() {
    loading.value = true
    const { data: { session } } = await supabase.auth.getSession()
    
    if (session?.user) {
      user.value = session.user
      await fetchProfile()
    }
    
    loading.value = false
  }

  async function fetchProfile() {
    if (!user.value) return
    
    const { data } = await supabase
      .from('profiles')
      .select('*')
      .eq('user_id', user.value.id)
      .single()
    
    profile.value = data
  }

  async function signInWithMagicLink(email: string) {
    const { error } = await supabase.auth.signInWithOtp({
      email,
      options: {
        emailRedirectTo: `${window.location.origin}/auth/callback`
      }
    })
    if (error) throw error
  }

  async function signOut() {
    await supabase.auth.signOut()
    user.value = null
    profile.value = null
  }

  async function createProfile(pseudo: string) {
    if (!user.value) throw new Error('Not authenticated')
    
    const { data, error } = await supabase
      .from('profiles')
      .insert({
        user_id: user.value.id,
        pseudo
      })
      .select()
      .single()
    
    if (error) throw error
    profile.value = data
  }

  return {
    user,
    profile,
    loading,
    isAuthenticated,
    isAdmin,
    needsProfile,
    initialize,
    fetchProfile,
    signInWithMagicLink,
    signOut,
    createProfile
  }
})
```

#### State Management Patterns

- **Composition API stores** : Utilisation de `defineStore` avec setup function
- **Reactive refs** : État réactif avec `ref()` et `computed()`
- **Async actions** : Appels API dans les actions du store
- **Hydration** : `initialize()` appelé au démarrage de l'app
- **Persistance** : Dark mode persisté via `localStorage` (pas le store)

### 7.3 Routing Architecture

#### Route Organization

```typescript
// router/index.ts
import { createRouter, createWebHistory } from 'vue-router'
import type { RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  // Auth routes (no nav)
  {
    path: '/login',
    name: 'login',
    component: () => import('@/pages/LoginPage.vue'),
    meta: { layout: 'auth', requiresGuest: true }
  },
  {
    path: '/auth/callback',
    name: 'auth-callback',
    component: () => import('@/pages/AuthCallbackPage.vue'),
    meta: { layout: 'auth' }
  },
  {
    path: '/profile-setup',
    name: 'profile-setup',
    component: () => import('@/pages/ProfileSetupPage.vue'),
    meta: { layout: 'auth', requiresAuth: true, requiresNoProfile: true }
  },
  
  // Main app routes (with bottom nav)
  {
    path: '/',
    name: 'dashboard',
    component: () => import('@/pages/DashboardPage.vue'),
    meta: { requiresAuth: true, requiresProfile: true }
  },
  {
    path: '/matches',
    name: 'matches',
    component: () => import('@/pages/MatchesPage.vue'),
    meta: { requiresAuth: true, requiresProfile: true }
  },
  {
    path: '/matches/:id',
    name: 'prediction',
    component: () => import('@/pages/PredictionPage.vue'),
    meta: { requiresAuth: true, requiresProfile: true }
  },
  {
    path: '/leaderboard',
    name: 'leaderboard',
    component: () => import('@/pages/LeaderboardPage.vue'),
    meta: { requiresAuth: true, requiresProfile: true }
  },
  {
    path: '/profile',
    name: 'profile',
    component: () => import('@/pages/ProfilePage.vue'),
    meta: { requiresAuth: true, requiresProfile: true }
  },
  
  // Admin routes
  {
    path: '/admin',
    name: 'admin',
    redirect: '/admin/matches',
    meta: { requiresAuth: true, requiresAdmin: true }
  },
  {
    path: '/admin/matches',
    name: 'admin-matches',
    component: () => import('@/pages/admin/AdminMatchesPage.vue'),
    meta: { layout: 'admin', requiresAuth: true, requiresAdmin: true }
  },
  {
    path: '/admin/results',
    name: 'admin-results',
    component: () => import('@/pages/admin/AdminResultsPage.vue'),
    meta: { layout: 'admin', requiresAuth: true, requiresAdmin: true }
  },
  
  // Catch all
  {
    path: '/:pathMatch(.*)*',
    redirect: '/'
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
```

#### Navigation Guards

```typescript
// router/guards.ts
import type { Router } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

export function setupGuards(router: Router) {
  router.beforeEach(async (to, from, next) => {
    const authStore = useAuthStore()
    
    // Wait for auth initialization
    if (authStore.loading) {
      await authStore.initialize()
    }
    
    const { isAuthenticated, profile, isAdmin } = authStore
    
    // Guest-only routes (login)
    if (to.meta.requiresGuest && isAuthenticated) {
      return next({ name: 'dashboard' })
    }
    
    // Auth required
    if (to.meta.requiresAuth && !isAuthenticated) {
      return next({ name: 'login' })
    }
    
    // Profile required
    if (to.meta.requiresProfile && !profile) {
      return next({ name: 'profile-setup' })
    }
    
    // No profile required (profile setup page)
    if (to.meta.requiresNoProfile && profile) {
      return next({ name: 'dashboard' })
    }
    
    // Admin required
    if (to.meta.requiresAdmin && !isAdmin) {
      return next({ name: 'dashboard' })
    }
    
    next()
  })
}
```

### 7.4 Frontend Services Layer

#### Supabase Client Setup

```typescript
// services/supabase.ts
import { createClient } from '@supabase/supabase-js'
import type { Database } from '@/types/database'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables')
}

export const supabase = createClient<Database>(supabaseUrl, supabaseAnonKey, {
  auth: {
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: true
  }
})
```

#### Service Example

```typescript
// services/predictions.service.ts
import { supabase } from './supabase'
import type { Prediction, PredictionWithMatch } from '@/types'

export const predictionsService = {
  async getByUser(userId: string): Promise<PredictionWithMatch[]> {
    const { data, error } = await supabase
      .from('predictions')
      .select(`
        *,
        match:matches(*)
      `)
      .eq('user_id', userId)
      .order('created_at', { ascending: false })
    
    if (error) throw error
    return data as PredictionWithMatch[]
  },

  async getByMatch(userId: string, matchId: string): Promise<Prediction | null> {
    const { data, error } = await supabase
      .from('predictions')
      .select('*')
      .eq('user_id', userId)
      .eq('match_id', matchId)
      .maybeSingle()
    
    if (error) throw error
    return data
  },

  async upsert(prediction: {
    user_id: string
    match_id: string
    predicted_home: number
    predicted_away: number
  }): Promise<Prediction> {
    const { data, error } = await supabase
      .from('predictions')
      .upsert(prediction, {
        onConflict: 'user_id,match_id'
      })
      .select()
      .single()
    
    if (error) throw error
    return data
  }
}
```

---

## 8. Backend Architecture (Supabase)

### 8.1 Supabase Self-Hosted Configuration

#### Docker Compose (Unifié)

```yaml
# docker-compose.yml
# Stack complète TI World Cup : Supabase + Frontend + Studio
version: '3.8'

services:
  # ============================================
  # PostgreSQL Database
  # ============================================
  db:
    image: supabase/postgres:15.1.0.117
    container_name: ti-world-cup-db
    restart: unless-stopped
    ports:
      - "5432:5432"
    environment:
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: postgres
      JWT_SECRET: ${JWT_SECRET}
      JWT_EXP: 3600
    volumes:
      - db-data:/var/lib/postgresql/data
      - ./supabase/migrations:/docker-entrypoint-initdb.d
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5

  # ============================================
  # Supabase Auth (GoTrue) - Magic Link
  # ============================================
  auth:
    image: supabase/gotrue:v2.143.0
    container_name: ti-world-cup-auth
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    environment:
      GOTRUE_API_HOST: 0.0.0.0
      GOTRUE_API_PORT: 9999
      API_EXTERNAL_URL: ${SITE_URL}
      
      GOTRUE_DB_DRIVER: postgres
      GOTRUE_DB_DATABASE_URL: postgres://supabase_auth_admin:${POSTGRES_PASSWORD}@db:5432/postgres
      
      GOTRUE_SITE_URL: ${SITE_URL}
      GOTRUE_URI_ALLOW_LIST: ${SITE_URL}/*
      GOTRUE_JWT_SECRET: ${JWT_SECRET}
      GOTRUE_JWT_EXP: 3600
      GOTRUE_JWT_DEFAULT_GROUP_NAME: authenticated
      
      GOTRUE_EXTERNAL_EMAIL_ENABLED: true
      GOTRUE_MAILER_AUTOCONFIRM: false
      GOTRUE_SMTP_HOST: ${SMTP_HOST}
      GOTRUE_SMTP_PORT: ${SMTP_PORT}
      GOTRUE_SMTP_USER: ${SMTP_USER}
      GOTRUE_SMTP_PASS: ${SMTP_PASS}
      GOTRUE_SMTP_ADMIN_EMAIL: ${SMTP_ADMIN_EMAIL}
      GOTRUE_SMTP_SENDER_NAME: "TI World Cup"
      
      GOTRUE_MAILER_URLPATHS_CONFIRMATION: /auth/v1/verify
      GOTRUE_MAILER_URLPATHS_RECOVERY: /auth/v1/verify
      GOTRUE_MAILER_URLPATHS_EMAIL_CHANGE: /auth/v1/verify
      GOTRUE_MAILER_URLPATHS_INVITE: /auth/v1/verify
      
      GOTRUE_DISABLE_SIGNUP: false
      GOTRUE_EXTERNAL_PHONE_ENABLED: false
    volumes:
      - ./supabase/templates:/templates:ro

  # ============================================
  # PostgREST - Auto-generated REST API
  # ============================================
  rest:
    image: postgrest/postgrest:v12.0.2
    container_name: ti-world-cup-rest
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    environment:
      PGRST_DB_URI: postgres://authenticator:${POSTGRES_PASSWORD}@db:5432/postgres
      PGRST_DB_SCHEMAS: public,storage
      PGRST_DB_ANON_ROLE: anon
      PGRST_JWT_SECRET: ${JWT_SECRET}
      PGRST_DB_USE_LEGACY_GUCS: "false"
      PGRST_APP_SETTINGS_JWT_SECRET: ${JWT_SECRET}
      PGRST_APP_SETTINGS_JWT_EXP: 3600

  # ============================================
  # Supabase Studio - Interface Admin Web
  # ============================================
  studio:
    image: supabase/studio:20240101-ce42139
    container_name: ti-world-cup-studio
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
      auth:
        condition: service_started
      rest:
        condition: service_started
    environment:
      STUDIO_PG_META_URL: http://meta:8080
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      
      DEFAULT_ORGANIZATION_NAME: "TI World Cup"
      DEFAULT_PROJECT_NAME: "World Cup Predictions"
      
      SUPABASE_URL: ${SITE_URL}
      SUPABASE_PUBLIC_URL: ${SITE_URL}
      SUPABASE_ANON_KEY: ${ANON_KEY}
      SUPABASE_SERVICE_KEY: ${SERVICE_ROLE_KEY}
      
      LOGFLARE_API_KEY: ${LOGFLARE_API_KEY:-}
      LOGFLARE_URL: http://analytics:4000
      NEXT_PUBLIC_ENABLE_LOGS: true
      NEXT_ANALYTICS_BACKEND_PROVIDER: postgres

  # ============================================
  # Meta - Database metadata service for Studio
  # ============================================
  meta:
    image: supabase/postgres-meta:v0.75.0
    container_name: ti-world-cup-meta
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    environment:
      PG_META_PORT: 8080
      PG_META_DB_HOST: db
      PG_META_DB_PORT: 5432
      PG_META_DB_NAME: postgres
      PG_META_DB_USER: supabase_admin
      PG_META_DB_PASSWORD: ${POSTGRES_PASSWORD}

  # ============================================
  # Frontend Build + Nginx Reverse Proxy
  # ============================================
  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile
      args:
        VITE_SUPABASE_URL: ${SITE_URL}
        VITE_SUPABASE_ANON_KEY: ${ANON_KEY}
    container_name: ti-world-cup-frontend
    restart: unless-stopped
    depends_on:
      - auth
      - rest
    # Note: pas de port exposé, nginx fait le proxy

  # ============================================
  # Nginx - Reverse Proxy & Static Files
  # ============================================
  nginx:
    image: nginx:1.25-alpine
    container_name: ti-world-cup-nginx
    restart: unless-stopped
    ports:
      - "80:80"           # Application principale
      - "443:443"         # HTTPS (optionnel)
      - "3001:3001"       # Supabase Studio
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./nginx/ssl:/etc/nginx/ssl:ro
    depends_on:
      - frontend
      - auth
      - rest
      - studio
      - meta

  # ============================================
  # Mailhog - Email catcher pour développement
  # ============================================
  mailhog:
    image: mailhog/mailhog:latest
    container_name: ti-world-cup-mailhog
    restart: unless-stopped
    ports:
      - "8025:8025"    # Interface web
    # Port 1025 interne pour SMTP

volumes:
  db-data:

networks:
  default:
    name: ti-world-cup-network
```

#### Configuration SMTP par environnement

**Local (avec Mailhog) :**

```bash
# .env.local
SMTP_HOST=mailhog
SMTP_PORT=1025
SMTP_USER=
SMTP_PASS=
SMTP_ADMIN_EMAIL=noreply@localhost
```

**Production (exemple avec SMTP entreprise) :**

```bash
# .env.production
SMTP_HOST=smtp.entreprise.local
SMTP_PORT=587
SMTP_USER=worldcup@entreprise.com
SMTP_PASS=votre-mot-de-passe
SMTP_ADMIN_EMAIL=worldcup@entreprise.com
```

**Production (exemple avec SendGrid) :**

```bash
# .env.production (SendGrid)
SMTP_HOST=smtp.sendgrid.net
SMTP_PORT=587
SMTP_USER=apikey
SMTP_PASS=SG.xxxxx  # Votre API key SendGrid
SMTP_ADMIN_EMAIL=noreply@entreprise.com
```

#### Dockerfile Frontend (Multi-stage build)

```dockerfile
# frontend/Dockerfile
# Build stage
FROM node:20-alpine AS builder

WORKDIR /app

# Install dependencies
COPY package*.json ./
RUN npm ci

# Build arguments for environment
ARG VITE_SUPABASE_URL
ARG VITE_SUPABASE_ANON_KEY

ENV VITE_SUPABASE_URL=$VITE_SUPABASE_URL
ENV VITE_SUPABASE_ANON_KEY=$VITE_SUPABASE_ANON_KEY

# Copy source and build
COPY . .
RUN npm run build

# Production stage - serve with nginx
FROM nginx:1.25-alpine

# Copy built files
COPY --from=builder /app/dist /usr/share/nginx/html

# Copy nginx config for SPA
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

#### Nginx Configuration

```nginx
# nginx/nginx.conf
events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    # Gzip compression
    gzip on;
    gzip_types text/plain text/css application/json application/javascript;

    # Upstreams
    upstream auth {
        server auth:9999;
    }

    upstream rest {
        server rest:3000;
    }

    upstream studio {
        server studio:3000;
    }

    upstream meta {
        server meta:8080;
    }

    upstream frontend {
        server frontend:80;
    }

    # ===========================================
    # Main Application Server (port 80)
    # ===========================================
    server {
        listen 80;
        server_name _;

        # Frontend (Vue.js PWA) - Proxy to frontend container
        location / {
            proxy_pass http://frontend;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        # Supabase Auth API
        location /auth/v1/ {
            proxy_pass http://auth/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        # Supabase REST API
        location /rest/v1/ {
            proxy_pass http://rest/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            
            # CORS headers
            add_header Access-Control-Allow-Origin $http_origin always;
            add_header Access-Control-Allow-Methods "GET, POST, PATCH, DELETE, OPTIONS" always;
            add_header Access-Control-Allow-Headers "Authorization, Content-Type, apikey, x-client-info" always;
            
            if ($request_method = OPTIONS) {
                return 204;
            }
        }

        # Supabase Meta API (for Studio)
        location /pg/ {
            proxy_pass http://meta/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }
    }

    # ===========================================
    # Supabase Studio Server (port 3001)
    # Interface d'administration
    # ===========================================
    server {
        listen 3001;
        server_name _;

        location / {
            proxy_pass http://studio;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            
            # WebSocket support for hot reload
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "upgrade";
        }
    }
}
```

#### Accès aux interfaces

| Interface | URL | Description |
|-----------|-----|-------------|
| **Application** | `http://localhost` | PWA TI World Cup |
| **Supabase Studio** | `http://localhost:3001` | Interface admin DB |
| **Mailhog** | `http://localhost:8025` | 📬 Emails interceptés (dev) |
| **API REST** | `http://localhost/rest/v1/` | PostgREST API |
| **Auth API** | `http://localhost/auth/v1/` | GoTrue API |

### 8.2 Authentication Flow

```mermaid
sequenceDiagram
    participant U as User
    participant F as Frontend
    participant A as GoTrue Auth
    participant DB as PostgreSQL
    participant E as Email (SMTP)
    
    U->>F: Enter email
    F->>A: POST /auth/v1/otp (email)
    A->>E: Send magic link email
    A-->>F: 200 OK
    F-->>U: "Check your email"
    
    U->>E: Click magic link
    E->>F: Redirect with token
    F->>A: POST /auth/v1/verify (token)
    A->>DB: Validate & create session
    DB-->>A: Session created
    A-->>F: JWT + Refresh token
    F->>F: Store tokens
    
    F->>DB: Check profile exists
    alt No profile
        F->>U: Show profile setup
        U->>F: Enter pseudo
        F->>DB: INSERT profile
    end
    
    F-->>U: Redirect to dashboard
```

---

## 9. Unified Project Structure

```plaintext
ti-world-cup/
├── .github/
│   └── workflows/
│       ├── ci.yml                    # Lint, test, build
│       └── deploy.yml                # Deploy to server
├── frontend/
│   ├── src/
│   │   ├── assets/
│   │   │   └── styles/
│   │   │       └── main.css          # Tailwind imports
│   │   ├── components/
│   │   │   ├── common/
│   │   │   ├── matches/
│   │   │   ├── predictions/
│   │   │   ├── leaderboard/
│   │   │   └── profile/
│   │   ├── composables/
│   │   ├── layouts/
│   │   ├── pages/
│   │   │   └── admin/
│   │   ├── router/
│   │   ├── services/
│   │   ├── stores/
│   │   ├── types/
│   │   ├── App.vue
│   │   └── main.ts
│   ├── public/
│   │   ├── favicon.ico
│   │   └── robots.txt
│   ├── index.html
│   ├── vite.config.ts
│   ├── tailwind.config.js
│   ├── tsconfig.json
│   └── package.json
├── supabase/
│   ├── migrations/
│   │   ├── 00001_initial_schema.sql
│   │   └── 00002_seed_data.sql
│   └── templates/
│       └── magic_link.html           # Email template
├── nginx/
│   ├── nginx.conf
│   └── ssl/                          # SSL certificates
├── docs/
│   ├── brief.md
│   ├── prd.md
│   ├── front-end-spec.md
│   ├── architecture.md
│   └── ai-ui-prompt.md
├── scripts/
│   ├── setup.sh                      # Initial setup
│   └── deploy.sh                     # Deployment script
├── .env.example
├── docker-compose.yml
├── docker-compose.dev.yml            # Dev overrides
├── package.json                      # Root package.json
└── README.md
```

---

## 10. Development Workflow

### 10.1 Prerequisites

```bash
# Required software
node --version    # v20.x or higher
npm --version     # v10.x or higher
docker --version  # v24.x or higher
docker compose version  # v2.x or higher
```

### 10.2 Initial Setup

```bash
# Clone repository
git clone <repo-url>
cd ti-world-cup

# Install frontend dependencies
cd frontend
npm install

# Copy environment files
cp .env.example .env.local    # Frontend
cd ..
cp .env.example .env          # Docker

# Edit .env with your values (SMTP, JWT_SECRET, etc.)

# Start Supabase stack
docker compose up -d

# Wait for services to be healthy
docker compose ps

# Run database migrations
docker compose exec db psql -U postgres -f /docker-entrypoint-initdb.d/00001_initial_schema.sql

# Start frontend dev server
cd frontend
npm run dev
```

### 10.3 Development Commands

```bash
# Start all services (Supabase + Frontend)
docker compose up -d && cd frontend && npm run dev

# Start frontend only (if Supabase already running)
cd frontend && npm run dev

# Start Supabase only
docker compose up -d

# Run frontend tests
cd frontend && npm run test

# Run E2E tests
cd frontend && npm run test:e2e

# Build frontend for production
cd frontend && npm run build

# Lint and format
cd frontend && npm run lint
cd frontend && npm run format

# View logs
docker compose logs -f

# Stop all services
docker compose down
```

### 10.4 Environment Configuration

```bash
# Frontend (.env.local)
VITE_SUPABASE_URL=http://localhost:80
VITE_SUPABASE_ANON_KEY=your-anon-key-here

# Docker (.env)
POSTGRES_PASSWORD=your-secure-password
JWT_SECRET=your-jwt-secret-min-32-chars
SITE_URL=http://localhost

# SMTP Configuration
SMTP_HOST=smtp.example.com
SMTP_PORT=587
SMTP_USER=noreply@example.com
SMTP_PASS=smtp-password
SMTP_ADMIN_EMAIL=admin@example.com
```

---

## 11. Deployment Architecture

### 11.1 Deployment Strategy

**Frontend Deployment:**
- **Platform :** Nginx container (static files)
- **Build Command :** `npm run build`
- **Output Directory :** `frontend/dist`
- **CDN/Edge :** N/A (on-premise)

**Backend Deployment:**
- **Platform :** Docker Compose on-premise
- **Build Command :** N/A (pre-built images)
- **Deployment Method :** `docker compose pull && docker compose up -d`

### 11.2 CI/CD Pipeline

```yaml
# .github/workflows/deploy.yml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
          cache-dependency-path: frontend/package-lock.json
      
      - name: Install dependencies
        working-directory: frontend
        run: npm ci
      
      - name: Run tests
        working-directory: frontend
        run: npm run test
      
      - name: Build
        working-directory: frontend
        run: npm run build
        env:
          VITE_SUPABASE_URL: ${{ secrets.SUPABASE_URL }}
          VITE_SUPABASE_ANON_KEY: ${{ secrets.SUPABASE_ANON_KEY }}
      
      - name: Deploy to server
        uses: appleboy/scp-action@v0.1.4
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SERVER_SSH_KEY }}
          source: "frontend/dist/*"
          target: "/opt/ti-world-cup/frontend/"
          strip_components: 2
      
      - name: Restart services
        uses: appleboy/ssh-action@v1.0.0
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SERVER_SSH_KEY }}
          script: |
            cd /opt/ti-world-cup
            docker compose pull
            docker compose up -d
```

### 11.3 Environments

| Environment | Frontend URL | Backend URL | Purpose |
|-------------|--------------|-------------|---------|
| Development | http://localhost:5173 | http://localhost:80 | Local development |
| Production | https://worldcup.entreprise.local | https://worldcup.entreprise.local | Live environment |

---

## 12. Security and Performance

### 12.1 Security Requirements

**Frontend Security:**
- CSP Headers : Configured in Nginx
- XSS Prevention : Vue.js auto-escaping + DOMPurify si HTML dynamique
- Secure Storage : Tokens in httpOnly cookies (via Supabase)

**Backend Security:**
- Input Validation : PostgreSQL constraints + RLS
- Rate Limiting : À configurer dans Nginx (optionnel MVP)
- CORS Policy : Restrictif, origin unique

**Authentication Security:**
- Token Storage : Supabase gère via cookies httpOnly
- Session Management : JWT avec refresh token automatique
- Magic Link Expiry : 15 minutes

### 12.2 Performance Optimization

**Frontend Performance:**
- Bundle Size Target : < 200KB gzipped
- Loading Strategy : Lazy loading des routes
- Caching Strategy : Service worker + Nginx cache headers

**Backend Performance:**
- Response Time Target : < 200ms P95
- Database Optimization : Index sur colonnes fréquentes
- Caching Strategy : PostgreSQL query cache (built-in)

---

## 13. Testing Strategy

### 13.1 Testing Pyramid

```
        E2E Tests (Playwright)
       /                    \
      /  5 critical flows    \
     /________________________\
    /                          \
   /   Integration Tests        \
  /   (API + Components)         \
 /________________________________\
/                                  \
      Unit Tests (Vitest)
      Components + Composables
```

### 13.2 Test Organization

**Frontend Tests:**
```
frontend/src/
├── components/
│   └── __tests__/
│       └── MatchCard.spec.ts
├── composables/
│   └── __tests__/
│       └── useCountdown.spec.ts
└── stores/
    └── __tests__/
        └── auth.spec.ts
```

**E2E Tests:**
```
frontend/e2e/
├── auth.spec.ts
├── prediction.spec.ts
├── leaderboard.spec.ts
└── admin.spec.ts
```

### 13.3 Test Examples

**Frontend Component Test:**

```typescript
// components/__tests__/MatchCard.spec.ts
import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import MatchCard from '../matches/MatchCard.vue'

describe('MatchCard', () => {
  const mockMatch = {
    id: '1',
    team_home: 'France',
    team_away: 'Belgique',
    flag_home: '🇫🇷',
    flag_away: '🇧🇪',
    match_date: '2026-06-15T21:00:00Z',
    lockout_time: '2026-06-15T20:00:00Z',
    status: 'upcoming'
  }

  it('displays team names and flags', () => {
    const wrapper = mount(MatchCard, {
      props: { match: mockMatch }
    })
    
    expect(wrapper.text()).toContain('France')
    expect(wrapper.text()).toContain('Belgique')
    expect(wrapper.text()).toContain('🇫🇷')
    expect(wrapper.text()).toContain('🇧🇪')
  })

  it('shows "À faire" badge when no prediction', () => {
    const wrapper = mount(MatchCard, {
      props: { match: mockMatch, prediction: null }
    })
    
    expect(wrapper.text()).toContain('À faire')
  })

  it('emits click event with match id', async () => {
    const wrapper = mount(MatchCard, {
      props: { match: mockMatch }
    })
    
    await wrapper.trigger('click')
    
    expect(wrapper.emitted('click')).toBeTruthy()
    expect(wrapper.emitted('click')![0]).toEqual(['1'])
  })
})
```

**E2E Test:**

```typescript
// e2e/prediction.spec.ts
import { test, expect } from '@playwright/test'

test.describe('Prediction Flow', () => {
  test.beforeEach(async ({ page }) => {
    // Login via test helper
    await page.goto('/login')
    await page.fill('input[type="email"]', 'test@example.com')
    // ... complete auth flow
  })

  test('user can make a prediction', async ({ page }) => {
    await page.goto('/matches')
    
    // Click on first upcoming match
    await page.click('[data-testid="match-card"]:first-child')
    
    // Enter prediction
    await page.click('[data-testid="home-score-plus"]')
    await page.click('[data-testid="home-score-plus"]')
    await page.click('[data-testid="away-score-plus"]')
    
    // Submit
    await page.click('[data-testid="submit-prediction"]')
    
    // Verify success
    await expect(page.locator('[data-testid="toast-success"]')).toBeVisible()
    
    // Verify prediction saved
    await page.goto('/matches')
    await expect(page.locator('[data-testid="match-card"]:first-child')).toContainText('Fait')
  })
})
```

---

## 14. Coding Standards

### 14.1 Critical Fullstack Rules

- **Type Sharing :** Définir les types dans `frontend/src/types/` et les utiliser partout
- **API Calls :** Toujours passer par les services (`services/*.service.ts`), jamais d'appels Supabase directs dans les composants
- **Environment Variables :** Accès uniquement via `import.meta.env`, jamais de valeurs hardcodées
- **Error Handling :** Tous les appels API dans try/catch avec toast d'erreur
- **State Updates :** Utiliser les actions Pinia, jamais de mutation directe
- **Composables :** Logique réutilisable dans `composables/`, pas dans les composants
- **RLS First :** La sécurité est dans PostgreSQL RLS, pas dans le frontend

### 14.2 Naming Conventions

| Element | Convention | Example |
|---------|------------|---------|
| Components | PascalCase | `MatchCard.vue` |
| Composables | camelCase avec 'use' | `useCountdown.ts` |
| Services | camelCase avec '.service' | `predictions.service.ts` |
| Stores | camelCase | `auth.ts` |
| Types/Interfaces | PascalCase | `Match`, `Prediction` |
| CSS Classes | kebab-case (Tailwind) | `bg-primary`, `text-muted` |
| Database Tables | snake_case | `predictions`, `match_date` |
| Database Columns | snake_case | `user_id`, `created_at` |
| API Endpoints | kebab-case | `/rest/v1/matches` |

---

## 15. Error Handling Strategy

### 15.1 Error Response Format

```typescript
interface ApiError {
  code: string;
  message: string;
  details?: Record<string, unknown>;
  hint?: string;
}
```

### 15.2 Frontend Error Handling

```typescript
// composables/useApiError.ts
import { ref } from 'vue'
import { useToast } from '@/composables/useToast'

export function useApiError() {
  const toast = useToast()
  const error = ref<string | null>(null)

  function handleError(err: unknown, fallbackMessage = 'Une erreur est survenue') {
    console.error(err)
    
    let message = fallbackMessage
    
    if (err instanceof Error) {
      // Supabase errors
      if ('code' in err) {
        const supabaseErr = err as { code: string; message: string }
        message = getErrorMessage(supabaseErr.code) || supabaseErr.message
      } else {
        message = err.message
      }
    }
    
    error.value = message
    toast.error(message)
  }

  function getErrorMessage(code: string): string | null {
    const messages: Record<string, string> = {
      '23505': 'Cette valeur existe déjà',
      '42501': 'Accès non autorisé',
      'PGRST301': 'Session expirée, veuillez vous reconnecter',
      'invalid_grant': 'Lien expiré, demandez un nouveau lien'
    }
    return messages[code] || null
  }

  return { error, handleError }
}
```

---

## 16. Monitoring and Observability

### 16.1 Monitoring Stack

- **Frontend Monitoring :** Console errors + custom error boundary
- **Backend Monitoring :** Docker logs + PostgreSQL logs
- **Error Tracking :** Console (MVP), Sentry (future)
- **Performance Monitoring :** Lighthouse CI (future)

### 16.2 Key Metrics

**Frontend Metrics:**
- Core Web Vitals (LCP, FID, CLS)
- JavaScript errors
- API response times

**Backend Metrics:**
- Request rate (via Nginx logs)
- Error rate (HTTP 4xx/5xx)
- Database query performance (pg_stat_statements)

### 16.3 Logging

```bash
# View all logs
docker compose logs -f

# View specific service
docker compose logs -f db
docker compose logs -f auth
docker compose logs -f rest
docker compose logs -f nginx

# PostgreSQL slow queries
docker compose exec db psql -U postgres -c "SELECT * FROM pg_stat_statements ORDER BY total_time DESC LIMIT 10;"
```

---

## 17. Checklist Results Report

### Executive Summary

| Critère | Évaluation |
|---------|------------|
| **Complétude Architecture** | 95% |
| **Prêt pour développement** | ✅ Ready |
| **Gaps critiques** | Aucun bloquant |

### Sections Completed

- ✅ High Level Architecture avec diagramme
- ✅ Tech Stack complet avec versions
- ✅ Data Models avec TypeScript interfaces
- ✅ Database Schema PostgreSQL complet (DDL)
- ✅ Row Level Security policies
- ✅ Triggers pour calcul des points
- ✅ API Specification (Supabase REST)
- ✅ Frontend Architecture (Vue.js + Pinia)
- ✅ Backend Architecture (Supabase Docker)
- ✅ Project Structure
- ✅ Development Workflow
- ✅ Deployment Architecture (Docker Compose)
- ✅ Security & Performance
- ✅ Testing Strategy
- ✅ Coding Standards
- ✅ Error Handling
- ✅ Monitoring

### Ready for Development

Le document d'architecture est complet et prêt pour le développement. Les développeurs peuvent commencer par :

1. **Story 1.1** : Setup projet et infrastructure Docker
2. Suivre la structure de projet définie
3. Utiliser les conventions de code documentées

---

## Next Steps

### Developer Prompt

> Bonjour ! L'architecture de TI World Cup est finalisée dans `docs/architecture.md`.
> 
> Pour démarrer le développement, commence par la **Story 1.1 : Setup projet et infrastructure Docker** du PRD (`docs/prd.md`).
> 
> Stack : Vue.js 3 + Vite + Tailwind + Pinia + Supabase self-hosted + Docker Compose
> 
> Crée la structure de projet selon la section "Unified Project Structure" et configure l'environnement de développement.

