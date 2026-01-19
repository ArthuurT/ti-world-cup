# TI World Cup - UI/UX Specification

This document defines the user experience goals, information architecture, user flows, and visual design specifications for TI World Cup's user interface. It serves as the foundation for visual design and frontend development, ensuring a cohesive and user-centered experience.

## Change Log

| Date | Version | Description | Author |
|------|---------|-------------|--------|
| 2026-01-19 | 1.0 | Spécification UI/UX complète | UX Expert (Sally) |

---

## 1. Overall UX Goals & Principles

### 1.1 Target User Personas

**Persona Principal : Le Joueur (Collaborateur)**
- Employé de l'entreprise, tous départements
- Utilise principalement son smartphone personnel
- Intérêt variable pour le football (fan passionné → participant occasionnel)
- Familier avec les apps mobiles grand public (Instagram, WhatsApp)
- Contexte d'usage : pause café, transports, entre deux réunions
- Motivation : s'amuser, se mesurer aux collègues, renforcer les liens sociaux

**Persona Secondaire : L'Administrateur**
- Collaborateur motivé qui organise la compétition
- À l'aise avec les outils numériques
- Contexte d'usage : bureau, desktop ou mobile
- Motivation : offrir une expérience fluide, minimiser la gestion

---

### 1.2 Usability Goals

| Objectif | Métrique cible |
|----------|----------------|
| **Facilité d'apprentissage** | Première inscription + pronostic < 2 minutes |
| **Efficacité d'usage** | Pronostic d'un match en < 30 secondes |
| **Mémorabilité** | Retour après 1 semaine sans réapprentissage |
| **Prévention d'erreurs** | Confirmation avant actions irréversibles |
| **Satisfaction** | Expérience ludique et engageante |

---

### 1.3 Design Principles

1. **Clarté avant tout** - Chaque écran a un objectif unique et évident
2. **Mobile-first, toujours** - Conçu pour le pouce, adapté au desktop
3. **Feedback immédiat** - Chaque action a une réponse visuelle instantanée
4. **Urgence gamifiée** - Les countdowns créent de l'engagement sans stress
5. **Dark mode natif** - Confort visuel et économie de batterie OLED

---

## 2. Information Architecture (IA)

### 2.1 Site Map / Screen Inventory

```mermaid
graph TD
    A[🏠 Accueil/Dashboard] --> B[⚽ Matchs]
    A --> C[🏆 Classement]
    A --> D[👤 Profil]
    
    B --> B1[Liste des matchs]
    B1 --> B2[Détail match + Pronostic]
    
    C --> C1[Classement général]
    
    D --> D1[Mon profil]
    D --> D2[Mon historique]
    D --> D3[Paramètres]
    
    E[🔐 Auth] --> E1[Login magic link]
    E1 --> E2[Création profil/pseudo]
    E2 --> A
    
    F[⚙️ Admin] --> F1[Gestion matchs]
    F --> F2[Saisie résultats]
    
    style A fill:#10b981,color:#fff
    style E fill:#6366f1,color:#fff
    style F fill:#f59e0b,color:#fff
```

---

### 2.2 Navigation Structure

**Navigation principale (Bottom Tab Bar - Mobile)**

| Position | Icône | Label | Destination |
|----------|-------|-------|-------------|
| 1 | 🏠 | Accueil | Dashboard |
| 2 | ⚽ | Matchs | Liste des matchs |
| 3 | 🏆 | Classement | Leaderboard |
| 4 | 👤 | Profil | Mon profil |

**Navigation secondaire**
- Header : Logo TI World Cup + indicateur dark mode toggle
- Profil dropdown (desktop) : Mon historique, Paramètres, Déconnexion

**Breadcrumb Strategy**
- Non utilisé sur mobile (navigation par tab bar)
- Desktop : fil d'Ariane simple pour les sous-pages (Matchs > France vs Belgique)

---

## 3. User Flows

### 3.1 Flow : Inscription & Première connexion

**User Goal :** S'inscrire et accéder à l'application

**Entry Points :** URL de l'application, lien d'invitation

**Success Criteria :** Utilisateur connecté avec pseudo défini, sur le dashboard

