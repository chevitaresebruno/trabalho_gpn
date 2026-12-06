import { useCallback, useEffect, useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { CalendarPlus, CheckCircle2, Syringe } from 'lucide-react'
import { api } from '../lib/api'
import {
  Alert,
  Badge,
  Button,
  Card,
  EmptyState,
  Field,
  Modal,
  PageHeader,
  Select,
  Spinner,
  doseStatusBadge,
  formatDate,
  formatDateTime,
} from '../components/ui'
import type { Unit, VaccinationRecord } from '../types'

export default function WalletPage() {
  const [records, setRecords] = useState<VaccinationRecord[] | null>(null)
  const [units, setUnits] = useState<Unit[]>([])
  const [selectedRecord, setSelectedRecord] = useState<VaccinationRecord | null>(null)
  const [selectedUnit, setSelectedUnit] = useState('')
  const [error, setError] = useState('')
  const [feedback, setFeedback] = useState('')
  const [sending, setSending] = useState(false)

  const load = useCallback(() => {
    api<VaccinationRecord[]>('/me/records').then(setRecords).catch(() => setRecords([]))
    api<Unit[]>('/units').then(setUnits).catch(() => setUnits([]))
  }, [])

  useEffect(load, [load])

  const ordered = useMemo(() => {
    if (!records) return []
    const weight: Record<string, number> = { overdue: 0, due: 1, scheduled: 2, applied: 3 }
    return [...records].sort((a, b) => (weight[a.status] ?? 9) - (weight[b.status] ?? 9))
  }, [records])

  async function submitRequest() {
    if (!selectedRecord || !selectedUnit) return
    setSending(true)
    setError('')
    try {
      await api('/me/appointments', {
        method: 'POST',
        body: JSON.stringify({ record_id: selectedRecord.id, unit_id: Number(selectedUnit) }),
      })
      setSelectedRecord(null)
      setSelectedUnit('')
      setFeedback('Solicitação enviada. A UBS escolhida vai responder e você será notificado.')
      load()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível solicitar o agendamento')
    } finally {
      setSending(false)
    }
  }

  return (
    <div>
      <PageHeader
        title="Carteira de vacinação"
        description="Doses aplicadas, previstas e agendamentos mediados pelo app."
      />

      {feedback ? <div className="mb-4"><Alert tone="success">{feedback}</Alert></div> : null}

      {records === null ? (
        <Spinner label="Carregando carteira…" />
      ) : ordered.length === 0 ? (
        <EmptyState title="Nenhum registro vacinal" />
      ) : (
        <div className="space-y-3">
          {ordered.map((record) => {
            const badge = doseStatusBadge[record.status]
            const canRequest = (record.status === 'overdue' || record.status === 'due') && !record.pending_request
            return (
              <Card key={record.id} className="p-4 sm:p-5">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="flex items-start gap-3">
                    <span className="rounded-xl bg-teal-50 p-2 text-teal-700">
                      <Syringe size={18} />
                    </span>
                    <div>
                      <p className="text-sm font-semibold text-slate-800">{record.vaccine}</p>
                      <p className="text-xs text-slate-500">{record.dose_label}</p>
                      {record.notes ? <p className="mt-1 text-xs text-slate-500">{record.notes}</p> : null}
                    </div>
                  </div>
                  <Badge tone={badge.tone}>{badge.label}</Badge>
                </div>

                <div className="mt-3 flex flex-wrap items-center gap-x-5 gap-y-1 text-xs text-slate-500">
                  {record.applied_on ? <span>Aplicada em {formatDate(record.applied_on)}</span> : null}
                  {record.expected_on ? <span>Prevista para {formatDate(record.expected_on)}</span> : null}
                  {record.status === 'overdue' ? (
                    <span className="font-medium text-rose-600">{record.days_overdue} dias de atraso</span>
                  ) : null}
                  {record.status === 'scheduled' && record.scheduled_at ? (
                    <span className="flex items-center gap-1 font-medium text-emerald-700">
                      <CheckCircle2 size={13} /> {formatDateTime(record.scheduled_at)}
                      {record.unit_name ? ` · ${record.unit_name}` : ''}
                    </span>
                  ) : null}
                  {record.pending_request ? (
                    <span className="rounded-full bg-amber-50 px-2 py-0.5 font-medium text-amber-700">
                      Solicitação em análise pela UBS
                    </span>
                  ) : null}
                </div>

                {canRequest ? (
                  <div className="mt-3 flex justify-end">
                    <Button
                      size="sm"
                      onClick={() => {
                        setSelectedRecord(record)
                        setSelectedUnit('')
                        setError('')
                      }}
                    >
                      <CalendarPlus size={15} /> Solicitar agendamento
                    </Button>
                  </div>
                ) : null}
              </Card>
            )
          })}
        </div>
      )}

      <div className="mt-6 rounded-xl border border-slate-200 bg-white p-4 text-xs text-slate-500">
        Precisa de uma unidade? <Link to="/units" className="font-medium text-teal-700 hover:underline">Veja o mapa</Link>.
      </div>

      <Modal
        open={selectedRecord !== null}
        title="Solicitar agendamento"
        onClose={() => setSelectedRecord(null)}
        footer={
          <>
            <Button variant="ghost" onClick={() => setSelectedRecord(null)}>Cancelar</Button>
            <Button onClick={submitRequest} disabled={!selectedUnit || sending}>
              {sending ? 'Enviando…' : 'Enviar solicitação'}
            </Button>
          </>
        }
      >
        {selectedRecord ? (
          <p className="text-sm text-slate-600">
            {selectedRecord.vaccine} — {selectedRecord.dose_label}. A solicitação será encaminhada à UBS
            escolhida para confirmação de vaga.
          </p>
        ) : null}
        <Field label="Unidade de saúde">
          <Select value={selectedUnit} onChange={(event) => setSelectedUnit(event.target.value)}>
            <option value="">Selecione uma unidade…</option>
            {units.map((unit) => (
              <option key={unit.id} value={unit.id}>
                {unit.name} — {unit.neighborhood}, {unit.city}
              </option>
            ))}
          </Select>
        </Field>
        {error ? <Alert tone="error">{error}</Alert> : null}
      </Modal>
    </div>
  )
}
