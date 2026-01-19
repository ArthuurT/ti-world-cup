# TI World Cup - Product Requirements Document (PRD)

## Goals

- Permettre aux collaborateurs de participer à un concours de pronostics amical sur la Coupe du Monde
- Offrir une expérience mobile-first fluide avec inscription < 2 minutes
- Fournir un classement mis à jour après chaque match pour maintenir l'engagement
- Héberger la solution sur l'infrastructure de l'entreprise (souveraineté des données)
- Livrer un MVP fonctionnel avant le début de la compétition

## Background Context

Les entreprises souhaitant organiser des concours de pronostics internes lors de grandes compétitions sportives font face à plusieurs obstacles : les solutions existantes sont souvent complexes, payantes, ou orientées paris avec argent réel. Les outils improvisés (Excel partagé, formulaires Google) manquent d'interactivité et de convivialité. L'hébergement sur des plateformes tierces pose des questions de confidentialité des données des employés.

**TI World Cup** répond à ce besoin avec une PWA légère, mobile-first, utilisant Supabase comme backend. L'authentification par magic link élimine la friction des mots de passe. Le système de scoring combine score exact (3 pts) et bon résultat 1N2 (1 pt), avec des pronostics verrouillés 1h avant chaque match. Une seule ligue partagée simplifie la gestion pour le MVP, avec saisie manuelle des résultats par l'administrateur.

## Change Log

| Date | Version | Description | Author |
|------|---------|-------------|--------|
| 2026-01-19 | 1.0 | PRD complet - 3 épics, 15 stories, prêt pour architecture | PM (John) |

---

## Requirements

### Functional Requirements

- **FR1**: Le système doit permettre l'inscription et la connexion via magic link (email uniquement, pas de mot de passe)
- **FR2**: Le système doit afficher la liste des matchs de la compétition avec date, heure et équipes
- **FR3**: Le système doit permettre à un joueur de saisir un pronostic (score exact) pour chaque match
- **FR4**: Le système doit verrouiller automatiquement les pronostics 1h avant le coup d'envoi de chaque match
- **FR5**: Le système doit permettre à un administrateur de saisir les résultats réels des matchs
- **FR6**: Le système doit calculer automatiquement les points : 3 pts pour score exact, 1 pt pour bon résultat (1N2)
- **FR7**: Le système doit afficher un classement général trié par points (ex-æquo acceptés)
- **FR8**: Le système doit permettre à un joueur de consulter ses pronostics passés et ses points par match
- **FR9**: Le système doit permettre à un administrateur de créer et configurer les matchs de la compétition
- **FR10**: Le système doit afficher un compte à rebours visuel avant le verrouillage de chaque match non pronostiqué

### Non-Functional Requirements

- **NFR1**: L'application doit être une PWA installable sur mobile (service worker, manifest)
- **NFR2**: L'interface doit être mobile-first et responsive (smartphone prioritaire, desktop fonctionnel)
- **NFR3**: Le temps de chargement initial doit être inférieur à 3 secondes sur réseau 4G
- **NFR4**: L'application doit supporter au moins 50 utilisateurs simultanés
- **NFR5**: L'application doit être hébergeable sur un serveur dédié via Docker
- **NFR6**: Le backend doit utiliser Supabase self-hosted/on-premise (PostgreSQL + Auth + API REST)
- **NFR7**: L'application doit être conforme RGPD (consentement, données minimales, droit à l'effacement)
- **NFR8**: L'authentification magic link doit expirer après 15 minutes
- **NFR9**: Les données doivent être sauvegardées automatiquement (backup Supabase)
- **NFR10**: L'interface doit être en français
- **NFR11**: L'application doit supporter un mode sombre (dark mode) avec switch utilisateur

---

## User Interface Design Goals

### Overall UX Vision

L'expérience utilisateur doit être **rapide, ludique et sans friction**. L'utilisateur type consulte l'app sur son smartphone pendant une pause café ou dans les transports. Chaque interaction doit être réalisable en moins de 30 secondes : voir les matchs à venir, entrer un pronostic, consulter le classement.

