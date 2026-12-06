import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { CalendarCheck } from 'lucide-react'
import { api } from '../lib/api'
import {
  Badge,
  Card,
  EmptyState,
  PageHeader,
  Spinner,
  appointmentStatusBadge,
  formatDateTime,
} from '../components/ui'
import type { Appointment } from '../types'

export default function AppointmentsPage() {
  const [appointments, setAppointments] = useState<Appointment[] | null>(null)

  useEffect(() => {
    api<Appointment[]>('/me/appointments').then(setAppointments).catch(() => setAppointments([]))
  }, [])

  return (
    <div>
      <PageHeader
        title="Meus agendamentos"
        description="Acompanhe o que a UBS respondeu para cada solicitação (P2)."
      />

      {appointments === null ? (
        <Spinner label="Carregando solicitações…" />
      ) : appointments.length === 0 ? (
        <EmptyState
          title="Nenhuma solicitação de agendamento"
          description="As doses em atraso da carteira podem gerar uma solicitação."
        />
      ) : (
        <div className="space-y-3">
          {appointments.map((appointment) => {
            const badge = appointmentStatusBadge[appointment.status]
            return (
              <Card key={appointment.id} className="p-5">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="flex items-start gap-3">
                    <span className="rounded-xl bg-teal-50 p-2 text-teal-700">
                      <CalendarCheck size={18} />
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-slate-800">
                        {appointment.vaccine ?? 'Vacina'} — {appointment.dose_label ?? ''}
                      </p>
                      <p className="text-xs text-slate-500">
                        {appointment.unit_name ?? 'Unidade'} · solicitado em{' '}
                        {formatDateTime(appointment.requested_at)}
                      </p>
                    </div>
                  </div>
                  <Badge tone={badge.tone}>{badge.label}</Badge>
                </div>

                {appointment.status === 'confirmed' && appointment.scheduled_at ? (
                  <div className="mt-3 rounded-xl bg-emerald-50 px-3.5 py-2.5 text-sm text-emerald-800">
                    <p className="font-medium">Compareça em {formatDateTime(appointment.scheduled_at)}</p>
                    {appointment.unit_address ? (
                      <p className="text-xs text-emerald-700/80">{appointment.unit_address}</p>
                    ) : null}
                  </div>
                ) : null}

                {appointment.status === 'requested' ? (
                  <p className="mt-3 rounded-xl bg-amber-50 px-3.5 py-2.5 text-xs text-amber-800">
                    Aguardando confirmação da UBS. Você receberá uma notificação.
                  </p>
                ) : null}

                {appointment.status === 'refused' ? (
                  <p className="mt-3 rounded-xl bg-rose-50 px-3.5 py-2.5 text-xs text-rose-800">
                    Sem vaga neste momento: {appointment.refusal_reason}
                  </p>
                ) : null}
              </Card>
            )
          })}
        </div>
      )}

      <div className="mt-6 text-xs text-slate-500">
        Abrir uma nova solicitação? Vá para a <Link to="/wallet" className="font-medium text-teal-700 hover:underline">carteira de vacinação</Link>.
      </div>
    </div>
  )
}
