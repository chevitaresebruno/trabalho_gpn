import { useCallback, useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import {
  AlertTriangle,
  CalendarCheck,
  ClipboardList,
  Megaphone,
  RefreshCw,
  Users,
} from 'lucide-react'
import { api } from '../../lib/api'
import {
  Alert,
  Badge,
  Button,
  Card,
  PageHeader,
  Spinner,
  StatCard,
  formatDateTime,
} from '../../components/ui'
import type { IngestionRun, Overview } from '../../types'

export default function StaffDashboardPage() {
  const [overview, setOverview] = useState<Overview | null>(null)
  const [runs, setRuns] = useState<IngestionRun[]>([])
  const [syncing, setSyncing] = useState(false)
  const [runningDaily, setRunningDaily] = useState(false)
  const [message, setMessage] = useState<{ tone: 'success' | 'error'; text: string } | null>(null)

  const load = useCallback(() => {
    api<Overview>('/staff/overview').then(setOverview).catch(() => setOverview(null))
    api<IngestionRun[]>('/staff/ingestion-runs').then(setRuns).catch(() => setRuns([]))
  }, [])

  useEffect(load, [load])

  async function sync() {
    setSyncing(true)
    setMessage(null)
    try {
      const run = await api<IngestionRun>('/staff/sync', { method: 'POST' })
      if (run.status === 'success') {
        setMessage({
          tone: 'success',
          text: `Ciclo concluído: ${run.units_upserted} unidades, ${run.campaigns_upserted} campanhas, ${run.notifications_created} notificações e ${run.issues_created} itens de curadoria.`,
        })
      } else {
        setMessage({ tone: 'error', text: `Ciclo com falha de fonte: ${run.error}` })
      }
      load()
    } catch (err) {
      setMessage({ tone: 'error', text: err instanceof Error ? err.message : 'Falha ao sincronizar' })
    } finally {
      setSyncing(false)
    }
  }

  async function runDaily() {
    setRunningDaily(true)
    setMessage(null)
    try {
      const result = await api<{ notifications_created: number }>('/staff/run-daily-route', {
        method: 'POST',
      })
      setMessage({
        tone: 'success',
        text: `Rota diária executada: ${result.notifications_created} nova(s) notificação(ões) de dose em atraso.`,
      })
      load()
    } catch (err) {
      setMessage({ tone: 'error', text: err instanceof Error ? err.message : 'Falha na rota diária' })
    } finally {
      setRunningDaily(false)
    }
  }

  return (
    <div>
      <PageHeader
        title="Painel da curadoria"
        description="Ingestão P1, publicação de dados e fila de exceções."
        actions={
          <>
            <Button variant="secondary" onClick={runDaily} disabled={runningDaily}>
              <CalendarCheck size={16} />
              {runningDaily ? 'Executando…' : 'Rota diária (P2)'}
            </Button>
            <Button onClick={sync} disabled={syncing}>
              <RefreshCw size={16} className={syncing ? 'animate-spin' : undefined} />
              {syncing ? 'Sincronizando…' : 'Disparar ciclo P1'}
            </Button>
          </>
        }
      />

      {message ? <div className="mb-4"><Alert tone={message.tone}>{message.text}</Alert></div> : null}

      {overview === null ? (
        <Spinner label="Carregando visão geral…" />
      ) : (
        <div className="grid grid-cols-2 gap-3 lg:grid-cols-3">
          <StatCard label="Unidades" value={overview.units} hint={`${overview.published_units} publicadas`} />
          <StatCard label="Campanhas ativas" value={overview.active_campaigns} hint="janela vigente" icon={<Megaphone size={16} />} />
          <StatCard label="Reportes abertos" value={overview.open_issues} hint="fila de curadoria" icon={<AlertTriangle size={16} />} />
          <StatCard label="Solicitações pendentes" value={overview.pending_requests} hint="aguardando UBS" icon={<CalendarCheck size={16} />} />
          <StatCard label="Doses em atraso" value={overview.overdue_records} hint="entre cidadãos cadastrados" icon={<ClipboardList size={16} />} />
          <StatCard label="Cidadãos" value={overview.citizens} hint="contas ativas no módulo" icon={<Users size={16} />} />
        </div>
      )}

      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <Card className="p-5 lg:col-span-2">
          <div className="flex items-center justify-between">
            <h2 className="text-sm font-semibold text-slate-800">Execuções de ingestão</h2>
            <Link to="/staff/curadoria" className="text-xs font-medium text-teal-700 hover:underline">
              Abrir curadoria
            </Link>
          </div>
          {runs.length === 0 ? (
            <p className="mt-3 text-sm text-slate-500">Nenhuma execução registrada.</p>
          ) : (
            <div className="mt-3 overflow-x-auto">
              <table className="w-full text-left text-xs">
                <thead className="text-slate-500">
                  <tr className="border-b border-slate-200">
                    <th className="py-2 pr-3 font-medium">Execução</th>
                    <th className="py-2 pr-3 font-medium">Status</th>
                    <th className="py-2 pr-3 font-medium">Unidades</th>
                    <th className="py-2 pr-3 font-medium">Campanhas</th>
                    <th className="py-2 pr-3 font-medium">Curadoria</th>
                    <th className="py-2 font-medium">Quando</th>
                  </tr>
                </thead>
                <tbody>
                  {runs.map((run) => (
                    <tr key={run.id} className="border-b border-slate-100 text-slate-600">
                      <td className="py-2 pr-3">#{run.id}</td>
                      <td className="py-2 pr-3">
                        <Badge tone={run.status === 'success' ? 'emerald' : 'rose'}>
                          {run.status === 'success' ? 'ok' : 'falha'}
                        </Badge>
                      </td>
                      <td className="py-2 pr-3">{run.units_upserted}</td>
                      <td className="py-2 pr-3">{run.campaigns_upserted}</td>
                      <td className="py-2 pr-3">{run.issues_created}</td>
                      <td className="py-2">{formatDateTime(run.started_at)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </Card>

        <Card className="p-5">
          <h2 className="text-sm font-semibold text-slate-800">Como o P1 funciona aqui</h2>
          <ol className="mt-3 space-y-2 text-xs leading-relaxed text-slate-500">
            <li>1. O ciclo solicita campanhas à SESA-ES e unidades ao OpenStreetMap.</li>
            <li>2. Os dados são normalizados e validados no backend.</li>
            <li>3. Registros inválidos viram itens da curadoria.</li>
            <li>4. Os registros íntegros atualizam o cache e o mapa.</li>
            <li>5. Campanhas ativas geram notificações para os cidadãos.</li>
          </ol>
          <p className="mt-4 rounded-xl bg-slate-50 p-3 text-[11px] leading-relaxed text-slate-500">
            Configure <code className="font-mono text-[10px]">SIMULATE_SOURCE_FAILURE=sesa</code> no ambiente
            para demonstrar o caminho de exceção "APIs responderam?" do BPMN.
          </p>
        </Card>
      </div>
    </div>
  )
}