```mermaid
graph TD
    A[Arrivée sur l'app] --> B{Déjà connecté?}
    B -->|Oui| H[Dashboard]
    B -->|Non| C[Page Login]
    C --> D[Saisie email]
    D --> E[Envoi magic link]
    E --> F[Check email]
    F --> G[Clic magic link]
    G --> I{Premier login?}
    I -->|Oui| J[Création pseudo]
    J --> H
    I -->|Non| H
    
    style H fill:#10b981,color:#fff
    style J fill:#6366f1,color:#fff
```

**Edge Cases & Error Handling:**
- Email invalide → Message d'erreur inline, champ en rouge
- Magic link expiré (>15min) → Message + bouton "Renvoyer le lien"
- Pseudo déjà pris → Suggestions alternatives en temps réel
- Connexion depuis autre device → Session précédente déconnectée

---

### 3.2 Flow : Saisie d'un pronostic

**User Goal :** Pronostiquer le score d'un match

**Entry Points :** Dashboard (widget prochain match), Liste des matchs

**Success Criteria :** Pronostic enregistré, confirmation visuelle, retour liste

```mermaid
graph TD
    A[Liste matchs / Dashboard] --> B[Tap sur match]
    B --> C{Match verrouillé?}
    C -->|Oui| D[Affichage pronostic existant - lecture seule]
    C -->|Non| E[Écran pronostic]
    E --> F[Sélection scores]
    F --> G[Tap Valider]
    G --> H[Animation succès]
    H --> I[Retour liste]
    
    style H fill:#10b981,color:#fff
    style D fill:#6b7280,color:#fff
```

**Edge Cases & Error Handling:**
- Verrouillage pendant la saisie (race condition) → Modal "Trop tard!", pronostic non sauvé
- Erreur réseau → Toast "Erreur de connexion, réessayez"
- Modification pronostic existant → Pré-remplissage + bouton "Modifier"

---

### 3.3 Flow : Consultation du classement

**User Goal :** Voir sa position et le classement général

**Entry Points :** Tab Classement, Widget dashboard

**Success Criteria :** Classement affiché, sa ligne visible et mise en évidence

```mermaid
graph TD
    A[Tab Classement] --> B[Chargement données]
    B --> C[Affichage tableau]
    C --> D{Ma position visible?}
    D -->|Non| E[Scroll auto vers ma ligne]
    D -->|Oui| F[Highlight ma ligne]
    E --> F
    F --> G[Pull-to-refresh disponible]
    
    style F fill:#10b981,color:#fff
```

**Edge Cases & Error Handling:**
- Aucun résultat encore → Message "Le classement sera disponible après le premier match"
- Ex-æquo → Même rang affiché, lignes groupées visuellement

---

### 3.4 Flow : Admin - Saisie des résultats

**User Goal :** Entrer le résultat d'un match terminé

**Entry Points :** Interface admin (accès restreint)

**Success Criteria :** Résultat enregistré, points calculés, classement mis à jour

```mermaid
graph TD
    A[Interface Admin] --> B[Liste matchs terminés]
    B --> C[Sélection match]
    C --> D[Saisie score réel]
    D --> E[Confirmation]
    E --> F{Confirmer?}
    F -->|Oui| G[Enregistrement]
    G --> H[Calcul points auto]
    H --> I[Toast succès]
    F -->|Non| D
    
    style I fill:#10b981,color:#fff
    style H fill:#6366f1,color:#fff
```

**Edge Cases & Error Handling:**
- Match déjà avec résultat → Afficher résultat actuel + option "Corriger"
- Correction → Confirmation renforcée "Les points seront recalculés"

---

## 4. Wireframes & Mockups

### 4.1 Design Files

**Primary Design Files :** À créer dans Figma ou via génération AI (v0, Lovable)

---

### 4.2 Key Screen Layouts

#### Écran 1 : Login (Magic Link)

**Purpose :** Permettre l'inscription/connexion sans friction

**Key Elements :**
- Logo TI World Cup centré (grande taille)
- Champ email avec placeholder "votre.email@entreprise.com"
- Bouton CTA "Recevoir mon lien magique"
- Message de confirmation après envoi
- Lien "Comment ça marche ?" (optionnel)

