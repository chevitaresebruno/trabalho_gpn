import { useEffect, useState } from 'react'
import { Link, NavLink, Outlet, useLocation } from 'react-router-dom'
import {
  Bell,
  Building2,
  CalendarCheck,
  ClipboardList,
  HeartPulse,
  Inbox,
  LayoutDashboard,
  LogOut,
  MapPin,
  Syringe,
} from 'lucide-react'
import { useAuth } from '../lib/auth'
import { api } from '../lib/api'
import { cx } from './ui'
import type { NotificationItem } from '../types'

const roleLabels: Record<string, string> = {
  citizen: 'Cidadão',
  staff: 'Curadoria',
  ubs: 'Unidade de Saúde',
}

export default function AppShell() {
  const { user, logout } = useAuth()
  const location = useLocation()
  const [unread, setUnread] = useState(0)

  useEffect(() => {
    if (!user) return
    let active = true
    const load = () => {
      api<NotificationItem[]>('/me/notifications')
        .then((items) => {
          if (active) setUnread(items.filter((item) => !item.read).length)
        })
        .catch(() => undefined)
    }
    load()
    const timer = window.setInterval(load, 30000)
    return () => {
      active = false
      window.clearInterval(timer)
    }
  }, [user, location.pathname])

  if (!user) return <Outlet />

  const isCitizen = user.role === 'citizen'
  const topNav =
    user.role === 'staff'
      ? [
          { to: '/staff', label: 'Painel', icon: LayoutDashboard },
          { to: '/staff/curadoria', label: 'Curadoria', icon: ClipboardList },
          { to: '/staff/unidades', label: 'Unidades', icon: Building2 },
        ]
      : user.role === 'ubs'
        ? [{ to: '/ubs', label: 'Fila de solicitações', icon: Inbox }]
        : []

  const bottomNav = [
    { to: '/home', label: 'Início', icon: HeartPulse },
    { to: '/units', label: 'Mapa', icon: MapPin },
    { to: '/wallet', label: 'Carteira', icon: Syringe },
    { to: '/appointments', label: 'Agenda', icon: CalendarCheck },
    { to: '/notifications', label: 'Alertas', icon: Bell },
  ]

  return (
    <div className="min-h-screen">
      <header className="sticky top-0 z-40 border-b border-slate-200 bg-white/90 backdrop-blur">
        <div className="mx-auto flex w-full max-w-5xl items-center gap-3 px-4 py-3 sm:px-6">
          <Link to={isCitizen ? '/home' : user.role === 'staff' ? '/staff' : '/ubs'} className="flex items-center gap-2.5">
            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-teal-700 text-white">
              <HeartPulse size={18} />
            </span>
            <span className="leading-tight">
              <span className="block text-sm font-semibold text-slate-900">Saúde Cidadã</span>
              <span className="block text-[11px] text-slate-500">Cidadão Digital · Grande Vitória</span>
            </span>
          </Link>

          {topNav.length > 0 ? (
            <nav className="ml-6 hidden items-center gap-1 sm:flex">
              {topNav.map((item) => (
                <NavLink
                  key={item.to}
                  to={item.to}
                  end={item.to === '/staff' || item.to === '/ubs'}
                  className={({ isActive }) =>
                    cx(
                      'flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-sm',
                      isActive
                        ? 'bg-teal-50 font-medium text-teal-800'
                        : 'text-slate-500 hover:bg-slate-100',
                    )
                  }
                >
                  <item.icon size={15} /> {item.label}
                </NavLink>
              ))}
            </nav>
          ) : null}

          <div className="ml-auto flex items-center gap-2">
            <span className="hidden rounded-full bg-slate-100 px-2.5 py-1 text-[11px] font-medium text-slate-600 sm:inline">
              {roleLabels[user.role]}
            </span>
            <Link
              to="/notifications"
              className="relative rounded-lg p-2 text-slate-500 hover:bg-slate-100"
              aria-label="Notificações"
            >
              <Bell size={18} />
              {unread > 0 ? (
                <span className="absolute -right-0.5 -top-0.5 flex h-4 min-w-4 items-center justify-center rounded-full bg-rose-500 px-1 text-[10px] font-semibold text-white">
                  {unread}
                </span>
              ) : null}
            </Link>
            <button
              type="button"
              onClick={logout}
              className="rounded-lg p-2 text-slate-500 hover:bg-slate-100"
              aria-label="Sair"
              title={`Sair (${user.email})`}
            >
              <LogOut size={18} />
            </button>
          </div>
        </div>
      </header>

      <main className="mx-auto w-full max-w-5xl px-4 pb-28 pt-6 sm:px-6">
        <Outlet />
      </main>

      {isCitizen ? (
        <nav className="fixed inset-x-0 bottom-0 z-40 border-t border-slate-200 bg-white/95 backdrop-blur">
          <div className="mx-auto flex w-full max-w-5xl items-stretch justify-between px-2">
            {bottomNav.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                className={({ isActive }) =>
                  cx(
                    'flex flex-1 flex-col items-center gap-0.5 px-1 py-2.5 text-[11px]',
                    isActive ? 'font-semibold text-teal-700' : 'text-slate-500',
                  )
                }
              >
                <item.icon size={20} />
                {item.label}
              </NavLink>
            ))}
          </div>
        </nav>
      ) : null}
    </div>
  )
}
