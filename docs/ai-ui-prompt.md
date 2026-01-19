# TI World Cup - AI UI Generation Prompt

> **Usage :** Copiez ce prompt dans v0, Lovable, ou tout autre outil de génération UI AI.
> 
> **Important :** Le code généré nécessitera une revue humaine, des tests, et des ajustements pour être production-ready.

---

## 🎯 MASTER PROMPT

```
## Project Context

Create a mobile-first Progressive Web App (PWA) called "TI World Cup" - a friendly World Cup predictions competition for coworkers. No real money involved, purely social and fun.

**Tech Stack:**
- Framework: Vue.js 3 with Composition API + TypeScript
- Styling: Tailwind CSS with custom design tokens
- Icons: Lucide Icons
- State: Pinia
- Backend: Supabase (auth, database, API) - mock the API calls for now

**Design Requirements:**
- Mobile-first (375px-428px primary target)
- Dark mode by default with light mode toggle
- WCAG AA accessibility compliance
- French language UI

---

## Visual Design System

### Color Palette (Dark Mode - Default)
- Background: #0f172a (slate-900)
- Surface/Cards: #1e293b (slate-800)
- Primary: #34d399 (emerald-400)
- Primary Hover: #10b981 (emerald-500)
- Accent/Warning: #f59e0b (amber-500)
- Error: #ef4444 (red-500)
- Text Primary: #f1f5f9 (slate-100)
- Text Muted: #94a3b8 (slate-400)
- Border: #334155 (slate-700)

### Color Palette (Light Mode)
- Background: #ffffff
- Surface/Cards: #f9fafb (gray-50)
- Primary: #10b981 (emerald-500)
- Text Primary: #111827 (gray-900)
- Text Muted: #6b7280 (gray-500)
- Border: #e5e7eb (gray-200)

### Typography
- Font: Inter (fallback: system-ui)
- H1: 32px/700
- H2: 24px/600
- H3: 20px/600
- Body: 16px/400
- Small: 14px/400
- Monospace for scores: JetBrains Mono

### Spacing & Layout
- Border radius: 12px (cards), 8px (buttons, inputs)
- Padding: 16px (mobile standard)
- Touch targets: minimum 44x44px

---

## Screens to Generate

### Screen 1: Login Page

**Purpose:** Magic link authentication (no password)

**Layout (Mobile):**
- Centered vertically
- Logo "TI World Cup" at top (large, with soccer ball icon ⚽)
- Tagline: "Pronostics entre collègues"
- Email input field with label "Votre email professionnel"
- Primary button "Recevoir mon lien magique"
- After submit: success message "📬 Vérifiez votre boîte mail !"

**Interactions:**
- Email validation in real-time (show error if invalid)
- Button disabled until valid email
- Loading spinner on button when submitting
- Success state with checkmark animation

**Code constraints:**
- Create component: LoginPage.vue
- Use v-model for email input
- Add form validation

---

### Screen 2: Profile Setup (First Login)

**Purpose:** New user creates their display name

**Layout (Mobile):**
- Header: "Bienvenue ! 👋"
- Subtitle: "Choisissez votre pseudo pour le classement"
- Input field for pseudo (3-20 chars)
- Real-time availability check with indicator
- Primary button "C'est parti !"

**Interactions:**
- Check pseudo uniqueness as user types (debounced)
- Show ✓ green if available, ✗ red if taken
- Suggest alternatives if taken

---

### Screen 3: Dashboard (Home)

**Purpose:** Overview with quick actions

**Layout (Mobile):**
- Header: Logo left, user pseudo + dark mode toggle right
- Widget 1 "Ma position": Card showing rank (#5) and points (42 pts) - prominent
- Widget 2 "Prochain match": 
  - Two team flags/names (🇫🇷 France vs 🇧🇪 Belgique)
  - Countdown timer (2j 14h 32min) with clock icon
  - Primary CTA button "PRONOSTIQUER"
- Widget 3 "Top 3": Mini leaderboard showing top 3 players with medals 🥇🥈🥉
- Widget 4 "Derniers résultats": Last 2-3 completed matches with scores
- Bottom navigation bar (fixed)

**Bottom Navigation:**
- 4 tabs: Accueil (🏠), Matchs (⚽), Classement (🏆), Profil (👤)
- Active tab highlighted with primary color
- Icons + labels

**Interactions:**
- Pull-to-refresh
- Tap on "Prochain match" → navigate to prediction screen
- Tap on "Ma position" → navigate to leaderboard
- Skeleton loaders during data fetch

---

### Screen 4: Matches List

**Purpose:** Browse all matches of the competition

**Layout (Mobile):**
- Header: "⚽ Matchs"
- Segmented filter: "À venir" | "En cours" | "Terminés"
- Scrollable list of match cards

**Match Card:**
- Team flags and names (🇫🇷 France vs 🇧🇪 Belgique)
- Date and time (21 Jan 21:00)
- Status badge:
  - Orange "À FAIRE" if no prediction yet
  - Green "✓ FAIT" with checkmark if predicted
  - Gray "VERROUILLÉ" if locked
- Countdown if < 24h remaining (⏱️ 2h 30min)

**Interactions:**
- Tap card → navigate to prediction screen
- Filter tabs switch instantly
- Pull-to-refresh

---

### Screen 5: Prediction Screen

**Purpose:** Enter prediction for a match

**Layout (Mobile):**
- Back button in header
- Prominent countdown at top: "⏱️ Verrouillage dans 02:14:32"
  - Red/pulsing if < 1 hour
- Two team sections side by side:
  - Flag (large)
  - Team name
  - Score selector (0-99) with +/- stepper buttons
- Primary CTA: "VALIDER MON PRONOSTIC"
- Below button: "Score exact = 3 pts | Bon résultat = 1 pt"

**If already predicted:**
- Show current prediction pre-filled
- Button text: "MODIFIER"

**If locked:**
- Show prediction (read-only)
- Grayed out, no button
- Message: "Match verrouillé - pronostic non modifiable"

**Interactions:**
- Stepper +/- buttons for score (large touch targets)
- Direct number input also allowed
- Success animation (confetti/checkmark) on save
- Auto-navigate back after 1.5s

---

### Screen 6: Leaderboard

**Purpose:** View rankings

**Layout (Mobile):**
- Header: "🏆 Classement"
- Podium section (top 3):
  - Centered display with medals 🥇🥈🥉
  - Names and points
  - Slightly elevated cards
- Table below:
  - Columns: Rang | Pseudo | Points | Exacts
  - Current user row highlighted (different background color, "★" prefix)
  - Same rank for ties (ex-aequo): 1, 1, 3, 4...
- Footer: "X participants"

**Interactions:**
- Auto-scroll to user's row on load
- Pull-to-refresh
- My row should be visually distinct (e.g., primary color border)

---

### Screen 7: Profile & History

**Purpose:** User profile, stats, and prediction history

**Layout (Mobile):**
- Header: "👤 Mon profil"
- Profile section:
  - Avatar circle with initials
  - Pseudo (tap to edit) with pencil icon
  - Email (read-only, muted)
- Stats cards row:
  - "12 matchs" pronostiqués
  - "75%" de réussite
  - "4 ✓" scores exacts
- History section:
  - Title: "📜 Historique"
  - Filter tabs: Tous | Réussis | Ratés
  - List of prediction cards:
    - "🇫🇷 2-1 🇧🇪" (my prediction)
    - "→ 2-1" (actual result)
    - Points badge: "+3" green (exact), "+1" orange (result), "0" red (wrong)
- Settings section:
  - Dark mode toggle
  - "Déconnexion" button (danger style)

**Interactions:**
- Edit pseudo inline
- Filter predictions
- Dark mode toggle persists to localStorage

---

### Screen 8: Admin - Match Management (Conditional)

**Purpose:** Admin creates/edits matches (only visible to admin users)

**Layout (Mobile):**
- Header: "⚙️ Administration"
- Tab: "Matchs" | "Résultats"
- Matches tab:
  - List of all matches with edit/delete icons
  - FAB button "+" to add new match
- Add/Edit Match modal:
  - Team 1 input (text)
  - Team 2 input (text)
  - Date/time picker
  - Lockout auto-calculated (shown as info)
  - Save/Cancel buttons

---

### Screen 9: Admin - Results Entry

**Purpose:** Admin enters match results

**Layout (Mobile):**
- List of completed matches without results
- Each card shows:
  - Teams
  - Date played
  - "Saisir le résultat" button
- Result entry modal:
  - Team flags and names
  - Score inputs (same stepper as prediction)
  - Warning: "Les points seront calculés automatiquement"
  - Confirm button

---

## Global Components Needed

1. **BottomNavBar.vue** - Fixed bottom navigation with 4 tabs
2. **MatchCard.vue** - Reusable match display card
3. **CountdownTimer.vue** - Live countdown with urgency states
4. **ScoreStepper.vue** - +/- score input (0-99)
5. **LeaderboardRow.vue** - Table row for rankings
6. **PredictionHistoryCard.vue** - History item with result comparison
7. **Toast.vue** - Notification component for success/error messages
8. **SkeletonLoader.vue** - Loading placeholders
9. **DarkModeToggle.vue** - Theme switcher

---

## Important Constraints

DO:
- Use Tailwind CSS utility classes exclusively
- Implement dark mode using Tailwind's `dark:` variant
- Make all interactive elements minimum 44x44px
- Add aria-labels for accessibility
- Use CSS transitions for all state changes (150-300ms)
- Implement skeleton loading states

DO NOT:
- Do not use any CSS-in-JS solutions
- Do not hardcode colors (use CSS variables or Tailwind config)
- Do not create components larger than 200 lines
- Do not skip loading or error states
- Do not use alert() for notifications (use toast component)

---

## File Structure Expected

```
src/
├── components/
│   ├── common/
│   │   ├── BottomNavBar.vue
│   │   ├── CountdownTimer.vue
│   │   ├── ScoreStepper.vue
│   │   ├── Toast.vue
│   │   ├── SkeletonLoader.vue
│   │   └── DarkModeToggle.vue
│   ├── matches/
│   │   ├── MatchCard.vue
│   │   └── MatchList.vue
│   ├── leaderboard/
│   │   ├── Podium.vue
│   │   └── LeaderboardRow.vue
│   └── profile/
│       └── PredictionHistoryCard.vue
├── pages/
│   ├── LoginPage.vue
│   ├── ProfileSetupPage.vue
│   ├── DashboardPage.vue
│   ├── MatchesPage.vue
│   ├── PredictionPage.vue
│   ├── LeaderboardPage.vue
│   ├── ProfilePage.vue
│   └── admin/
│       ├── MatchManagementPage.vue
│       └── ResultsEntryPage.vue
├── stores/
│   ├── auth.ts
│   ├── matches.ts
│   ├── predictions.ts
│   └── leaderboard.ts
└── types/
    └── index.ts