L'ambiance visuelle doit évoquer la **compétition sportive festive** - couleurs vives, dynamisme, tout en restant professionnelle (contexte entreprise). Le design doit inspirer confiance et engagement sans être infantilisant.

### Key Interaction Paradigms

- **One-tap actions** : Pronostiquer en 2 taps maximum (sélectionner match → entrer score → valider)
- **Pull-to-refresh** : Actualisation du classement par geste naturel
- **Feedback immédiat** : Confirmation visuelle après chaque pronostic sauvegardé
- **Progressive disclosure** : Informations essentielles d'abord, détails accessibles si besoin
- **Compte à rebours visuel** : Urgence gamifiée pour les matchs approchant le verrouillage

### Core Screens and Views

1. **Écran d'accueil / Dashboard**
   - Prochain(s) match(s) à pronostiquer avec compte à rebours
   - Position actuelle dans le classement (rang et points)
   - Accès rapide aux matchs du jour

2. **Liste des matchs**
   - Calendrier complet de la compétition
   - Filtres : À venir / En cours / Terminés
   - Statut du pronostic (fait/à faire/verrouillé)

3. **Écran de pronostic**
   - Drapeaux/logos des équipes
   - Sélecteurs de score (0-99 pour chaque équipe)
   - Bouton de validation prominent
   - Affichage du compte à rebours

4. **Classement**
   - Tableau des joueurs avec rang, nom, points
   - Mise en évidence de sa propre position
   - Ex-æquo affichés au même rang

5. **Historique personnel**
   - Liste de ses pronostics passés
   - Résultat réel vs pronostic
   - Points gagnés par match

6. **Interface Admin**
   - Gestion des matchs (CRUD)
   - Saisie des résultats
   - Vue d'ensemble des participants

### Accessibility

**Niveau cible : WCAG AA**
- Contraste suffisant (ratio 4.5:1 minimum)
- Taille de texte lisible (16px minimum)
- Zones tactiles adaptées (44x44px minimum)
- Navigation clavier fonctionnelle (desktop)

### Branding

