import { useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { ArrowLeft, Clock, MapPin, MessageSquareWarning } from 'lucide-react'
import { api } from '../lib/api'
import { useAuth } from '../lib/auth'
import {
  Alert,
  Badge,
  Button,
  Card,
  Field,
  Modal,
  PageHeader,
  Spinner,
  Textarea,
  formatDateTime,
} from '../components/ui'
import type { Unit } from '../types'

export default function UnitDetailPage() {
  const { unitId } = useParams()
  const { user } = useAuth()
  const [unit, setUnit] = useState<Unit | null>(null)
  const [error, setError] = useState('')
  const [reportOpen, setReportOpen] = useState(false)
  const [description, setDescription] = useState('')
  const [sending, setSending] = useState(false)
  const [feedback, setFeedback] = useState('')

  useEffect(() => {
    setUnit(null)
    api<Unit>(`/units/${unitId}`)
      .then(setUnit)
      .catch((err) => setError(err instanceof Error ? err.message : 'Unidade não encontrada'))
  }, [unitId])

  async function submitReport() {
    if (!unit) return
    setSending(true)
    setFeedback('')
    try {
      await api('/me/issues', {
        method: 'POST',
        body: JSON.stringify({ unit_id: unit.id, description }),
      })
      setReportOpen(false)
      setDescription('')
      setFeedback('Reporte enviado para a curadoria. Você será avisado quando for tratado.')
    } catch (err) {
      setFeedback(err instanceof Error ? err.message : 'Não foi possível enviar o reporte')
    } finally {
      setSending(false)
    }
  }

  if (!unit) {
    return (
      <div>
        <Link to="/units" className="mb-4 inline-flex items-center gap-1.5 text-sm text-slate-500">
          <ArrowLeft size={15} /> Voltar ao mapa
        </Link>
        {error ? <Alert tone="error">{error}</Alert> : <Spinner label="Carregando unidade…" />}
      </div>
    )
  }

  return (
    <div>
      <Link to="/units" className="mb-4 inline-flex items-center gap-1.5 text-sm text-slate-500 hover:text-slate-700">
        <ArrowLeft size={15} /> Voltar ao mapa
      </Link>

      <PageHeader
        title={unit.name}
        description={`${unit.neighborhood} · ${unit.city}`}
        actions={
          user?.role === 'citizen' ? (
            <Button variant="secondary" onClick={() => setReportOpen(true)}>
              <MessageSquareWarning size={16} /> Reportar inconsistência
            </Button>
          ) : null
        }
      />

      {feedback ? <div className="mb-4"><Alert tone="success">{feedback}</Alert></div> : null}

      <div className="grid gap-4 md:grid-cols-3">
        <Card className="p-5 md:col-span-2">
          <div className="flex flex-wrap items-center gap-2">
            <Badge tone={unit.type === 'upa' ? 'rose' : 'emerald'}>{unit.type.toUpperCase()}</Badge>
            <Badge tone="slate">Fonte: {unit.source.toUpperCase()}</Badge>
            {unit.published ? <Badge tone="emerald">Publicada</Badge> : <Badge tone="rose">Despublicada</Badge>}
          </div>
          <dl className="mt-4 space-y-3 text-sm">
            <div className="flex items-start gap-2.5">
              <MapPin size={16} className="mt-0.5 text-teal-700" />
              <div>
                <dt className="text-slate-500">Endereço</dt>
                <dd className="text-slate-800">
                  {unit.address || '—'}
                  {unit.neighborhood ? `, ${unit.neighborhood}` : ''} — {unit.city}
                </dd>
              </div>
            </div>
            <div className="flex items-start gap-2.5">
              <Clock size={16} className="mt-0.5 text-teal-700" />
              <div>
                <dt className="text-slate-500">Funcionamento</dt>
                <dd className="text-slate-800">{unit.opening_hours}</dd>
              </div>
            </div>
          </dl>
          <div className="mt-4">
            <p className="text-xs font-medium uppercase tracking-wide text-slate-500">Serviços</p>
            <div className="mt-2 flex flex-wrap gap-1.5">
              {unit.services.map((service) => (
                <span key={service} className="rounded-full bg-teal-50 px-2.5 py-1 text-xs text-teal-800">
                  {service}
                </span>
              ))}
            </div>
          </div>
        </Card>

        <Card className="p-5 text-sm">
          <h2 className="text-sm font-semibold text-slate-800">Sobre os dados</h2>
          <p className="mt-2 text-xs leading-relaxed text-slate-500">
            Esta unidade foi publicada pelo ciclo de ingestão do módulo Saúde. A última
            sincronização com as fontes oficiais ocorreu em:
          </p>
          <p className="mt-2 text-sm font-medium text-slate-700">{formatDateTime(unit.last_sync_at)}</p>
          <p className="mt-4 text-xs leading-relaxed text-slate-500">
            Coordenadas: {unit.latitude.toFixed(5)}, {unit.longitude.toFixed(5)}
          </p>
          <p className="mt-2 text-xs leading-relaxed text-slate-500">
            Encontrou algo errado? Cidadãos podem enviar um reporte que cai na fila de
            curadoria e é tratado pela equipe de dados.
          </p>
        </Card>
      </div>

      <Modal
        open={reportOpen}
        title="Reportar inconsistência"
        onClose={() => setReportOpen(false)}
        footer={
          <>
            <Button variant="ghost" onClick={() => setReportOpen(false)}>Cancelar</Button>
            <Button onClick={submitReport} disabled={sending || description.trim().length < 10}>
              {sending ? 'Enviando…' : 'Enviar reporte'}
            </Button>
          </>
        }
      >
        <Field label="O que está incorreto?" hint="Mínimo de 10 caracteres. Ex.: horário, endereço, serviço indisponível.">
          <Textarea
            value={description}
            onChange={(event) => setDescription(event.target.value)}
            placeholder="Descreva a divergência encontrada nesta unidade…"
          />
        </Field>
      </Modal>
    </div>
  )
}
