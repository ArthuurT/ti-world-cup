// ============================================
// TI World Cup - TypeScript Types
// ============================================

// Match status enum
export type MatchStatus = 'upcoming' | 'live' | 'finished'

// Profile model
export interface Profile {
  id: string
  user_id: string
  pseudo: string
  avatar_url: string | null
  is_admin: boolean
  created_at: string
  updated_at: string
}

// Match model
export interface Match {
  id: string
  team_home: string
  team_away: string
  flag_home: string
  flag_away: string
  match_date: string
  lockout_time: string
  score_home: number | null
  score_away: number | null
  status: MatchStatus
  created_at: string
  created_by: string
}

// Prediction model
export interface Prediction {
  id: string
  user_id: string
  match_id: string
  predicted_home: number
  predicted_away: number
  points: number | null
  created_at: string
  updated_at: string
}

// Prediction with match relation
export interface PredictionWithMatch extends Prediction {
  match: Match
}

// Leaderboard entry (from view)
export interface LeaderboardEntry {
  rank: number
  user_id: string
  pseudo: string
  avatar_url: string | null
  total_points: number
  exact_scores: number
  correct_results: number
  predictions_count: number
  is_current_user?: boolean
}

// API Error type
export interface ApiError {
  code: string
  message: string
  details?: Record<string, unknown>
  hint?: string
}

