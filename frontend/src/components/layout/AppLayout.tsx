import { Link, Outlet, useLocation } from 'react-router-dom'
import { useAuth } from '../../hooks/useAuth'
import { LayoutDashboard, Beef, Wallet, ShoppingCart, Users, Truck, LogOut } from 'lucide-react'

const navItems = [
  { to: '/dashboard', icon: LayoutDashboard, label: 'Painel' },
  { to: '/lots', icon: Beef, label: 'Lotes' },
  { to: '/financial', icon: Wallet, label: 'Financeiro' },
  { to: '/commercial', icon: ShoppingCart, label: 'Comercial' },
  { to: '/suppliers', icon: Truck, label: 'Fornecedores' },
  { to: '/customers', icon: Users, label: 'Clientes' },
]

export default function AppLayout() {
  const location = useLocation()
  const { logout, user } = useAuth()

  return (
    <div className="flex h-screen">
      <aside className="w-60 flex flex-col shrink-0" style={{ background: 'linear-gradient(180deg, #2C1810 0%, #1A0E08 100%)' }}>
        <div className="px-5 py-6 border-b border-white/10">
          <h1 className="font-display text-xl font-semibold text-paper tracking-tight">BoviControl</h1>
          <p className="text-steel/60 text-[0.6875rem] mt-1 font-semibold uppercase tracking-widest">{user?.tenant?.name || 'Fazenda'}</p>
        </div>

        <nav className="flex-1 px-3 py-4 space-y-0.5">
          {navItems.map(({ to, icon: Icon, label }) => {
            const active = location.pathname === to || (to !== '/dashboard' && location.pathname.startsWith(to))
            return (
              <Link key={to} to={to}
                className={`flex items-center gap-3 px-3 py-2.5 text-sm font-medium rounded-md transition-all duration-150 ${
                  active
                    ? 'text-brass bg-brass/10'
                    : 'text-steel/70 hover:text-paper/80 hover:bg-white/5'
                }`}>
                <Icon className="h-4 w-4 shrink-0" />
                {label}
              </Link>
            )
          })}
        </nav>

        <div className="px-5 py-4 border-t border-white/10">
          <p className="text-steel/50 text-xs mb-3 truncate">{user?.name}</p>
          <button onClick={logout}
            className="flex items-center gap-2 text-xs font-medium text-clay/90 hover:text-clay transition-colors">
            <LogOut className="h-3.5 w-3.5" /> Sair
          </button>
        </div>
      </aside>

      <main className="flex-1 overflow-auto bg-paper">
        <div className="max-w-6xl mx-auto px-8 py-8">
          <Outlet />
        </div>
      </main>
    </div>
  )
}