**Interaction Notes :**
- Validation email en temps réel
- Bouton désactivé si email invalide
- Animation de chargement pendant l'envoi
- Écran de confirmation avec animation check ✓

**Layout (Mobile) :**
```
┌─────────────────────────┐
│                         │
│      [LOGO]             │
│    TI World Cup         │
│                         │
│  ┌───────────────────┐  │
│  │ votre@email.com   │  │
│  └───────────────────┘  │
│                         │
│  ┌───────────────────┐  │
│  │ RECEVOIR LE LIEN  │  │
│  └───────────────────┘  │
│                         │
│                         │
└─────────────────────────┘
```

---

#### Écran 2 : Dashboard (Accueil)

**Purpose :** Vue d'ensemble rapide, accès aux actions prioritaires

**Key Elements :**
- Header : Logo + pseudo + toggle dark mode
- Widget "Ma position" : Rang + points (card prominent)
- Widget "Prochain match" : Équipes + countdown + CTA pronostiquer
- Widget "Derniers résultats" : 3 derniers matchs
- Widget "Top 3" : Podium miniature

**Interaction Notes :**
- Tap sur "Prochain match" → écran pronostic
- Tap sur "Ma position" → classement complet
- Pull-to-refresh pour actualiser
- Skeleton loaders pendant chargement

**Layout (Mobile) :**
```
┌─────────────────────────┐
│ [Logo]     Alex  [🌙]   │
├─────────────────────────┤
│ ┌─────────────────────┐ │
│ │ 🏆 Ma position      │ │
│ │    #5 - 42 pts      │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ ⚽ Prochain match   │ │
│ │ 🇫🇷 vs 🇧🇪           │ │
│ │ ⏱️ 2j 14h 32min     │ │
│ │ [PRONOSTIQUER]      │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ 📊 Top 3            │ │
│ │ 1. Marie - 58 pts   │ │
│ │ 2. Jean - 52 pts    │ │
│ │ 3. Paul - 48 pts    │ │
│ └─────────────────────┘ │
├─────────────────────────┤
│ [🏠] [⚽] [🏆] [👤]     │
└─────────────────────────┘
```

---

#### Écran 3 : Liste des matchs

**Purpose :** Voir tous les matchs, leur statut, pronostiquer

**Key Elements :**
- Filtres segmentés : À venir | En cours | Terminés
- Liste de cards matchs avec : équipes, date/heure, badge statut
- Badge statut : "À faire" (orange), "Fait" (vert), "Verrouillé" (gris)
- Countdown pour matchs proches (<24h)

**Interaction Notes :**
- Tap sur match → écran pronostic
- Scroll infini ou pagination
- Pull-to-refresh

**Layout (Mobile) :**
```
┌─────────────────────────┐
│ ⚽ Matchs               │
├─────────────────────────┤
│ [À venir][En cours][✓]  │
├─────────────────────────┤
│ ┌─────────────────────┐ │
│ │ 🇫🇷 France vs 🇧🇪 Bel │ │
│ │ 21 Jan 21:00        │ │
│ │ ⏱️ 1j 2h │ [À FAIRE]│ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ 🇩🇪 All. vs 🇪🇸 Esp.  │ │
│ │ 22 Jan 18:00        │ │
│ │         │ [✓ FAIT]  │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ 🇦🇷 Arg. vs 🇧🇷 Bré.  │ │
│ │ 20 Jan 15:00        │ │
│ │         │ [VERROUILLÉ]│
│ └─────────────────────┘ │
├─────────────────────────┤
│ [🏠] [⚽] [🏆] [👤]     │
└─────────────────────────┘
```

---

#### Écran 4 : Pronostic (saisie)

**Purpose :** Entrer son pronostic pour un match

**Key Elements :**
- Header avec bouton retour
- Drapeaux/noms des équipes (grand format)
- Deux sélecteurs de score (0-99) - steppers ou input
- Countdown prominent
- Bouton CTA "Valider mon pronostic"
- Si pronostic existant : affichage + bouton "Modifier"

**Interaction Notes :**
- Steppers +/- pour faciliter la saisie tactile
- Validation instantanée
- Animation confetti/check au succès
- Auto-retour après 1.5s

