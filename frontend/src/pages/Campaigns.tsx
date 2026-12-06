import { useEffect, useState } from 'react'
import { Megaphone } from 'lucide-react'
import { api } from '../lib/api'
import {
  Badge,
  Card,
  EmptyState,
  PageHeader,
  Spinner,
  campaignStatusBadge,
  formatDate,
} from '../components/ui'
import type { Campaign } from '../types'

export default function CampaignsPage() {
  const [campaigns, setCampaigns] = useState<Campaign[] | null>(null)

  useEffect(() => {
    api<Campaign[]>('/campaigns').then(setCampaigns).catch(() => setCampaigns([]))
  }, [])

  return (
    <div>
      <PageHeader
        title="Campanhas de vacinação"
        description="Campanhas publicadas pela SESA-ES e sincronizadas pelo backend de Saúde."
      />

      {campaigns === null ? (
        <Spinner label="Carregando campanhas…" />
      ) : campaigns.length === 0 ? (
        <EmptyState title="Nenhuma campanha publicada" />
      ) : (
        <div className="grid gap-3 md:grid-cols-2">
          {campaigns.map((campaign) => {
            const badge = campaignStatusBadge[campaign.status]
            return (
              <Card key={campaign.id} className="p-5">
                <div className="flex items-start justify-between gap-3">
                  <div className="flex items-center gap-2.5">
                    <span className="rounded-xl bg-teal-50 p-2 text-teal-700">
                      <Megaphone size={17} />
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-slate-800">{campaign.name}</p>
                      <p className="text-xs text-slate-500">{campaign.vaccine}</p>
                    </div>
                  </div>
                  <Badge tone={badge.tone}>{badge.label}</Badge>
                </div>
                <p className="mt-3 text-xs leading-relaxed text-slate-600">
                  <span className="font-medium text-slate-700">Público-alvo:</span>{' '}
                  {campaign.target_group || 'livre'}
                </p>
                <p className="mt-1 text-xs text-slate-500">
                  Período: {formatDate(campaign.starts_on)} até {formatDate(campaign.ends_on)}
                </p>
                {campaign.unit_name ? (
                  <p className="mt-1 text-xs text-slate-500">Unidade de referência: {campaign.unit_name}</p>
                ) : null}
              </Card>
            )
          })}
        </div>
      )}
    </div>
  )
}