```

---

## Sample Data for Development

```typescript
// Types
interface Match {
  id: string;
  teamHome: string;
  teamAway: string;
  flagHome: string; // emoji
  flagAway: string;
  matchDate: Date;
  lockoutTime: Date;
  scoreHome?: number;
  scoreAway?: number;
  status: 'upcoming' | 'live' | 'finished';
}

interface Prediction {
  id: string;
  matchId: string;
  predictedHome: number;
  predictedAway: number;
  points?: number;
}

interface LeaderboardEntry {
  rank: number;
  oddle: string;
  points: number;
  exactScores: number;
  isCurrentUser: boolean;
}

// Sample matches
const sampleMatches: Match[] = [
  {
    id: '1',
    teamHome: 'France',
    teamAway: 'Belgique',
    flagHome: '🇫🇷',
    flagAway: '🇧🇪',
    matchDate: new Date('2026-01-21T21:00:00'),
    lockoutTime: new Date('2026-01-21T20:00:00'),
    status: 'upcoming'
  },
  {
    id: '2',
    teamHome: 'Allemagne',
    teamAway: 'Espagne',
    flagHome: '🇩🇪',
    flagAway: '🇪🇸',
    matchDate: new Date('2026-01-22T18:00:00'),
    lockoutTime: new Date('2026-01-22T17:00:00'),
    status: 'upcoming'
  }
];