**Layout (Mobile) :**
```
┌─────────────────────────┐
│ ← Pronostic             │
├─────────────────────────┤
│                         │
│   ⏱️ Verrouillage dans  │
│      02:14:32           │
│                         │
│ ┌─────────┐ ┌─────────┐ │
│ │  🇫🇷     │ │  🇧🇪     │ │
│ │ France  │ │Belgique │ │
│ │         │ │         │ │
│ │  [-] 2 [+] │ │  [-] 1 [+] │ │
│ └─────────┘ └─────────┘ │
│                         │
│  ┌───────────────────┐  │
│  │ VALIDER (3 pts max)│  │
│  └───────────────────┘  │
│                         │
└─────────────────────────┘
```

---

#### Écran 5 : Classement

**Purpose :** Voir le classement général et sa position

**Key Elements :**
- Header avec titre "Classement"
- Podium visuel (Top 3 avec médailles/couronnes)
- Tableau scrollable : Rang, Pseudo, Points, Scores exacts
- Ma ligne mise en évidence (fond coloré distinct)
- Indicateur ex-æquo (même rang)

**Interaction Notes :**
- Scroll automatique vers ma position au chargement
- Pull-to-refresh
- Tap sur joueur → détail (futur, pas MVP)

**Layout (Mobile) :**
```
┌─────────────────────────┐
│ 🏆 Classement           │
├─────────────────────────┤
│    🥇      🥈      🥉    │
│   Marie   Jean    Paul  │
│   58 pts  52 pts  48 pts│
├─────────────────────────┤
│ # │ Pseudo    │ Pts │ ✓ │
│───┼───────────┼─────┼───│
│ 4 │ Sophie    │ 45  │ 5 │
│ 5 │ ★ Alex ★  │ 42  │ 4 │ ← Moi
│ 5 │ Lucas     │ 42  │ 4 │ ex-æquo
│ 7 │ Emma      │ 38  │ 3 │
│ 8 │ Thomas    │ 35  │ 3 │
│ ...                     │
├─────────────────────────┤
│ [🏠] [⚽] [🏆] [👤]     │
└─────────────────────────┘
```

---

#### Écran 6 : Profil & Historique

**Purpose :** Voir son profil, historique de pronostics, paramètres

**Key Elements :**
- Avatar/initiales + pseudo (éditable)
- Stats résumées : matchs pronostiqués, % réussite, scores exacts
- Liste historique pronostics avec code couleur
- Toggle dark mode
- Bouton déconnexion

**Interaction Notes :**
- Tap pseudo → édition inline
- Filtres historique : Tous, Réussis, Ratés
- Code couleur : vert (exact), orange (bon résultat), rouge (raté)

**Layout (Mobile) :**
```
┌─────────────────────────┐
│ 👤 Mon profil           │
├─────────────────────────┤
│      [A]                │
│     Alex ✏️             │
│   alex@entreprise.com   │
├─────────────────────────┤
│ 📊 Mes stats            │
│ 12 matchs │ 75% │ 4 ✓   │
├─────────────────────────┤
│ 📜 Historique           │
│ [Tous][Réussis][Ratés]  │
│ ┌─────────────────────┐ │
│ │🇫🇷2-1🇧🇪 → 2-1 [+3]🟢│ │
│ │🇩🇪1-0🇪🇸 → 2-1 [+1]🟠│ │
│ │🇦🇷2-0🇧🇷 → 1-1 [0]🔴 │ │
│ └─────────────────────┘ │
├─────────────────────────┤
│ ⚙️ Paramètres           │
│ 🌙 Dark mode    [ON]    │
│ 🚪 Déconnexion          │
├─────────────────────────┤
│ [🏠] [⚽] [🏆] [👤]     │
└─────────────────────────┘
```

---

## 5. Component Library / Design System

### 5.1 Design System Approach

**Approche :** Tailwind CSS avec composants Vue.js custom, inspiré de patterns modernes (shadcn/ui style adapté)

**Pas de framework UI externe** - composants légers et personnalisés pour garder le contrôle et la performance

---

### 5.2 Core Components

#### Button

**Purpose :** Actions principales et secondaires