- **Logo** : Logo custom "TI World Cup" à créer pour l'application
- **Palette** : Couleurs inspirées du football (vert terrain, blanc, touches de couleur vive pour l'énergie)
- **Dark mode** : Thème sombre par défaut ou switch utilisateur (plus agréable, économie batterie OLED)
- **Ton** : Amical et compétitif, évoquant la camaraderie entre collègues
- **Pas de logo/branding externe** : Application interne, pas de partenariat

### Target Devices and Platforms

**Primary : Web Responsive (Mobile-first)**
- Smartphones iOS (Safari) et Android (Chrome) - priorité absolue
- Tablettes - fonctionnel mais non optimisé spécifiquement
- Desktop - fonctionnel pour consultation, pas d'usage principal attendu

**Résolutions cibles :**
- Mobile : 375px - 428px (iPhone SE à iPhone Pro Max)
- Tablet : 768px - 1024px
- Desktop : 1024px+

---

## Technical Assumptions

### Repository Structure: Monorepo

Le projet sera organisé en **monorepo** contenant :
- `/frontend` - Application PWA
- `/supabase` - Configurations, migrations, seed data
- `/docs` - Documentation (PRD, architecture, etc.)

**Rationale** : Projet de taille modeste, un seul repo simplifie la gestion, le CI/CD et le déploiement.

### Service Architecture

**Architecture : Serverless BaaS (Backend-as-a-Service)**

- **Supabase self-hosted** : Déployé on-premise sur le serveur de l'entreprise
  - PostgreSQL pour la base de données
  - GoTrue pour l'authentification (magic link)
  - PostgREST pour l'API REST auto-générée
  - Realtime pour les updates en temps réel (optionnel MVP)
  
- **Frontend** : Application statique (SPA/PWA) servie par un serveur web léger (nginx ou inclus dans Docker)

- **Pas de backend custom** : Toute la logique métier via Supabase (Row Level Security, triggers, functions PostgreSQL)

**Rationale** : Minimise le code backend à maintenir, Supabase fournit tout ce dont le MVP a besoin.

### Technology Stack

| Couche | Technologie | Justification |
|--------|-------------|---------------|
| **Frontend Framework** | Vue.js 3 + Vite | Léger, performant, excellente DX, bonne communauté FR |
| **UI Components** | À définir (Tailwind CSS recommandé) | Flexible, dark mode natif, mobile-first |
| **State Management** | Pinia | Standard Vue 3, simple et efficace |
| **PWA** | Vite PWA Plugin | Intégration native, service worker automatique |
| **Backend** | Supabase self-hosted | Auth + DB + API tout-en-un |
| **Database** | PostgreSQL 15+ | Via Supabase, robuste et éprouvé |
| **Deployment** | Docker Compose | Supabase + Frontend dans des containers |

### Testing Requirements

**Stratégie : Tests unitaires + Tests E2E critiques**

- **Tests unitaires** : Vitest pour les composants Vue et la logique métier
- **Tests E2E** : Playwright pour les parcours critiques (inscription, pronostic, classement)
- **Pas de tests d'intégration backend** : Supabase est testé par Supabase, on teste notre usage
- **Coverage cible** : 70% sur le code métier frontend

**Rationale** : MVP avec ressources limitées, focus sur les tests à haute valeur.

### Additional Technical Assumptions

- **Authentification** : Magic link uniquement, expiration 15 minutes, un seul device à la fois
- **Données utilisateur** : Email + pseudo (choisi à l'inscription) + avatar optionnel
- **Timezone** : Stockage en UTC, affichage en heure locale du navigateur
- **Verrouillage matchs** : Géré côté serveur via Row Level Security (RLS) PostgreSQL
- **Calcul des points** : Trigger PostgreSQL déclenché à la saisie des résultats
- **Backup** : Backup PostgreSQL automatique (à configurer selon infra entreprise)
- **Logging** : Logs applicatifs via console + Supabase logs
- **Monitoring** : À définir selon outils disponibles sur l'infra entreprise

---

## Epic List

### Vue d'ensemble

Le MVP est découpé en **3 épics** séquentiels, chacun livrant une valeur déployable et testable.

| Epic | Titre | Objectif |
|------|-------|----------|
| **Epic 1** | Foundation & Authentification | Poser les bases techniques et permettre aux utilisateurs de s'inscrire/connecter |
| **Epic 2** | Matchs & Pronostics | Permettre la gestion des matchs et la saisie des pronostics |
| **Epic 3** | Résultats & Classement | Compléter le cycle avec la saisie des résultats et le classement |

---

### Epic 1 : Foundation & Authentification

**Objectif** : Établir l'infrastructure projet, configurer l'environnement de développement, déployer Supabase, et livrer un premier incrément fonctionnel permettant l'inscription et la connexion via magic link.

**Valeur livrée** : Un utilisateur peut accéder à l'application, s'inscrire avec son email, recevoir un magic link, et se connecter. L'application est une PWA installable avec dark mode.

**Exigences couvertes** : FR1, NFR1, NFR2, NFR5, NFR6, NFR10, NFR11

---

### Epic 2 : Matchs & Pronostics

**Objectif** : Permettre à l'administrateur de créer les matchs de la compétition, et aux joueurs de consulter le calendrier et saisir leurs pronostics avant le verrouillage.

**Valeur livrée** : L'admin peut créer/modifier les matchs. Les joueurs voient la liste des matchs avec compte à rebours, peuvent entrer leurs pronostics (score exact), et ces derniers sont verrouillés automatiquement 1h avant le coup d'envoi.

**Exigences couvertes** : FR2, FR3, FR4, FR9, FR10

---

### Epic 3 : Résultats & Classement

**Objectif** : Permettre la saisie des résultats réels par l'admin, calculer automatiquement les points, et afficher le classement général ainsi que l'historique personnel.

**Valeur livrée** : Cycle complet de la compétition - l'admin saisit les résultats, les points sont calculés (3 pts exact, 1 pt bon résultat), le classement se met à jour, et chaque joueur peut consulter son historique de pronostics.

**Exigences couvertes** : FR5, FR6, FR7, FR8

---

## Epic 1 : Foundation & Authentification (Détail)

**Goal** : Établir l'infrastructure projet complète et livrer un premier incrément permettant l'authentification via magic link. À la fin de cet epic, un utilisateur peut s'inscrire, se connecter, et voir une page d'accueil personnalisée avec son nom.

---

### Story 1.1 : Setup projet et infrastructure Docker

**As a** développeur,  
**I want** un environnement de développement configuré avec Vue.js, Vite, Tailwind et Supabase,  
**so that** je peux commencer à développer les fonctionnalités de l'application.

**Acceptance Criteria:**
1. Projet Vue.js 3 initialisé avec Vite et TypeScript
2. Tailwind CSS configuré avec dark mode (class strategy)
3. Structure de dossiers monorepo créée (`/frontend`, `/supabase`, `/docs`)
4. Docker Compose configuré pour Supabase self-hosted (PostgreSQL, GoTrue, PostgREST)
5. Docker Compose configuré pour servir le frontend (nginx ou serve)
6. Variables d'environnement documentées dans `.env.example`
7. README avec instructions de setup local
8. Application démarre sans erreur avec `docker-compose up`

---

### Story 1.2 : Configuration PWA et App Shell

**As a** utilisateur mobile,  
**I want** pouvoir installer l'application sur mon écran d'accueil,  
**so that** j'y accède rapidement comme une app native.

**Acceptance Criteria:**
1. Vite PWA Plugin configuré avec manifest.json complet
2. Logo TI World Cup créé et intégré (icons 192px, 512px)
3. Service worker fonctionnel pour le cache des assets statiques
4. App installable sur iOS Safari et Android Chrome
5. Splash screen configuré avec le logo
6. Meta tags PWA présents (`theme-color`, `apple-mobile-web-app-capable`)
7. L'app fonctionne offline avec un message approprié ("Connexion requise")

---

### Story 1.3 : Authentification Magic Link

**As a** collaborateur,  
**I want** m'inscrire et me connecter avec mon email professionnel sans mot de passe,  
**so that** l'accès soit simple et sécurisé.

**Acceptance Criteria:**
1. Page de login avec champ email et bouton "Recevoir le lien magique"
2. Intégration Supabase Auth pour envoi du magic link
3. Email de magic link reçu dans les 30 secondes
4. Lien magique expire après 15 minutes
5. Clic sur le lien connecte l'utilisateur et redirige vers l'accueil
6. Session persistée (refresh token) - pas de reconnexion à chaque visite
7. Gestion des erreurs (email invalide, lien expiré) avec messages clairs en français
8. Bouton de déconnexion fonctionnel

---

### Story 1.4 : Profil utilisateur et choix du pseudo

**As a** joueur,  
**I want** choisir un pseudo lors de ma première connexion,  
**so that** je sois identifié dans le classement.

**Acceptance Criteria:**
1. À la première connexion, redirection vers page de création de profil
2. Champ pseudo obligatoire (3-20 caractères, alphanumérique + underscore)
3. Vérification unicité du pseudo en temps réel
4. Pseudo stocké dans table `profiles` liée à `auth.users`
5. Possibilité de modifier son pseudo plus tard (page profil)
6. Row Level Security (RLS) : un user ne peut modifier que son propre profil

---

### Story 1.5 : Layout principal et navigation

**As a** utilisateur,  
**I want** une interface claire avec navigation intuitive,  
**so that** je trouve facilement les fonctionnalités.

**Acceptance Criteria:**
1. Layout responsive avec header (logo, pseudo, déconnexion)
2. Navigation bottom bar mobile (Accueil, Matchs, Classement, Profil)
3. Navigation sidebar ou top nav sur desktop
4. Dark mode toggle fonctionnel (persisté en localStorage)
5. Page d'accueil (dashboard) avec message de bienvenue personnalisé
6. Placeholder pour les futures sections (matchs, classement)
7. Design cohérent Tailwind avec palette "football" définie
8. Transitions fluides entre les pages (Vue Router)

---

## Epic 2 : Matchs & Pronostics (Détail)

**Goal** : Permettre la gestion complète des matchs par l'admin et la saisie des pronostics par les joueurs. À la fin de cet epic, l'admin peut créer les matchs de la compétition, et les joueurs peuvent voir le calendrier, entrer leurs pronostics avec un compte à rebours visuel, et voir leurs pronostics verrouillés 1h avant chaque match.

---

### Story 2.1 : Modèle de données matchs et pronostics

**As a** développeur,  
**I want** un schéma de base de données pour les matchs et pronostics,  
**so that** les données soient structurées et sécurisées.

**Acceptance Criteria:**
1. Table `matches` créée (id, team_home, team_away, match_date, lockout_time, score_home, score_away, status)
2. Table `predictions` créée (id, user_id, match_id, predicted_home, predicted_away, created_at, updated_at)
3. Contrainte unique sur (user_id, match_id) - un seul pronostic par match par user
4. Row Level Security (RLS) : joueur ne peut voir/modifier que ses propres pronostics
5. RLS : pronostics non modifiables après lockout_time du match
6. Index sur match_date pour tri performant
7. Migration Supabase documentée et versionnée
8. Seed data avec quelques matchs de test

---

### Story 2.2 : Interface admin - Gestion des matchs (CRUD)

**As an** administrateur,  
**I want** créer, modifier et supprimer les matchs de la compétition,  
**so that** le calendrier soit à jour pour les joueurs.

**Acceptance Criteria:**
1. Page admin accessible uniquement aux utilisateurs avec rôle `admin`
2. Liste des matchs avec tri par date
3. Formulaire de création : équipes (texte libre), date/heure du match
4. Lockout automatiquement calculé (date match - 1 heure)
5. Modification possible tant que le match n'a pas commencé
6. Suppression possible (avec confirmation) si aucun pronostic associé
7. Validation des données (équipes non vides, date future pour création)
8. Feedback visuel après chaque action (toast de succès/erreur)

---

### Story 2.3 : Liste des matchs pour les joueurs

**As a** joueur,  
**I want** voir la liste de tous les matchs de la compétition,  
**so that** je sache quels matchs pronostiquer.

**Acceptance Criteria:**
1. Page "Matchs" affichant tous les matchs triés par date
2. Filtres : "À venir", "En cours", "Terminés"
3. Chaque carte match affiche : équipes, date/heure, statut pronostic (fait/à faire/verrouillé)
4. Badge visuel différent selon statut (vert=fait, orange=à faire, gris=verrouillé)
5. Compte à rebours visuel pour les matchs dont le verrouillage approche (< 24h)
6. Clic sur un match ouvre l'écran de pronostic
7. Design responsive : liste scrollable sur mobile, grille sur desktop
8. Pull-to-refresh pour actualiser la liste

---

### Story 2.4 : Saisie d'un pronostic

**As a** joueur,  
**I want** entrer mon pronostic pour un match,  
**so that** je participe à la compétition.

**Acceptance Criteria:**
1. Écran de pronostic avec drapeaux/noms des deux équipes
2. Deux sélecteurs de score (0-99) - input number ou stepper +/-
3. Compte à rebours visuel avant verrouillage (jours:heures:minutes:secondes)
4. Bouton "Valider" sauvegarde le pronostic en base
5. Confirmation visuelle du pronostic enregistré
6. Si pronostic existant, pré-remplir les champs et permettre modification
7. Bouton désactivé si match verrouillé, avec message explicatif
8. Retour automatique à la liste après validation

---

### Story 2.5 : Verrouillage automatique des pronostics

**As a** système,  
**I want** empêcher toute modification de pronostic après le lockout,  
**so that** l'intégrité de la compétition soit garantie.

**Acceptance Criteria:**
1. RLS PostgreSQL bloque les INSERT/UPDATE sur predictions après lockout_time
2. Frontend vérifie le lockout avant d'afficher le formulaire
3. Si tentative de soumission après lockout (race condition), erreur claire
4. Le compte à rebours passe à "Verrouillé" quand délai atteint
5. L'interface se met à jour automatiquement au moment du lockout (sans refresh)
6. Les pronostics verrouillés restent visibles mais non éditables
7. Test E2E vérifiant le comportement au moment du lockout

---

## Epic 3 : Résultats & Classement (Détail)

**Goal** : Compléter le cycle de la compétition en permettant la saisie des résultats, le calcul automatique des points, et l'affichage du classement. À la fin de cet epic, l'admin peut saisir les scores réels, les points sont calculés automatiquement, le classement général est visible, et chaque joueur peut consulter son historique détaillé.

---

### Story 3.1 : Interface admin - Saisie des résultats

**As an** administrateur,  
**I want** saisir les résultats réels des matchs terminés,  
**so that** les points puissent être calculés.

**Acceptance Criteria:**
1. Page admin avec liste des matchs terminés (date passée) sans résultat
2. Formulaire de saisie : score équipe domicile, score équipe extérieur
3. Validation : scores entre 0 et 99, confirmation avant enregistrement
4. Match marqué comme "Terminé" après saisie du résultat
5. Possibilité de corriger un résultat (avec recalcul des points)
6. Historique des modifications visible (qui, quand)
7. Feedback visuel après saisie (toast succès)
8. Le résultat déclenche automatiquement le calcul des points (via trigger)

---

### Story 3.2 : Calcul automatique des points

**As a** système,  
**I want** calculer les points de chaque joueur après la saisie d'un résultat,  
**so that** le classement soit toujours à jour.

**Acceptance Criteria:**
1. Trigger PostgreSQL déclenché à l'INSERT/UPDATE du résultat d'un match
2. Pour chaque pronostic du match, calcul : 3 pts si score exact, 1 pt si bon résultat (1N2), 0 sinon
3. Table `scores` ou colonne `points` dans `predictions` mise à jour
4. Table `leaderboard` ou vue matérialisée pour le classement agrégé
5. Gestion du recalcul si résultat corrigé (anciens points annulés, nouveaux calculés)
6. Performance : calcul < 1 seconde pour 50 joueurs
7. Logs des calculs pour debug/audit
8. Tests unitaires PostgreSQL validant les cas limites (0-0, scores élevés, etc.)

---

### Story 3.3 : Classement général

**As a** joueur,  
**I want** voir le classement de tous les participants,  
**so that** je connaisse ma position dans la compétition.

**Acceptance Criteria:**
1. Page "Classement" avec tableau trié par points décroissants
2. Colonnes : Rang, Pseudo, Points, Nombre de scores exacts, Nombre de bons résultats
3. Ex-æquo affichés au même rang (1, 1, 3, 4...)
4. Ma ligne mise en évidence visuellement (fond coloré ou badge "Vous")
5. Pull-to-refresh pour actualiser
6. Mise à jour en temps réel si Supabase Realtime activé (optionnel MVP)
7. Design responsive : scrollable sur mobile, tableau complet desktop
8. Affichage du nombre total de participants

---

### Story 3.4 : Historique personnel des pronostics

**As a** joueur,  
**I want** voir l'historique de tous mes pronostics,  
**so that** je comprenne mes points et ma progression.

**Acceptance Criteria:**
1. Page "Historique" ou section dans "Profil"
2. Liste de tous mes pronostics triés par date de match
3. Pour chaque pronostic : équipes, mon prono, résultat réel, points gagnés
4. Code couleur : vert (exact), orange (bon résultat), rouge (raté), gris (en attente)
5. Total des points affiché en haut
6. Statistiques simples : nb matchs pronostiqués, % de réussite, nb scores exacts
7. Filtres : Tous, Réussis, Ratés, En attente
8. Design responsive avec cards sur mobile

---

### Story 3.5 : Dashboard accueil enrichi

**As a** joueur,  
**I want** voir les informations clés dès l'accueil,  
**so that** je sois informé en un coup d'œil.

**Acceptance Criteria:**
1. Widget "Ma position" : rang actuel et points
2. Widget "Prochain match à pronostiquer" avec compte à rebours
3. Widget "Derniers résultats" : 3 derniers matchs terminés avec scores
4. Widget "Top 3" : podium actuel du classement
5. Call-to-action si pronostics manquants ("X matchs à pronostiquer")
6. Données chargées en parallèle pour performance
7. Skeleton loaders pendant le chargement
8. Responsive : widgets empilés sur mobile, grille sur desktop

---

## Checklist Results Report

### Executive Summary

| Critère | Évaluation |
|---------|------------|
| **Complétude PRD** | 95% |
| **Scope MVP** | ✅ Approprié (Just Right) |
| **Prêt pour Architecture** | ✅ Ready |
| **Gaps critiques** | Aucun bloquant |

---

### Category Analysis

| Catégorie | Status | Issues |
|-----------|--------|--------|
| 1. Problem Definition & Context | ✅ PASS | Complet via Project Brief |
| 2. MVP Scope Definition | ✅ PASS | Scope clair, out-of-scope documenté |
| 3. User Experience Requirements | ✅ PASS | 6 écrans, UX vision, accessibility |
| 4. Functional Requirements | ✅ PASS | FR1-10 testables et clairs |
| 5. Non-Functional Requirements | ✅ PASS | NFR1-11 avec métriques |
| 6. Epic & Story Structure | ✅ PASS | 3 épics, 15 stories, AC détaillés |
| 7. Technical Guidance | ✅ PASS | Stack définie, architecture claire |
| 8. Cross-Functional Requirements | ⚠️ PARTIAL | Data model à détailler par Architect |
| 9. Clarity & Communication | ✅ PASS | Document structuré, français |

---

### Issues par priorité

**BLOCKERS** : Aucun

**HIGH** :
- Schéma de base de données complet à produire par l'Architect (Story 2.1)

**MEDIUM** :
- Stratégie de backup PostgreSQL à confirmer avec IT
- Configuration email (SMTP) pour magic links à définir

**LOW** :
- Logo TI World Cup à créer (peut être placeholder au début)
- Palette couleurs exacte à finaliser avec maquettes

---

### MVP Scope Assessment

| Aspect | Évaluation |
|--------|------------|
| **Taille** | Appropriée pour ~4-6 semaines de dev |
| **Fonctionnalités essentielles** | ✅ Toutes présentes |
| **Fonctionnalités coupées** | Multi-ligues, notifications, API externe |
| **Risques de complexité** | Trigger PostgreSQL (maîtrisable) |

---

### Technical Readiness

- ✅ Stack technique confirmée (Vue.js 3, Tailwind, Supabase, Docker)
- ✅ Architecture serverless BaaS validée
- ✅ Contraintes d'hébergement clarifiées (on-premise Docker)
- ⚠️ Configuration Supabase self-hosted à documenter par Architect
- ⚠️ RLS PostgreSQL à concevoir en détail

---

### Décision finale

## ✅ READY FOR ARCHITECT

Le PRD est complet, bien structuré, et prêt pour la phase d'architecture. Les stories sont dimensionnées pour une exécution par agent IA, et toutes les exigences sont couvertes.

---

## Next Steps

### UX Expert Prompt

> Bonjour ! Je suis le PM de TI World Cup. Le PRD est finalisé dans `docs/prd.md`. 
> Peux-tu créer les maquettes/wireframes pour les 6 écrans core définis dans la section "User Interface Design Goals" ? 
> Focus sur mobile-first avec dark mode. Palette : football (vert terrain, blanc, accents vifs).

### Architect Prompt

> Bonjour ! Je suis le PM de TI World Cup. Le PRD est finalisé dans `docs/prd.md` et le Project Brief dans `docs/brief.md`.
> Peux-tu créer le document d'architecture (`docs/architecture.md`) incluant :
> - Schéma de base de données PostgreSQL complet
> - Configuration Supabase self-hosted (Docker Compose)
> - Structure du projet Vue.js 3
> - Row Level Security policies
> - Triggers pour le calcul des points
> 
> Stack confirmée : Vue.js 3 + Vite + Tailwind CSS + Supabase on-premise + Docker.

---


