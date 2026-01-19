# Project Brief: TI World Cup - Application de Pronostics

## Executive Summary

**TI World Cup** est une application PWA mobile-first permettant aux collègues d'une même entreprise de participer à des compétitions amicales de pronostics sur les matchs de la Coupe du Monde. Sans enjeu financier ni transaction monétaire, l'application vise à renforcer la cohésion d'équipe et l'engagement des collaborateurs autour d'un événement sportif mondial.

Le problème principal adressé est l'absence d'outil simple, moderne et hébergeable en interne pour organiser des pronostics entre collègues sans recourir à des solutions externes complexes ou payantes.

La proposition de valeur clé : une expérience utilisateur fluide sur smartphone avec inscription simplifiée, saisie rapide des pronostics et classement en temps réel.

---

## Problem Statement

### Situation actuelle
Les entreprises souhaitant organiser des concours de pronostics internes lors de grandes compétitions sportives font face à plusieurs obstacles :
- Les solutions existantes sont souvent complexes, payantes, ou orientées paris avec argent réel
- Les outils improvisés (Excel partagé, formulaires) manquent d'interactivité et de convivialité
- L'hébergement sur des plateformes tierces pose des questions de confidentialité des données

### Impact du problème
- Faible participation due à la friction d'utilisation
- Perte de l'aspect ludique et engageant
- Difficultés de mise à jour des classements en temps réel
- Impossibilité de personnaliser l'expérience pour l'entreprise

### Pourquoi maintenant
La prochaine Coupe du Monde représente une opportunité idéale pour déployer une solution maison, moderne et adaptée aux besoins spécifiques de l'entreprise.

---

## Proposed Solution

### Concept
Une Progressive Web App (PWA) légère, mobile-first, permettant de :
- Créer et gérer des ligues privées entre collègues
- Saisir des pronostics sur les matchs
- Suivre les classements en temps réel
- Le tout hébergé sur l'infrastructure de l'entreprise

### Différenciateurs clés
- **Simplicité** : Authentification par magic link (pas de mot de passe à retenir)
- **Souveraineté** : Hébergement sur serveur dédié de l'entreprise
- **Mobile-first** : Expérience optimisée pour smartphone
- **Zéro argent** : Aucune transaction, purement ludique et social

### Pourquoi ça va marcher
- Stack technique moderne et éprouvée (Supabase)
- Périmètre MVP focalisé sur l'essentiel
- Cible utilisateurs bien définie et captive (collègues)

---

## Target Users

### Segment Principal : Le Joueur (Collaborateur)

**Profil :**
- Employé de l'entreprise, tous départements confondus
- Utilise principalement son smartphone personnel
- Intérêt variable pour le football (du fan passionné au participant occasionnel)
- Familier avec les applications mobiles grand public

**Comportements actuels :**
- Participe aux discussions autour des matchs à la machine à café
- Utilise peut-être des solutions de fortune (groupe WhatsApp, Excel)
- Consulte les résultats sur des apps sportives

**Besoins et pain points :**
- Veut participer sans friction (inscription rapide, pas de mot de passe complexe)
- Souhaite voir rapidement le classement et sa position
- A besoin de rappels pour ne pas oublier de pronostiquer
- Veut une interface claire et rapide sur mobile

**Objectifs :**
- S'amuser et se mesurer aux collègues
- Renforcer les liens sociaux au travail
- Peut-être gagner un petit lot ou la reconnaissance des pairs

---

### Segment Secondaire : L'Administrateur de Ligue

**Profil :**
- Souvent un collaborateur motivé qui prend l'initiative d'organiser
- Peut être quelqu'un des RH, de la communication interne, ou simplement un passionné
- À l'aise avec les outils numériques

