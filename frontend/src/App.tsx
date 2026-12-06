import type { ReactNode } from 'react'
import { Navigate, Route, Routes } from 'react-router-dom'
import AppShell from './components/AppShell'
import { homeFor, useAuth } from './lib/auth'
import LoginPage from './pages/Login'
import HomePage from './pages/Home'
import UnitsPage from './pages/Units'
import UnitDetailPage from './pages/UnitDetail'
import CampaignsPage from './pages/Campaigns'
import WalletPage from './pages/Wallet'
import AppointmentsPage from './pages/Appointments'
import NotificationsPage from './pages/Notifications'
import StaffDashboardPage from './pages/staff/Dashboard'
import StaffCurationPage from './pages/staff/Curation'
import StaffUnitsPage from './pages/staff/UnitsAdmin'
import UbsQueuePage from './pages/ubs/Queue'
import type { Role } from './types'
import { Spinner } from './components/ui'

function RequireAuth({ children }: { children: ReactNode }) {
  const { user, loading } = useAuth()
  if (loading) {
    return (
      <div className="flex min-h-screen items-center justify-center">
        <Spinner label="Validando sessão…" />
      </div>
    )
  }
  if (!user) return <Navigate to="/login" replace />
  return <>{children}</>
}

function RequireRole({ roles, children }: { roles: Role[]; children: ReactNode }) {
  const { user } = useAuth()
  if (!user) return <Navigate to="/login" replace />
  if (!roles.includes(user.role)) return <Navigate to={homeFor(user.role)} replace />
  return <>{children}</>
}

function RootRedirect() {
  const { user } = useAuth()
  if (!user) return <Navigate to="/login" replace />
  return <Navigate to={homeFor(user.role)} replace />
}

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />
      <Route
        element={
          <RequireAuth>
            <AppShell />
          </RequireAuth>
        }
      >
        <Route index element={<RootRedirect />} />
        <Route
          path="/home"
          element={
            <RequireRole roles={['citizen']}>
              <HomePage />
            </RequireRole>
          }
        />
        <Route path="/units" element={<UnitsPage />} />
        <Route path="/units/:unitId" element={<UnitDetailPage />} />
        <Route path="/campaigns" element={<CampaignsPage />} />
        <Route
          path="/wallet"
          element={
            <RequireRole roles={['citizen']}>
              <WalletPage />
            </RequireRole>
          }
        />
        <Route
          path="/appointments"
          element={
            <RequireRole roles={['citizen']}>
              <AppointmentsPage />
            </RequireRole>
          }
        />
        <Route path="/notifications" element={<NotificationsPage />} />
        <Route
          path="/staff"
          element={
            <RequireRole roles={['staff']}>
              <StaffDashboardPage />
            </RequireRole>
          }
        />
        <Route
          path="/staff/curadoria"
          element={
            <RequireRole roles={['staff']}>
              <StaffCurationPage />
            </RequireRole>
          }
        />
        <Route
          path="/staff/unidades"
          element={
            <RequireRole roles={['staff']}>
              <StaffUnitsPage />
            </RequireRole>
          }
        />
        <Route
          path="/ubs"
          element={
            <RequireRole roles={['ubs']}>
              <UbsQueuePage />
            </RequireRole>
          }
        />
        <Route path="*" element={<RootRedirect />} />
      </Route>
    </Routes>
  )
}
