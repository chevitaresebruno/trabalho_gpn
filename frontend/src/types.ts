export type Role = 'citizen' | 'staff' | 'ubs'

export interface User {
  id: number
  name: string
  email: string
  role: Role
  birth_date: string | null
  ubs_id: number | null
  ubs_name: string | null
}

export interface Unit {
  id: number
  name: string
  type: 'ubs' | 'upa'
  address: string
  neighborhood: string
  city: string
  latitude: number
  longitude: number
  services: string[]
  opening_hours: string
  published: boolean
  source: string
  last_sync_at: string | null
}

export interface Campaign {
  id: number
  name: string
  vaccine: string
  target_group: string
  starts_on: string
  ends_on: string
  status: 'scheduled' | 'active' | 'ended'
  unit_id: number | null
  unit_name: string | null
  source: string
}

export type DoseStatus = 'applied' | 'scheduled' | 'overdue' | 'due'

export interface VaccinationRecord {
  id: number
  vaccine: string
  dose_label: string
  expected_on: string | null
  applied_on: string | null
  notes: string
  status: DoseStatus
  days_overdue: number
  scheduled_at: string | null
  unit_name: string | null
  pending_request: boolean
  pending_since: string | null
}

export type AppointmentStatus = 'requested' | 'confirmed' | 'refused'

export interface Appointment {
  id: number
  status: AppointmentStatus
  requested_at: string
  scheduled_at: string | null
  refusal_reason: string | null
  unit_id: number
  unit_name: string | null
  unit_address: string | null
  record_id: number
  vaccine: string | null
  dose_label: string | null
  citizen_name: string | null
}

export interface NotificationItem {
  id: number
  kind: string
  title: string
  body: string
  payload: Record<string, unknown>
  read: boolean
  created_at: string
}

export interface Issue {
  id: number
  origin: 'citizen' | 'ingestion'
  description: string
  status: 'open' | 'resolved'
  resolution_note: string | null
  created_at: string
  resolved_at: string | null
  unit_id: number | null
  unit_name: string | null
  campaign_id: number | null
  campaign_name: string | null
  citizen_name: string | null
}

export interface IngestionRun {
  id: number
  source: string
  status: 'success' | 'failed'
  started_at: string
  finished_at: string | null
  units_upserted: number
  campaigns_upserted: number
  issues_created: number
  notifications_created: number
  error: string | null
}

export interface Overview {
  units: number
  published_units: number
  open_issues: number
  pending_requests: number
  active_campaigns: number
  citizens: number
  overdue_records: number
  last_run: IngestionRun | null
}

export interface LoginResponse {
  access_token: string
  token_type: string
  user: User
}