**Variants :**
- `primary` : Fond vert, texte blanc (CTAs principales)
- `secondary` : Fond transparent, bordure, texte couleur primaire
- `ghost` : Transparent, effet hover subtil
- `danger` : Fond rouge pour actions destructives

**States :** default, hover, active, disabled, loading

**Usage Guidelines :**
- Un seul bouton primary par écran
- Taille minimum 44x44px pour touch targets
- Loading state avec spinner intégré

---

#### Card

**Purpose :** Conteneur d'information groupée

**Variants :**
- `default` : Fond surface, bordure subtile
- `elevated` : Ombre légère, effet de profondeur
- `interactive` : Hover state, curseur pointer

**States :** default, hover (si interactive), loading (skeleton)

**Usage Guidelines :**
- Padding cohérent (16px mobile, 24px desktop)
- Border-radius 12px
- Utiliser pour matchs, widgets dashboard, items historique

---

#### Input

**Purpose :** Saisie de données textuelles

**Variants :**
- `text` : Champ texte standard
- `email` : Validation email
- `number` : Sélecteur numérique avec steppers

**States :** default, focus, error, disabled, success

**Usage Guidelines :**
- Label toujours visible (pas de placeholder-only)
- Message d'erreur sous le champ en rouge
- Focus ring visible pour accessibilité

---

#### Badge

**Purpose :** Indicateur de statut

**Variants :**
- `success` : Vert - pronostic fait, exact
- `warning` : Orange - à faire, bon résultat
- `error` : Rouge - raté
- `neutral` : Gris - verrouillé, en attente

**Usage Guidelines :**
- Toujours avec texte, pas icône seule
- Taille compacte, ne pas dominer visuellement

---

#### Countdown

**Purpose :** Afficher le temps restant avant verrouillage

**Variants :**
- `large` : Pour écran pronostic (prominent)
- `compact` : Pour cards matchs

**States :** normal, urgent (<1h - pulsation), expired

**Usage Guidelines :**
- Format : JJ:HH:MM:SS ou HH:MM:SS selon contexte
- Couleur urgente (orange/rouge) quand <1h
- Animation pulse subtile en mode urgent

---

#### BottomNav

**Purpose :** Navigation principale mobile

**Variants :** N/A (composant unique)

**States :** item actif (highlight), item inactif

**Usage Guidelines :**
- Fixé en bas de l'écran
- 4 items maximum
- Icône + label pour chaque item
- Safe area padding pour iPhone

---

## 6. Branding & Style Guide

### 6.1 Visual Identity

**Brand Guidelines :** Application interne, identité propre "TI World Cup"

**Tone :** Ludique, compétitif, professionnel mais décontracté

---

### 6.2 Color Palette

#### Light Mode

| Color Type | Hex Code | CSS Variable | Usage |
|------------|----------|--------------|-------|
| Primary | `#10b981` | `--color-primary` | CTAs, éléments actifs, succès |
| Primary Dark | `#059669` | `--color-primary-dark` | Hover states |
| Secondary | `#3b82f6` | `--color-secondary` | Liens, éléments secondaires |
| Accent | `#f59e0b` | `--color-accent` | Warnings, urgence, highlights |
| Success | `#10b981` | `--color-success` | Confirmations, scores exacts |
| Warning | `#f59e0b` | `--color-warning` | Alertes, countdown urgent |
| Error | `#ef4444` | `--color-error` | Erreurs, pronostics ratés |
| Background | `#ffffff` | `--color-bg` | Fond principal |
| Surface | `#f9fafb` | `--color-surface` | Cards, éléments surélevés |
| Text | `#111827` | `--color-text` | Texte principal |
| Text Muted | `#6b7280` | `--color-text-muted` | Texte secondaire |
| Border | `#e5e7eb` | `--color-border` | Bordures, séparateurs |

#### Dark Mode

| Color Type | Hex Code | CSS Variable | Usage |
|------------|----------|--------------|-------|
| Primary | `#34d399` | `--color-primary` | CTAs (plus lumineux) |
| Primary Dark | `#10b981` | `--color-primary-dark` | Hover states |
| Background | `#0f172a` | `--color-bg` | Fond principal (slate-900) |
| Surface | `#1e293b` | `--color-surface` | Cards (slate-800) |
| Text | `#f1f5f9` | `--color-text` | Texte principal |
| Text Muted | `#94a3b8` | `--color-text-muted` | Texte secondaire |
| Border | `#334155` | `--color-border` | Bordures |

