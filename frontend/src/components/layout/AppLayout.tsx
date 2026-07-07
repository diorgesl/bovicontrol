import { Link, Outlet, useLocation, useNavigate } from 'react-router-dom'
import { useAuth } from '../../hooks/useAuth'
import { LayoutDashboard, Beef, Wallet, ShoppingCart, Users, Truck, LogOut } from 'lucide-react'

const navItems = [
  { to: '/dashboard', icon: LayoutDashboard, label: 'Dashboard' },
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
    <div className="flex h-screen bg-neutral-50">
      <aside className="w-64 bg-white border-r flex flex-col">
        <div className="p-6 border-b">
          <h1 className="text-lg font-bold">🐂 BoviControl</h1>
          <p className="text-xs text-neutral-500 mt-1">{user?.tenant?.name}</p>
        </div>
        <nav className="flex-1 p-4 space-y-1">
          {navItems.map(({ to, icon: Icon, label }) => (
            <Link key={to} to={to}
              className={`flex items-center gap-3 px-3 py-2 rounded-md text-sm transition-colors ${
                location.pathname.startsWith(to) ? 'bg-neutral-900 text-white' : 'text-neutral-600 hover:bg-neutral-100'
              }`}>
              <Icon className="h-4 w-4" /> {label}
            </Link>
          ))}
        </nav>
        <div className="p-4 border-t">
          <div className="text-sm text-neutral-500 mb-2">{user?.name}</div>
          <button onClick={() => { logout(); navigate('/login') }}
            className="flex items-center gap-2 text-sm text-red-500 hover:text-red-600 w-full">
            <LogOut className="h-4 w-4" /> Sair
          </button>
        </div>
      </aside>
      <main className="flex-1 overflow-auto p-8">
        <Outlet />
      </main>
    </div>
  )
}
