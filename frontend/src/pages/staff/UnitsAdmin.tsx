import { useCallback, useEffect, useState } from 'react'
import { Building2, Eye, EyeOff } from 'lucide-react'
import { api } from '../../lib/api'
import {
  Alert,
  Badge,
  Button,
  Card,
  PageHeader,
  Spinner,
  formatDateTime,
} from '../../components/ui'
import type { Unit } from '../../types'

export default function StaffUnitsPage() {
  const [units, setUnits] = useState<Unit[] | null>(null)
  const [message, setMessage] = useState<{ tone: 'success' | 'error'; text: string } | null>(null)

  const load = useCallback(() => {
    api<Unit[]>('/staff/units').then(setUnits).catch(() => setUnits([]))
  }, [])

  useEffect(load, [load])

  async function toggle(unit: Unit) {
    setMessage(null)
    try {
      await api(`/staff/units/${unit.id}/publish`, {
        method: 'PATCH',
        body: JSON.stringify({ published: !unit.published }),
      })
      setMessage({
        tone: 'success',
        text: `${unit.name} ${unit.published ? 'despublicada' : 'publicada'} com sucesso.`,
      })
      load()
    } catch (err) {
      setMessage({ tone: 'error', text: err instanceof Error ? err.message : 'Falha ao atualizar' })
    }
  }

  return (
    <div>
      <PageHeader
        title="Publicação de unidades"
        description="Controle de publicação da base georreferenciada usada pelo mapa do cidadão."
      />

      {message ? <div className="mb-4"><Alert tone={message.tone}>{message.text}</Alert></div> : null}

      {units === null ? (
        <Spinner label="Carregando unidades…" />
      ) : (
        <Card className="overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-slate-50 text-slate-500">
                <tr>
                  <th className="px-4 py-3 font-medium">Unidade</th>
                  <th className="px-4 py-3 font-medium">Tipo</th>
                  <th className="px-4 py-3 font-medium">Cidade</th>
                  <th className="px-4 py-3 font-medium">Fonte</th>
                  <th className="px-4 py-3 font-medium">Última sync</th>
                  <th className="px-4 py-3 font-medium">Publicada</th>
                  <th className="px-4 py-3 font-medium" />
                </tr>
              </thead>
              <tbody>
                {units.map((unit) => (
                  <tr key={unit.id} className="border-t border-slate-100 text-slate-600">
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        <Building2 size={14} className="text-slate-400" />
                        <div>
                          <p className="font-medium text-slate-800">{unit.name}</p>
                          <p className="text-[11px] text-slate-400">{unit.neighborhood}</p>
                        </div>
                      </div>
                    </td>
                    <td className="px-4 py-3 uppercase">{unit.type}</td>
                    <td className="px-4 py-3">{unit.city}</td>
                    <td className="px-4 py-3 uppercase">{unit.source}</td>
                    <td className="px-4 py-3">{formatDateTime(unit.last_sync_at)}</td>
                    <td className="px-4 py-3">
                      <Badge tone={unit.published ? 'emerald' : 'rose'}>
                        {unit.published ? 'publicada' : 'oculta'}
                      </Badge>
                    </td>
                    <td className="px-4 py-3 text-right">
                      <Button size="sm" variant="secondary" onClick={() => toggle(unit)}>
                        {unit.published ? <EyeOff size={14} /> : <Eye size={14} />}
                        {unit.published ? 'Despublicar' : 'Publicar'}
                      </Button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Card>
      )}
    </div>
  )
}