**Besoins spécifiques :**
- Créer et configurer une ligue facilement
- Inviter les collègues (lien/code d'invitation)
- Gérer les paramètres (règles de points, dates limites)
- Éventuellement saisir/corriger les résultats des matchs

**Objectifs :**
- Offrir une expérience fluide aux participants
- Minimiser le temps de gestion administrative
- Avoir une vue d'ensemble sur la participation

---

## Goals & Success Metrics

### Business Objectives
- Déployer un MVP fonctionnel avant le début de la Coupe du Monde
- Atteindre un taux d'adoption de 70%+ parmi les collaborateurs invités
- Créer un outil réutilisable pour les compétitions futures (Euro, etc.)

### User Success Metrics
- Temps moyen pour s'inscrire et faire son premier pronostic < 2 minutes
- Taux de pronostics complétés par match > 80% des inscrits
- Score NPS (Net Promoter Score) > 40 auprès des utilisateurs

### Key Performance Indicators (KPIs)
- **Taux d'activation** : % d'invités qui créent un compte et font au moins 1 pronostic
- **Taux de rétention** : % de joueurs actifs tout au long de la compétition
- **Engagement** : Nombre moyen de connexions par utilisateur par semaine
- **Satisfaction** : Feedback qualitatif post-compétition

---

## MVP Scope

### Core Features (Must Have)

- **Authentification Magic Link** : Inscription/connexion par email avec lien magique, zéro mot de passe
- **Ligue unique** : Une seule ligue partagée par tous les joueurs (pas de multi-ligues MVP)
- **Liste des matchs** : Affichage du calendrier des matchs avec dates et horaires
- **Saisie de pronostics** : Interface simple pour entrer le score exact de chaque match
- **Verrouillage automatique** : Blocage des pronostics 1h avant le coup d'envoi de chaque match
- **Calcul des points** : Scoring automatique - 3 pts score exact, 1 pt bon résultat (1N2), ex-æquo acceptés
- **Interface admin** : Saisie manuelle des résultats des matchs par l'administrateur
- **Classement** : Tableau des scores mis à jour après saisie des résultats
- **Responsive mobile-first** : Interface optimisée smartphone, fonctionnelle desktop

### Out of Scope for MVP

- Notifications push natives
- Intégration API temps réel pour les résultats (saisie manuelle admin)
- Multi-ligues (une seule ligue partagée)
- Système de badges/achievements
- Chat ou commentaires entre joueurs
- Statistiques avancées et historiques
- Mode hors-ligne complet
- Application native (iOS/Android)
- Système de tie-breaker (ex-æquo acceptés)

### MVP Success Criteria

Le MVP sera considéré comme réussi si :
1. Les utilisateurs peuvent s'inscrire et pronostiquer sans assistance
2. Le classement se met à jour correctement après saisie des résultats
3. L'application est stable et performante sur les smartphones courants
4. Au moins 30 joueurs participent activement à une ligue de test

---

## Post-MVP Vision

### Phase 2 Features
- Import automatique des matchs et résultats via API externe (football-data.org ou similaire)
- Notifications par email pour rappels de pronostics
- Multi-ligues : un utilisateur peut rejoindre plusieurs ligues
- Statistiques détaillées (meilleur pronostiqueur par phase, historique personnel)

### Long-term Vision (1-2 ans)
- Support de multiples compétitions (Euro, Ligue des Champions, etc.)
- Personnalisation de la marque (logo entreprise, couleurs)
- Application PWA installable avec notifications push
- Mode "Championnat" pour les ligues domestiques
- Gamification avancée (badges, streaks, défis)

### Expansion Opportunities
- Version white-label pour d'autres entreprises
- Intégration avec outils de communication interne (Slack, Teams)
- Module d'organisation de watch parties

---

## Technical Considerations

### Platform Requirements
- **Target Platforms** : PWA (Progressive Web App) accessible via navigateur mobile et desktop
- **Browser Support** : Chrome, Safari, Firefox, Edge (versions récentes)
- **Performance** : Temps de chargement initial < 3s, interactions < 100ms

### Technology Preferences
- **Frontend** : Framework JavaScript moderne (React, Vue, ou Svelte - à confirmer)
- **Backend** : Supabase (BaaS) pour authentification, base de données, API
- **Database** : PostgreSQL (via Supabase)
- **Hosting** : Serveur dédié de l'entreprise (Docker recommandé)

### Architecture Considerations
- **Repository Structure** : Monorepo recommandé (frontend + configurations)
- **Service Architecture** : Serverless via Supabase Edge Functions si besoin
- **Integration Requirements** : API REST Supabase, potentiellement API football externe en Phase 2
- **Security/Compliance** : RGPD basique (consentement, données minimales, droit à l'effacement)

---

## Constraints & Assumptions

### Constraints
- **Budget** : Minimal - utilisation des tiers gratuits/open source autant que possible
- **Timeline** : MVP opérationnel avant le début de la Coupe du Monde
- **Resources** : Développement principalement assisté par IA, validation humaine
- **Technical** : Hébergement sur infrastructure existante de l'entreprise

### Key Assumptions
- Les utilisateurs ont accès à un smartphone avec navigateur moderne
- L'entreprise dispose d'un serveur capable d'héberger une application Docker
- Supabase free tier suffisant pour ~50 utilisateurs
- Les administrateurs acceptent de saisir manuellement les résultats au départ
- Les utilisateurs préfèrent une authentification sans mot de passe
- Une seule ligue suffit pour le MVP (multi-ligues en Phase 2)

---

## Risks & Open Questions

### Key Risks
- **Adoption insuffisante** : Risque que les collaborateurs ne s'engagent pas → Mitigation : communication interne, lot symbolique pour le gagnant
- **Timing serré** : Risque de ne pas être prêt pour le début de la compétition → Mitigation : scope MVP strict, priorisation agressive
- **Fiabilité Supabase** : Dépendance à un service externe → Mitigation : monitoring, plan de backup
- **Saisie manuelle des résultats** : Charge pour l'admin, risque d'erreurs → Mitigation : interface de saisie simple, vérification

### Open Questions (RÉSOLUES)
- ✅ **Type de pronostic** : Combinaison score exact + 1N2
- ✅ **Barème de points** : 3 pts score exact, 1 pt bon résultat (1N2)
- ✅ **Tie-breakers** : Pas de départage, ex-æquo acceptés
- ✅ **Ligues** : Une seule ligue pour le MVP
- ✅ **Verrouillage** : 1h avant le coup d'envoi de chaque match (heure locale du match)
- ✅ **Saisie des résultats** : Manuelle par admin via interface dédiée

### Questions restantes
- Y a-t-il des contraintes spécifiques du SI de l'entreprise pour l'hébergement ?

### Areas Needing Further Research
- Comparatif des API football gratuites/abordables pour la Phase 2
- Benchmark des PWA similaires pour inspiration UX
- Règles RGPD spécifiques applicables (données employés)
- Capacités exactes du serveur d'hébergement cible

---

## Appendices

### A. Research Summary
*À compléter si des recherches utilisateur ou études de marché sont disponibles.*

### B. Stakeholder Input
*À compléter avec les retours des parties prenantes (RH, direction, IT).*

### C. References
- [Supabase Documentation](https://supabase.com/docs)
- [PWA Best Practices](https://web.dev/progressive-web-apps/)
- Contexte initial : `bmad/context/brief.md`

---

## Next Steps

### Immediate Actions
1. Valider ce Project Brief avec les parties prenantes
2. Répondre aux questions ouvertes (type de pronostic, barème de points, etc.)
3. Confirmer les contraintes d'hébergement avec l'équipe IT
4. Lancer la création du PRD détaillé

### PM Handoff

Ce Project Brief fournit le contexte complet pour **TI World Cup**. Veuillez démarrer en 'PRD Generation Mode', examiner le brief en détail pour travailler avec l'utilisateur à créer le PRD section par section selon le template, en demandant les clarifications nécessaires ou en suggérant des améliorations.

