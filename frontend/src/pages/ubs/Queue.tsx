import { useCallback, useEffect, useState } from 'react'
import { CalendarCheck, CalendarX, Inbox } from 'lucide-react'
import { api } from '../../lib/api'
import { useAuth } from '../../lib/auth'
import {
  Alert,
  Badge,
  Button,
  Card,
  EmptyState,
  Field,
  Input,
  Modal,
  PageHeader,
  Spinner,
  Textarea,
  appointmentStatusBadge,
  cx,
  formatDateTime,
} from '../../components/ui'
import type { Appointment } from '../../types'

type Filter = 'requested' | 'confirmed' | 'refused' | 'all'

const filters: Array<{ value: Filter; label: string }> = [
  { value: 'requested', label: 'Pendentes' },
  { value: 'confirmed', label: 'Confirmados' },
  { value: 'refused', label: 'Sem vaga' },
  { value: 'all', label: 'Todas' },
]

function defaultSchedule(): string {
  const date = new Date()
  date.setDate(date.getDate() + 1)
  date.setHours(9, 0, 0, 0)
  const offset = date.getTimezoneOffset()
  const local = new Date(date.getTime() - offset * 60000)
  return local.toISOString().slice(0, 16)
}

export default function UbsQueuePage() {
  const { user } = useAuth()
  const [filter, setFilter] = useState<Filter>('requested')
  const [requests, setRequests] = useState<Appointment[] | null>(null)
  const [confirming, setConfirming] = useState<Appointment | null>(null)
  const [refusing, setRefusing] = useState<Appointment | null>(null)
  const [scheduledAt, setScheduledAt] = useState(defaultSchedule())
  const [reason, setReason] = useState('')
  const [sending, setSending] = useState(false)
  const [error, setError] = useState('')
  const [feedback, setFeedback] = useState('')

  const load = useCallback(() => {
    setRequests(null)
    const query = filter === 'all' ? '' : `?status=${filter}`
    api<Appointment[]>(`/ubs/requests${query}`)
      .then(setRequests)
      .catch(() => setRequests([]))
  }, [filter])

  useEffect(load, [load])

  async function confirm() {
    if (!confirming) return
    setSending(true)
    setError('')
    try {
      await api(`/ubs/requests/${confirming.id}/confirm`, {
        method: 'POST',
        body: JSON.stringify({ scheduled_at: scheduledAt }),
      })
      setConfirming(null)
      setFeedback('Agendamento confirmado. O cidadão foi notificado.')
      load()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Falha ao confirmar')
    } finally {
      setSending(false)
    }
  }

  async function refuse() {
    if (!refusing) return
    setSending(true)
    setError('')
    try {
      await api(`/ubs/requests/${refusing.id}/refuse`, {
        method: 'POST',
        body: JSON.stringify({ reason }),
      })
      setRefusing(null)
      setReason('')
      setFeedback('Recusa registrada. O cidadão foi notificado e pode tentar outra unidade.')
      load()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Falha ao recusar')
    } finally {
      setSending(false)
    }
  }

  return (
    <div>
      <PageHeader
        title="Fila de agendamentos"
        description={`Solicitações mediadas pelo app para ${user?.ubs_name ?? 'sua unidade'}.`}
      />

      {feedback ? <div className="mb-4"><Alert tone="success">{feedback}</Alert></div> : null}

      <div className="mb-4 flex flex-wrap gap-1 rounded-xl bg-slate-100 p-1 sm:w-fit">
        {filters.map((item) => (
          <button
            key={item.value}
            type="button"
            onClick={() => setFilter(item.value)}
            className={cx(
              'rounded-lg px-3 py-1.5 text-sm transition',
              filter === item.value
                ? 'bg-white font-medium text-slate-800 shadow-sm'
                : 'text-slate-500 hover:text-slate-700',
            )}
          >
            {item.label}
          </button>
        ))}
      </div>

      {requests === null ? (
        <Spinner label="Carregando solicitações…" />
      ) : requests.length === 0 ? (
        <EmptyState title="Nenhuma solicitação nesta aba" description="A fila está em dia." />
      ) : (
        <div className="space-y-2.5">
          {requests.map((request) => {
            const badge = appointmentStatusBadge[request.status]
            return (
              <Card key={request.id} className="p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="flex items-start gap-3">
                    <span className="rounded-xl bg-teal-50 p-2 text-teal-700">
                      <Inbox size={17} />
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-slate-800">
                        {request.vaccine} — {request.dose_label}
                      </p>
                      <p className="text-xs text-slate-500">
                        {request.citizen_name ?? 'Cidadão'} · solicitado em{' '}
                        {formatDateTime(request.requested_at)}
                      </p>
                      {request.status === 'confirmed' && request.scheduled_at ? (
                        <p className="mt-1 text-xs font-medium text-emerald-700">
                          Agendado para {formatDateTime(request.scheduled_at)}
                        </p>
                      ) : null}
                      {request.status === 'refused' && request.refusal_reason ? (
                        <p className="mt-1 text-xs text-rose-700">Motivo: {request.refusal_reason}</p>
                      ) : null}
                    </div>
                  </div>
                  <div className="flex items-center gap-2">
                    <Badge tone={badge.tone}>{badge.label}</Badge>
                    {request.status === 'requested' ? (
                      <>
                        <Button
                          size="sm"
                          onClick={() => {
                            setConfirming(request)
                            setScheduledAt(defaultSchedule())
                            setError('')
                          }}
                        >
                          <CalendarCheck size={14} /> Confirmar
                        </Button>
                        <Button
                          size="sm"
                          variant="secondary"
                          onClick={() => {
                            setRefusing(request)
                            setReason('')
                            setError('')
                          }}
                        >
                          <CalendarX size={14} /> Recusar
                        </Button>
                      </>
                    ) : null}
                  </div>
                </div>
              </Card>
            )
          })}
        </div>
      )}

      <Modal
        open={confirming !== null}
        title="Confirmar agendamento"
        onClose={() => setConfirming(null)}
        footer={
          <>
            <Button variant="ghost" onClick={() => setConfirming(null)}>Cancelar</Button>
            <Button onClick={confirm} disabled={sending}>
              {sending ? 'Confirmando…' : 'Confirmar vaga'}
            </Button>
          </>
        }
      >
        <p className="text-sm text-slate-600">
          {confirming?.vaccine} — {confirming?.dose_label} para {confirming?.citizen_name}.
        </p>
        <Field label="Data e hora na unidade">
          <Input
            type="datetime-local"
            value={scheduledAt}
            onChange={(event) => setScheduledAt(event.target.value)}
          />
        </Field>
        {error ? <Alert tone="error">{error}</Alert> : null}
      </Modal>

      <Modal
        open={refusing !== null}
        title="Registrar recusa (sem vaga)"
        onClose={() => setRefusing(null)}
        footer={
          <>
            <Button variant="ghost" onClick={() => setRefusing(null)}>Cancelar</Button>
            <Button variant="danger" onClick={refuse} disabled={sending || reason.trim().length < 3}>
              {sending ? 'Registrando…' : 'Confirmar recusa'}
            </Button>
          </>
        }
      >
        <Field label="Motivo informado ao cidadão" hint="Aparece na notificação e no acompanhamento do cidadão.">
          <Textarea
            value={reason}
            onChange={(event) => setReason(event.target.value)}
            placeholder="Ex.: agenda sem vagas nesta semana; nova janela prevista para a próxima remessa."
          />
        </Field>
        {error ? <Alert tone="error">{error}</Alert> : null}
      </Modal>
    </div>
  )
}
