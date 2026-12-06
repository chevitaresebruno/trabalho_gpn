import { useCallback, useEffect, useState } from 'react'
import { CheckCheck } from 'lucide-react'
import { api } from '../../lib/api'
import {
  Alert,
  Badge,
  Button,
  Card,
  EmptyState,
  Field,
  Modal,
  PageHeader,
  Spinner,
  Textarea,
  cx,
  formatDateTime,
} from '../../components/ui'
import type { Issue } from '../../types'

type Filter = 'open' | 'resolved'

export default function StaffCurationPage() {
  const [filter, setFilter] = useState<Filter>('open')
  const [issues, setIssues] = useState<Issue[] | null>(null)
  const [selected, setSelected] = useState<Issue | null>(null)
  const [note, setNote] = useState('')
  const [sending, setSending] = useState(false)
  const [error, setError] = useState('')

  const load = useCallback(() => {
    setIssues(null)
    api<Issue[]>(`/staff/issues?status=${filter}`)
      .then(setIssues)
      .catch(() => setIssues([]))
  }, [filter])

  useEffect(load, [load])

  async function resolve() {
    if (!selected) return
    setSending(true)
    setError('')
    try {
      await api(`/staff/issues/${selected.id}/resolve`, {
        method: 'POST',
        body: JSON.stringify({ note }),
      })
      setSelected(null)
      setNote('')
      load()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Falha ao resolver')
    } finally {
      setSending(false)
    }
  }

  return (
    <div>
      <PageHeader
        title="Fila de curadoria"
        description="Exceções de ingestão e reportes de cidadãos, conforme a lane de curadoria do P1."
      />

      <div className="mb-4 flex gap-1 rounded-xl bg-slate-100 p-1 sm:w-fit">
        {(
          [
            { value: 'open', label: 'Abertos' },
            { value: 'resolved', label: 'Resolvidos' },
          ] as const
        ).map((tab) => (
          <button
            key={tab.value}
            type="button"
            onClick={() => setFilter(tab.value)}
            className={cx(
              'rounded-lg px-3.5 py-1.5 text-sm transition',
              filter === tab.value
                ? 'bg-white font-medium text-slate-800 shadow-sm'
                : 'text-slate-500 hover:text-slate-700',
            )}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {issues === null ? (
        <Spinner label="Carregando reportes…" />
      ) : issues.length === 0 ? (
        <EmptyState
          title={filter === 'open' ? 'Nenhum item em aberto' : 'Nenhum item resolvido'}
          description={filter === 'open' ? 'A fila de exceções está limpa.' : undefined}
        />
      ) : (
        <div className="space-y-2.5">
          {issues.map((issue) => (
            <Card key={issue.id} className="p-4">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div className="flex-1">
                  <div className="flex flex-wrap items-center gap-2">
                    <Badge tone={issue.origin === 'ingestion' ? 'violet' : 'sky'}>
                      {issue.origin === 'ingestion' ? 'Ingestão' : 'Cidadão'}
                    </Badge>
                    {issue.unit_name ? <span className="text-xs text-slate-500">{issue.unit_name}</span> : null}
                    {issue.campaign_name ? (
                      <span className="text-xs text-slate-500">{issue.campaign_name}</span>
                    ) : null}
                    <span className="text-[11px] text-slate-400">{formatDateTime(issue.created_at)}</span>
                  </div>
                  <p className="mt-2 text-sm text-slate-700">{issue.description}</p>
                  {issue.citizen_name && issue.origin === 'citizen' ? (
                    <p className="mt-1 text-xs text-slate-500">Reportado por: {issue.citizen_name}</p>
                  ) : null}
                  {issue.status === 'resolved' ? (
                    <p className="mt-2 rounded-lg bg-emerald-50 px-3 py-2 text-xs text-emerald-800">
                      Tratado: {issue.resolution_note}
                    </p>
                  ) : null}
                </div>
                {issue.status === 'open' ? (
                  <Button
                    size="sm"
                    variant="secondary"
                    onClick={() => {
                      setSelected(issue)
                      setNote('')
                      setError('')
                    }}
                  >
                    <CheckCheck size={15} /> Resolver
                  </Button>
                ) : null}
              </div>
            </Card>
          ))}
        </div>
      )}

      <Modal
        open={selected !== null}
        title="Resolver reporte"
        onClose={() => setSelected(null)}
        footer={
          <>
            <Button variant="ghost" onClick={() => setSelected(null)}>Cancelar</Button>
            <Button onClick={resolve} disabled={sending || note.trim().length < 3}>
              {sending ? 'Salvando…' : 'Marcar como resolvido'}
            </Button>
          </>
        }
      >
        {selected ? <p className="text-sm text-slate-600">{selected.description}</p> : null}
        <Field
          label="Retorno da curadoria"
          hint="Este texto é enviado ao cidadão que fez o reporte (quando aplicável)."
        >
          <Textarea
            value={note}
            onChange={(event) => setNote(event.target.value)}
            placeholder="Ex.: horário corrigido junto à unidade; base atualizada."
          />
        </Field>
        {error ? <Alert tone="error">{error}</Alert> : null}
      </Modal>
    </div>
  )
}
