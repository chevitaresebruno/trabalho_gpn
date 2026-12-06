import { useEffect, useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { MapContainer, TileLayer, CircleMarker, Popup } from 'react-leaflet'
import { Building2, Search, Stethoscope } from 'lucide-react'
import { api } from '../lib/api'
import { Badge, Card, EmptyState, Input, PageHeader, Spinner, cx } from '../components/ui'
import type { Unit } from '../types'

const typeFilters = [
  { value: 'all', label: 'Todas' },
  { value: 'ubs', label: 'UBS' },
  { value: 'upa', label: 'UPA' },
] as const

export default function UnitsPage() {
  const [units, setUnits] = useState<Unit[] | null>(null)
  const [query, setQuery] = useState('')
  const [typeFilter, setTypeFilter] = useState<(typeof typeFilters)[number]['value']>('all')

  useEffect(() => {
    api<Unit[]>('/units').then(setUnits).catch(() => setUnits([]))
  }, [])

  const filtered = useMemo(() => {
    if (!units) return []
    return units.filter((unit) => {
      const matchesType = typeFilter === 'all' || unit.type === typeFilter
      const haystack = `${unit.name} ${unit.neighborhood} ${unit.city} ${unit.services.join(' ')}`
      const matchesQuery = !query || haystack.toLowerCase().includes(query.toLowerCase())
      return matchesType && matchesQuery
    })
  }, [units, query, typeFilter])

  return (
    <div>
      <PageHeader
        title="Unidades de saúde"
        description="Dados publicados pelo ciclo de ingestão (P1), com cache georreferenciado."
      />

      <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-center">
        <div className="relative flex-1">
          <Search size={16} className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
          <Input
            className="pl-10"
            placeholder="Buscar por nome, bairro ou serviço…"
            value={query}
            onChange={(event) => setQuery(event.target.value)}
          />
        </div>
        <div className="flex gap-1 rounded-xl bg-slate-100 p-1">
          {typeFilters.map((filter) => (
            <button
              key={filter.value}
              type="button"
              onClick={() => setTypeFilter(filter.value)}
              className={cx(
                'rounded-lg px-3 py-1.5 text-sm transition',
                typeFilter === filter.value
                  ? 'bg-white font-medium text-slate-800 shadow-sm'
                  : 'text-slate-500 hover:text-slate-700',
              )}
            >
              {filter.label}
            </button>
          ))}
        </div>
      </div>

      {units === null ? (
        <Spinner label="Carregando unidades…" />
      ) : (
        <>
          <Card className="overflow-hidden p-1.5">
            <MapContainer
              center={[-20.3, -40.32]}
              zoom={11}
              style={{ height: 360, width: '100%' }}
              scrollWheelZoom={false}
            >
              <TileLayer
                attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
                url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
              />
              {filtered.map((unit) => (
                <CircleMarker
                  key={unit.id}
                  center={[unit.latitude, unit.longitude]}
                  radius={unit.type === 'upa' ? 10 : 8}
                  pathOptions={{
                    color: unit.type === 'upa' ? '#be123c' : '#0f766e',
                    fillColor: unit.type === 'upa' ? '#f43f5e' : '#14b8a6',
                    fillOpacity: 0.85,
                    weight: 2,
                  }}
                >
                  <Popup>
                    <strong className="text-sm">{unit.name}</strong>
                    <br />
                    <span className="text-xs">
                      {unit.type.toUpperCase()} · {unit.neighborhood}, {unit.city}
                    </span>
                    <br />
                    <a className="text-xs text-teal-700" href={`/units/${unit.id}`}>
                      Abrir detalhes
                    </a>
                  </Popup>
                </CircleMarker>
              ))}
            </MapContainer>
          </Card>

          <div className="mt-5 grid gap-3 sm:grid-cols-2">
            {filtered.map((unit) => (
              <Link key={unit.id} to={`/units/${unit.id}`}>
                <Card className="h-full p-4 transition hover:border-teal-300 hover:shadow">
                  <div className="flex items-start justify-between gap-2">
                    <div className="flex items-center gap-2">
                      {unit.type === 'upa' ? (
                        <Stethoscope size={17} className="text-rose-600" />
                      ) : (
                        <Building2 size={17} className="text-teal-700" />
                      )}
                      <p className="text-sm font-semibold text-slate-800">{unit.name}</p>
                    </div>
                    <Badge tone={unit.type === 'upa' ? 'rose' : 'emerald'}>
                      {unit.type.toUpperCase()}
                    </Badge>
                  </div>
                  <p className="mt-2 text-xs text-slate-500">
                    {unit.neighborhood} · {unit.city}
                  </p>
                  <p className="mt-1 text-xs text-slate-500">🕐 {unit.opening_hours}</p>
                  <div className="mt-3 flex flex-wrap gap-1.5">
                    {unit.services.slice(0, 4).map((service) => (
                      <span
                        key={service}
                        className="rounded-full bg-slate-100 px-2 py-0.5 text-[11px] text-slate-600"
                      >
                        {service}
                      </span>
                    ))}
                  </div>
                </Card>
              </Link>
            ))}
          </div>
          {filtered.length === 0 ? (
            <EmptyState
              title="Nenhuma unidade encontrada"
              description="Ajuste a busca ou execute um ciclo de sincronização na área da curadoria."
            />
          ) : null}
        </>
      )}
    </div>
  )
}