---

### 6.3 Typography

#### Font Families

- **Primary :** `Inter` (sans-serif) - Clean, moderne, excellente lisibilité
- **Fallback :** `system-ui, -apple-system, sans-serif`
- **Monospace :** `JetBrains Mono` (pour scores, countdown)

#### Type Scale

| Element | Size | Weight | Line Height | Usage |
|---------|------|--------|-------------|-------|
| H1 | 32px / 2rem | 700 | 1.2 | Titres de page |
| H2 | 24px / 1.5rem | 600 | 1.3 | Titres de section |
| H3 | 20px / 1.25rem | 600 | 1.4 | Sous-titres |
| Body | 16px / 1rem | 400 | 1.5 | Texte courant |
| Small | 14px / 0.875rem | 400 | 1.4 | Labels, métadonnées |
| XSmall | 12px / 0.75rem | 500 | 1.3 | Badges, timestamps |

---

### 6.4 Iconography

**Icon Library :** Lucide Icons (open source, cohérent, léger)

**Usage Guidelines :**
- Taille standard : 20px (touch), 16px (inline)
- Stroke width : 2px
- Toujours avec label accessible (aria-label ou texte visible)
- Couleur : inherit de parent ou couleur sémantique

**Icons clés :**
- `Home` : Accueil
- `Trophy` : Classement
- `User` : Profil
- `Calendar` : Matchs
- `Clock` : Countdown
- `Check` : Succès, validé
- `X` : Erreur, fermer
- `Moon/Sun` : Toggle dark mode

---

### 6.5 Spacing & Layout

**Grid System :**
- Mobile : Grille 4 colonnes, gutter 16px, margin 16px
- Tablet : Grille 8 colonnes, gutter 24px, margin 24px
- Desktop : Grille 12 colonnes, gutter 32px, max-width 1280px centré

**Spacing Scale (base 4px) :**

| Token | Value | Usage |
|-------|-------|-------|
| `space-1` | 4px | Micro-espaces |
| `space-2` | 8px | Entre éléments liés |
| `space-3` | 12px | Padding compact |
| `space-4` | 16px | Padding standard |
| `space-6` | 24px | Entre sections |
| `space-8` | 32px | Marges importantes |
| `space-12` | 48px | Séparations majeures |

---

## 7. Accessibility Requirements

### 7.1 Compliance Target

**Standard :** WCAG 2.1 AA

---

### 7.2 Key Requirements

**Visual :**
- Contraste minimum 4.5:1 (texte normal), 3:1 (grand texte)
- Focus indicators visibles (ring 2px offset)
- Pas d'information véhiculée uniquement par la couleur
- Taille de texte minimum 16px, scalable

**Interaction :**
- Navigation clavier complète (Tab, Enter, Escape)
- Touch targets minimum 44x44px
- Skip links pour navigation rapide (desktop)
- Pas de time limits sauf countdown (avec warning)

**Content :**
- Alt text sur toutes les images significatives
- Labels explicites sur tous les champs de formulaire
- Structure de headings logique (H1 → H2 → H3)
- Messages d'erreur associés aux champs (aria-describedby)

---

### 7.3 Testing Strategy

1. **Automatisé :** axe-core / Lighthouse dans CI
2. **Manuel :** Navigation clavier complète sur tous les flows
3. **Screen reader :** Test VoiceOver (iOS) et TalkBack (Android)
4. **Contraste :** Vérification avec outil (WebAIM Contrast Checker)

---

## 8. Responsiveness Strategy

### 8.1 Breakpoints

| Breakpoint | Min Width | Max Width | Target Devices |
|------------|-----------|-----------|----------------|
| Mobile | 0px | 639px | Smartphones (iPhone SE → iPhone Pro Max) |
| Tablet | 640px | 1023px | iPad, tablettes Android |
| Desktop | 1024px | 1279px | Laptops, petits écrans |
| Wide | 1280px | - | Grands écrans, moniteurs |

