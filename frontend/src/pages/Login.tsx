import { useState, type FormEvent } from 'react'
import { Navigate, useNavigate } from 'react-router-dom'
import { HeartPulse, ShieldCheck } from 'lucide-react'
import { homeFor, useAuth } from '../lib/auth'
import { Alert, Button, Field, Input } from '../components/ui'

const demoAccounts = [
  { email: 'cidadao@demo.com', label: 'Cidadão', hint: 'Lucas Martins — carteira, agendamentos' },
  { email: 'staff@demo.com', label: 'Curadoria', hint: 'Ana Souza — ingestão e reportes' },
  { email: 'ubs@demo.com', label: 'UBS', hint: 'Enf. Carla — fila de agendamentos' },
]

export default function LoginPage() {
  const { user, login } = useAuth()
  const navigate = useNavigate()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)

  if (user) return <Navigate to={homeFor(user.role)} replace />

  async function submit(event: FormEvent) {
    event.preventDefault()
    setError('')
    setLoading(true)
    try {
      const logged = await login(email, password)
      navigate(homeFor(logged.role), { replace: true })
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Falha ao entrar')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="flex min-h-screen flex-col bg-gradient-to-br from-teal-800 via-teal-700 to-emerald-800 lg:flex-row">
      <div className="flex flex-1 flex-col justify-between p-8 text-white lg:p-12">
        <div className="flex items-center gap-3">
          <span className="flex h-11 w-11 items-center justify-center rounded-2xl bg-white/15">
            <HeartPulse size={22} />
          </span>
          <div>
            <p className="text-sm font-semibold">Saúde Cidadã</p>
            <p className="text-xs text-teal-100">Cidadão Digital · Grande Vitória</p>
          </div>
        </div>
        <div className="my-12 max-w-lg">
          <h1 className="text-3xl font-semibold leading-tight sm:text-4xl">
            O módulo de saúde do superapp, do mapa à vacinação.
          </h1>
          <p className="mt-4 text-sm leading-relaxed text-teal-50/90">
            Protótipo dos processos P1 (publicação de dados oficiais de saúde) e P2
            (acompanhamento vacinal mediado pelo app) do trabalho de Gerência de
            Processos de Negócio. Perfis de cidadão, curadoria e unidade de saúde
            colaboram em um único ecossistema.
          </p>
          <ul className="mt-6 space-y-2 text-sm text-teal-50/90">
            <li className="flex items-center gap-2">
              <ShieldCheck size={16} /> Dados abertos de SESA-ES e OpenStreetMap
            </li>
            <li className="flex items-center gap-2">
              <ShieldCheck size={16} /> Ingestão com curadoria e trilha de auditoria
            </li>
            <li className="flex items-center gap-2">
              <ShieldCheck size={16} /> Agendamento mediado entre cidadão e UBS
            </li>
          </ul>
        </div>
        <p className="text-xs text-teal-100/70">Ifes · Bacharelado em Sistemas de Informação · 2026</p>
      </div>

      <div className="flex w-full items-center justify-center bg-slate-50 p-6 lg:w-[480px] lg:p-10">
        <div className="w-full max-w-sm">
          <h2 className="text-xl font-semibold text-slate-900">Entrar</h2>
          <p className="mt-1 text-sm text-slate-500">Use uma conta demo ou suas credenciais.</p>

          <form onSubmit={submit} className="mt-6 space-y-4">
            <Field label="E-mail">
              <Input
                type="email"
                value={email}
                onChange={(event) => setEmail(event.target.value)}
                placeholder="voce@exemplo.com"
                required
                autoComplete="email"
              />
            </Field>
            <Field label="Senha">
              <Input
                type="password"
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                placeholder="••••••••"
                required
                autoComplete="current-password"
              />
            </Field>
            {error ? <Alert tone="error">{error}</Alert> : null}
            <Button type="submit" className="w-full" disabled={loading}>
              {loading ? 'Entrando…' : 'Entrar'}
            </Button>
          </form>

          <div className="mt-8">
            <p className="text-xs font-medium uppercase tracking-wide text-slate-500">
              Contas demo (senha: demo1234)
            </p>
            <div className="mt-3 space-y-2">
              {demoAccounts.map((account) => (
                <button
                  key={account.email}
                  type="button"
                  onClick={() => {
                    setEmail(account.email)
                    setPassword('demo1234')
                    setError('')
                  }}
                  className="flex w-full items-center justify-between rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-left text-sm transition hover:border-teal-300 hover:bg-teal-50/40"
                >
                  <span>
                    <span className="block font-medium text-slate-800">{account.label}</span>
                    <span className="block text-xs text-slate-500">{account.hint}</span>
                  </span>
                  <span className="text-xs text-teal-700">Usar</span>
                </button>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
