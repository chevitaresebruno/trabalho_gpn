import { useEffect, useState, type ReactNode } from 'react'
import {
  Bell,
  CalendarCheck,
  CalendarX,
  Megaphone,
  MessageSquareCheck,
  MessageSquareWarning,
  Syringe,
} from 'lucide-react'
import { api } from '../lib/api'
import { Card, EmptyState, PageHeader, Spinner, cx, formatDateTime } from '../components/ui'
import type { NotificationItem } from '../types'

const kindIcon: Record<string, ReactNode> = {
  campaign: <Megaphone size={17} />,
  dose_overdue: <Syringe size={17} />,
  appointment_confirmed: <CalendarCheck size={17} />,
  appointment_refused: <CalendarX size={17} />,
  appointment_request: <CalendarCheck size={17} />,
  issue_resolved: <MessageSquareCheck size={17} />,
  data_issue: <MessageSquareWarning size={17} />,
}

export default function NotificationsPage() {
  const [notifications, setNotifications] = useState<NotificationItem[] | null>(null)

  useEffect(() => {
    api<NotificationItem[]>('/me/notifications').then(setNotifications).catch(() => setNotifications([]))
  }, [])

  async function markRead(notification: NotificationItem) {
    if (notification.read) return
    setNotifications((current) =>
      (current ?? []).map((item) => (item.id === notification.id ? { ...item, read: true } : item)),
    )
    try {
      await api(`/me/notifications/${notification.id}/read`, { method: 'POST' })
    } catch {
      // revisional: mantém o estado otimista
    }
  }

  return (
    <div>
      <PageHeader
        title="Notificações"
        description="Alertas de campanhas, doses em atraso e respostas da UBS."
      />

      {notifications === null ? (
        <Spinner label="Carregando notificações…" />
      ) : notifications.length === 0 ? (
        <EmptyState title="Sem notificações" description="Você está em dia com os avisos do app." />
      ) : (
        <div className="space-y-2.5">
          {notifications.map((notification) => (
            <button
              key={notification.id}
              type="button"
              onClick={() => markRead(notification)}
              className="block w-full text-left"
            >
              <Card
                className={cx(
                  'p-4 transition hover:border-teal-300',
                  !notification.read && 'border-l-4 border-l-teal-600',
                )}
              >
                <div className="flex items-start gap-3">
                  <span
                    className={cx(
                      'rounded-xl p-2',
                      notification.read ? 'bg-slate-100 text-slate-500' : 'bg-teal-50 text-teal-700',
                    )}
                  >
                    {kindIcon[notification.kind] ?? <Bell size={17} />}
                  </span>
                  <div className="flex-1">
                    <div className="flex items-start justify-between gap-2">
                      <p className={cx('text-sm', notification.read ? 'text-slate-600' : 'font-semibold text-slate-900')}>
                        {notification.title}
                      </p>
                      <span className="whitespace-nowrap text-[11px] text-slate-400">
                        {formatDateTime(notification.created_at)}
                      </span>
                    </div>
                    <p className="mt-1 text-xs leading-relaxed text-slate-500">{notification.body}</p>
                    {!notification.read ? (
                      <span className="mt-2 inline-block text-[11px] font-medium text-teal-700">
                        Toque para marcar como lida
                      </span>
                    ) : null}
                  </div>
                </div>
              </Card>
            </button>
          ))}
        </div>
      )}
    </div>
  )
}