---

### 8.2 Adaptation Patterns

**Layout Changes :**
- Mobile : Stack vertical, full-width cards
- Tablet : Grid 2 colonnes pour cards
- Desktop : Sidebar navigation, grid 3 colonnes dashboard

**Navigation Changes :**
- Mobile : Bottom tab bar fixe
- Tablet : Bottom tab bar ou top nav selon orientation
- Desktop : Sidebar ou top navigation

**Content Priority :**
- Mobile : Contenu essentiel first, détails en collapse/modal
- Desktop : Plus de données visibles, tableaux étendus

**Interaction Changes :**
- Mobile : Tap, swipe, pull-to-refresh
- Desktop : Hover states, raccourcis clavier, click

---

## 9. Animation & Micro-interactions

### 9.1 Motion Principles

1. **Subtil et fonctionnel** - Les animations guident, ne distraient pas
2. **Rapide** - Durées courtes (150-300ms) pour la réactivité
3. **Cohérent** - Mêmes easings partout
4. **Accessible** - Respect de prefers-reduced-motion

---

### 9.2 Key Animations

| Animation | Description | Duration | Easing |
|-----------|-------------|----------|--------|
| **Page transition** | Fade in des pages | 200ms | ease-out |
| **Card hover** | Scale 1.02 + shadow | 150ms | ease-in-out |
| **Button press** | Scale 0.98 | 100ms | ease-in |
| **Toast appear** | Slide up + fade in | 300ms | ease-out |
| **Toast dismiss** | Fade out + slide | 200ms | ease-in |
| **Countdown tick** | Pulse subtil chaque seconde | 200ms | ease-in-out |
| **Countdown urgent** | Pulse + color shift | 500ms | ease-in-out |
| **Success confetti** | Particules burst | 800ms | ease-out |
| **Skeleton loading** | Shimmer gradient | 1500ms | linear (loop) |
| **Pull-to-refresh** | Spinner rotate | 600ms | linear (loop) |

---

## 10. Performance Considerations

### 10.1 Performance Goals

| Metric | Goal | Measurement |
|--------|------|-------------|
| **First Contentful Paint** | < 1.5s | Lighthouse |
| **Largest Contentful Paint** | < 2.5s | Lighthouse |
| **Time to Interactive** | < 3s | Lighthouse |
| **Interaction Response** | < 100ms | Manual testing |
| **Animation FPS** | 60fps | Chrome DevTools |

---

### 10.2 Design Strategies

- **Lazy loading** : Images et composants hors viewport
- **Skeleton screens** : Feedback immédiat pendant chargement
- **Optimistic UI** : Afficher le résultat avant confirmation serveur
- **Image optimization** : WebP, srcset pour responsive
- **Font loading** : font-display: swap, subset si possible
- **CSS-only animations** : Pas de JS pour les micro-interactions
- **Virtualization** : Pour listes longues (classement 50+ joueurs)

---

## 11. Next Steps

### 11.1 Immediate Actions

1. Valider cette spécification avec les stakeholders
2. Créer les maquettes haute-fidélité dans Figma (ou générer via v0/Lovable)
3. Définir les assets graphiques (logo TI World Cup, drapeaux)
4. Transmettre à l'Architect pour l'architecture frontend

---

### 11.2 Design Handoff Checklist

- [x] All user flows documented
- [x] Component inventory complete
- [x] Accessibility requirements defined
- [x] Responsive strategy clear
- [x] Brand guidelines incorporated
- [x] Performance goals established
- [ ] Maquettes Figma créées
- [ ] Logo TI World Cup finalisé
- [ ] Assets exportés (icons, images)

---

## Architect Handoff

> Cette spécification UI/UX est prête pour l'Architect. Elle définit :
> - 6 écrans principaux avec layouts détaillés
> - Design system complet (couleurs, typo, composants)
> - Breakpoints et stratégie responsive
> - Animations et micro-interactions
> - Exigences d'accessibilité WCAG AA
>
> L'Architect peut maintenant créer `docs/architecture.md` en utilisant ces specs pour structurer le frontend Vue.js + Tailwind CSS.

