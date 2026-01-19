Contexte projet (à utiliser pour produire project-brief.md)

## Vision / But
Créer une application PWA mobile-first pour permettre à des collègues d’une même entreprise de faire des pronostics sur les matchs de la Coupe du Monde.
Il ne s’agit pas de paris en argent réel : aucune transaction, aucun gain financier.

## Objectifs
- Compétition amicale entre collègues
- Classement en temps réel (ou le plus proche possible du temps réel)
- Expérience très simple sur smartphone (inscription, pronostic, classement)

## Utilisateurs
- Collègues d’une même entreprise
- Jusqu’à 50 joueurs maximum
- Utilisation majoritairement sur smartphone

## Rôles
- Joueur : rejoint une ligue, fait ses pronostics, consulte matchs et classement
- Administrateur de ligue : crée/configure une ligue, invite/ajoute des joueurs, gère certains paramètres

## Contraintes techniques
- PWA mobile-first
- Authentification simple : email + lien magique (magic link) ou équivalent
- Hébergement simple sur serveur dédié de l’entreprise
- Backend léger : Supabase (auth + base de données)
- Conformité RGPD basique (données minimales, transparence, suppression possible)

## Hypothèses / éléments à clarifier (si nécessaire)
- Comment les matchs et résultats sont fournis (manuel par admin au départ ? import ? API plus tard ?)
- Type de pronostic (score exact, 1N2, ou les deux)
- Règles de points (barème) et tie-breakers
- Gestion des ligues : une seule ligue ou plusieurs ligues privées (codes/liens d’invitation)
- Fuseau horaire et verrouillage des pronostics à l’heure du coup d’envoi
