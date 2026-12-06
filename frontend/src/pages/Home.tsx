import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import {
  AlertTriangle,
  ArrowRight,
  CalendarCheck,
  MapPin,
  Megaphone,
  Syringe,
} from 'lucide-react'
import { api } from '../lib/api'
import { useAuth } from '../lib/auth'
import { Badge, Card, PageHeader, Spinner, campaignStatusBadge, formatDate } from '../components/ui'
import type { Campaign, NotificationItem, VaccinationRecord } from '../types'

export default function HomePage() {
  const { user } = useAuth()
  const [records, setRecords] = useState<VaccinationRecord[] | null>(null)
  const [campaigns, setCampaigns] = useState<Campaign[]>([])
  const [notifications, setNotifications] = useState<NotificationItem[]>([])

  useEffect(() => {
    api<VaccinationRecord[]>('/me/records').then(setRecords).catch(() => setRecords([]))
    api<Campaign[]>('/campaigns').then(setCampaigns).catch(() => setCampaigns([]))
    api<NotificationItem[]>('/me/notifications').then(setNotifications).catch(() => setNotifications([]))
  }, [])

  const overdue = records?.filter((record) => record.status === 'overdue') ?? []
  const due = records?.filter((record) => record.status === 'due') ?? []
  const scheduled = records?.filter((record) => record.status === 'scheduled') ?? []
  const unread = notifications.filter((item) => !item.read).length
  const activeCampaigns = campaigns.filter((campaign) => campaign.status === 'active')

  return (
    <div>
      <PageHeader
        title={`Olá, ${user?.name?.split(' ')[0] ?? 'cidadão'}`}
        description="Seu painel de saúde no Cidadão Digital."
      />

      {overdue.length > 0 ? (
        <Link to="/wallet" className="mb-5 block">
          <div className="flex items-center gap-3 rounded-2xl border border-rose-200 bg-rose-50 px-4 py-3.5 text-rose-800">
            <AlertTriangle size={20} />
            <div className="flex-1">
              <p className="text-sm font-semibold">
                {overdue.length} dose{overdue.length > 1 ? 's' : ''} em atraso
              </p>
              <p className="text-xs text-rose-700/80">
                Toque para revisar sua carteira e solicitar um agendamento.
              </p>
            </div>
            <ArrowRight size={16} />
          </div>
        </Link>
      ) : null}

      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        <Link to="/wallet">
          <Card className="h-full p-4 transition hover:border-teal-300">
            <Syringe size={18} className="text-teal-700" />
            <p className="mt-3 text-2xl font-semibold text-slate-900">{overdue.length}</p>
            <p className="text-xs text-slate-500">doses em atraso</p>
          </Card>
        </Link>
        <Link to="/appointments">
          <Card className="h-full p-4 transition hover:border-teal-300">
            <CalendarCheck size={18} className="text-teal-700" />
            <p className="mt-3 text-2xl font-semibold text-slate-900">
              {scheduled[0]?.scheduled_at ? formatDate(scheduled[0].scheduled_at.slice(0, 10)) : '—'}
            </p>
            <p className="text-xs text-slate-500">próxima dose agendada</p>
          </Card>
        </Link>
        <Link to="/campaigns">
          <Card className="h-full p-4 transition hover:border-teal-300">
            <Megaphone size={18} className="text-teal-700" />
            <p className="mt-3 text-2xl font-semibold text-slate-900">{activeCampaigns.length}</p>
            <p className="text-xs text-slate-500">campanhas ativas</p>
          </Card>
        </Link>
        <Link to="/notifications">
          <Card className="h-full p-4 transition hover:border-teal-300">
            <span className="relative inline-flex">
              <Megaphone size={18} className="text-teal-700" />
              {unread > 0 ? (
                <span className="absolute -right-1 -top-1 h-2 w-2 rounded-full bg-rose-500" />
              ) : null}
            </span>
            <p className="mt-3 text-2xl font-semibold text-slate-900">{unread}</p>
            <p className="text-xs text-slate-500">alertas não lidos</p>
          </Card>
        </Link>
      </div>

      <div className="mt-6 grid gap-4 md:grid-cols-2">
        <Card className="p-5">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-semibold text-slate-800">Acesso rápido</h2>
          </div>
          <div className="mt-4 space-y-2">
            <Link
              to="/units"
              className="flex items-center justify-between rounded-xl border border-slate-200 px-3.5 py-3 text-sm hover:border-teal-300 hover:bg-teal-50/40"
            >
              <span className="flex items-center gap-2.5">
                <MapPin size={16} className="text-teal-700" /> Encontrar UBS ou UPA no mapa
              </span>
              <ArrowRight size={15} className="text-slate-400" />
            </Link>
            <Link
              to="/wallet"
              className="flex items-center justify-between rounded-xl border border-slate-200 px-3.5 py-3 text-sm hover:border-teal-300 hover:bg-teal-50/40"
            >
              <span className="flex items-center gap-2.5">
                <Syringe size={16} className="text-teal-700" /> Ver carteira de vacinação
              </span>
              <ArrowRight size={15} className="text-slate-400" />
            </Link>
            <Link
              to="/campaigns"
              className="flex items-center justify-between rounded-xl border border-slate-200 px-3.5 py-3 text-sm hover:border-teal-300 hover:bg-teal-50/40"
            >
              <span className="flex items-center gap-2.5">
                <Megaphone size={16} className="text-teal-700" /> Campanhas de vacinação
              </span>
              <ArrowRight size={15} className="text-slate-400" />
            </Link>
          </div>
        </Card>

        <Card className="p-5">
          <h2 className="text-sm font-semibold text-slate-800">Campanhas em destaque</h2>
          {campaigns.length === 0 ? (
            <div className="mt-3">
              <Spinner label="Carregando campanhas…" />
            </div>
          ) : (
            <ul className="mt-3 space-y-3">
              {campaigns.slice(0, 3).map((campaign) => {
                const badge = campaignStatusBadge[campaign.status]
                return (
                  <li key={campaign.id} className="rounded-xl border border-slate-200 p-3">
                    <div className="flex items-start justify-between gap-2">
                      <p className="text-sm font-medium text-slate-800">{campaign.name}</p>
                      <Badge tone={badge.tone}>{badge.label}</Badge>
                    </div>
                    <p className="mt-1 text-xs text-slate-500">
                      {campaign.vaccine} · até {formatDate(campaign.ends_on)}
                    </p>
                  </li>
                )
              })}
            </ul>
          )}
        </Card>
      </div>

      {due.length > 0 ? (
        <p className="mt-6 text-xs text-slate-500">
          Você também tem {due.length} dose{due.length > 1 ? 's' : ''} com janela aberta (sem atraso).
        </p>
      ) : null}
    </div>
  )
}