// Sample leaderboard
const sampleLeaderboard: LeaderboardEntry[] = [
  { rank: 1, pseudo: 'Marie', points: 58, exactScores: 7, isCurrentUser: false },
  { rank: 2, pseudo: 'Jean', points: 52, exactScores: 6, isCurrentUser: false },
  { rank: 3, pseudo: 'Paul', points: 48, exactScores: 5, isCurrentUser: false },
  { rank: 4, pseudo: 'Sophie', points: 45, exactScores: 5, isCurrentUser: false },
  { rank: 5, pseudo: 'Alex', points: 42, exactScores: 4, isCurrentUser: true },
  { rank: 5, pseudo: 'Lucas', points: 42, exactScores: 4, isCurrentUser: false },
];
```

---

Now generate the complete Vue.js application with all screens, components, and styling as described above. Start with the core layout (App.vue with router and bottom navigation), then generate each page component.
```

---

## 📋 Instructions d'utilisation

### Pour v0 (Vercel)

1. Allez sur [v0.dev](https://v0.dev)
2. Collez le prompt complet ci-dessus
3. v0 générera du React/Next.js - adaptez pour Vue.js si nécessaire
4. Itérez écran par écran si le résultat est trop générique

### Pour Lovable

1. Allez sur [lovable.dev](https://lovable.dev)
2. Créez un nouveau projet
3. Collez le prompt dans le chat
4. Lovable supporte Vue.js nativement

### Pour GPT-4 / Claude

1. Utilisez ce prompt comme base
2. Demandez écran par écran pour plus de précision
3. Fournissez le contexte des écrans déjà générés

---

## 🔄 Prompts de suivi recommandés

Après génération initiale, utilisez ces prompts pour affiner :

### Améliorer le Dark Mode
```
Improve the dark mode implementation. Ensure all components properly use the dark: variant. The background should be #0f172a, cards #1e293b, and ensure sufficient contrast for all text.
```

### Ajouter les animations
```
Add micro-interactions: 
- Button press: scale(0.98) for 100ms
- Card hover: scale(1.02) with shadow
- Page transitions: fade-in 200ms
- Success action: confetti burst animation
- Countdown urgent state: pulse animation when < 1 hour
```

### Améliorer l'accessibilité
```
Audit and improve accessibility:
- Add aria-labels to all icon buttons
- Ensure focus states are visible (ring-2 ring-offset-2)
- Add skip-link for keyboard navigation
- Verify color contrast meets WCAG AA (4.5:1)
```

### Responsive Desktop
```
Adapt the layout for desktop (1024px+):
- Replace bottom nav with sidebar navigation
- Dashboard: 3-column grid for widgets
- Leaderboard: full table with more columns
- Max-width container: 1280px centered
```

