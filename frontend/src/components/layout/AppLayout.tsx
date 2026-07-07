import { Link, Outlet, useLocation, useNavigate } from 'react-router-dom'
import { useAuth } from '../../hooks/useAuth'
import { LayoutDashboard, Beef, Wallet, ShoppingCart, Users, Truck, LogOut, ChevronRight } from 'lucide-react'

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
  const navigate = useNavigate()
  const { logout, user } = useAuth()

  return (
    <div className="flex h-screen">
      <aside className="sidebar-bg w-60 flex flex-col shrink-0">
        <div className="px-5 py-6 border-b border-white/8">
          <h1 className="font-display text-xl font-semibold text-[#FBF7F0] tracking-tight">BoviControl</h1>
          <p className="text-[#A8998C] text-xs mt-1 font-medium tracking-wide uppercase">{user?.tenant?.name || 'Fazenda'}</p>
        </div>
        <nav className="flex-1 px-3 py-4 space-y-0.5 overflow-auto">
          {navItems.map(({ to, icon: Icon, label }) => {
            const isActive = location.pathname === to || (to !== '/dashboard' && location.pathname.startsWith(to))
            return (
              <Link key={to} to={to}
                className={`sidebar-link flex items-center gap-3 px-3 py-2.5 ${isActive ? 'active' : ''}`}>
                <Icon className="h-4 w-4 shrink-0" />
                <span>{label}</span>
                {isActive && <ChevronRight className="h-3 w-3 ml-auto opacity-60" />}
              </Link>
            )
          })}
        </nav>
        <div className="px-5 py-4 border-t border-white/8">
          <p className="text-[#A8998C] text-xs mb-3 truncate">{user?.name}</p>
          <button onClick={() => { logout(); navigate('/login') }}
            className="flex items-center gap-2 text-xs font-medium text-[#C4553A] hover:text-[#D4654A] transition-colors w-full">
            <LogOut className="h-3.5 w-3.5" />
            Sair da conta
          </button>
        </div>
      </aside>
      <main className="flex-1 overflow-auto bg-[#FBF7F0]">
        <div className="max-w-6xl mx-auto px-8 py-8">
          <Outlet />
        </div>
      </main>
    </div>
  )
}
