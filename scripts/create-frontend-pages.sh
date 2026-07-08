#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/frontend/src"
mkdir -p "$BASE/components/layout" "$BASE/pages" "$BASE/hooks"

# ==================== LAYOUT ====================
cat > "$BASE/components/layout/AppLayout.tsx" << 'EOF'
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
EOF

# ==================== API HOOKS ====================
cat > "$BASE/hooks/useApi.ts" << 'EOF'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import api from '../api/client'

export function useFetch(path: string, params?: Record<string, any>) {
  return useQuery({
    queryKey: [path, params],
    queryFn: () => api.get(path, { params }).then(r => r.data),
  })
}

export function useCreate(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (data: any) => api.post(path, data).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
  })
}

export function useUpdate(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: ({ id, ...data }: any) => api.put(`${path}/${id}`, data).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
  })
}

export function useDelete(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (id: string) => api.delete(`${path}/${id}`).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
  })
}
EOF

# ==================== DASHBOARD ====================
cat > "$BASE/pages/Dashboard.tsx" << 'EOF'
import { useFetch } from '../hooks/useApi'

export default function Dashboard() {
  const { data, isLoading } = useFetch('/dashboard/widgets/kpi-summary')
  const d = data?.data?.indicators

  if (isLoading) return <div className="text-neutral-500">Carregando...</div>

  const cards = [
    { label: 'Lotes Ativos', value: d?.active_lots ?? '-', color: 'border-blue-500' },
    { label: 'Total Animais', value: d?.total_animals ?? '-', color: 'border-green-500' },
    { label: 'Capital Investido', value: d?.capital_invested ? `R$ ${Number(d.capital_invested).toLocaleString()}` : '-', color: 'border-purple-500' },
    { label: 'ROI Médio', value: d?.avg_roi_percent != null ? `${d.avg_roi_percent}%` : '-', color: 'border-orange-500' },
    { label: 'GMD Médio', value: d?.avg_gmd_kg ? `${d.avg_gmd_kg} kg/dia` : '-', color: 'border-teal-500' },
    { label: 'Peso Médio', value: d?.avg_weight_kg ? `${d.avg_weight_kg} kg` : '-', color: 'border-pink-500' },
    { label: 'Receitas', value: d?.total_revenues ? `R$ ${Number(d.total_revenues).toLocaleString()}` : '-', color: 'border-emerald-500' },
    { label: 'Custos', value: d?.total_costs ? `R$ ${Number(d.total_costs).toLocaleString()}` : '-', color: 'border-red-500' },
  ]

  return (
    <div>
      <h2 className="text-2xl font-bold mb-6">Dashboard</h2>
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        {cards.map(({ label, value, color }) => (
          <div key={label} className={`bg-white rounded-xl border-l-4 ${color} p-4 shadow-sm`}>
            <div className="text-sm text-neutral-500">{label}</div>
            <div className="text-xl font-bold mt-1">{value}</div>
          </div>
        ))}
      </div>
    </div>
  )
}
EOF

# ==================== LOTS ====================
cat > "$BASE/pages/LotList.tsx" << 'EOF'
import { useState } from 'react'
import { Link } from 'react-router-dom'
import { useFetch, useCreate, useDelete } from '../hooks/useApi'
import { Plus, Trash2 } from 'lucide-react'

export default function LotList() {
  const { data, isLoading } = useFetch('/lots', { per_page: 50 })
  const createLot = useCreate('/lots')
  const deleteLot = useDelete('/lots')
  const [showForm, setShowForm] = useState(false)
  const [form, setForm] = useState({ farm_id: '', code: '', category: 'fattening', purpose: 'fattening', start_date: '', expected_end_date: '', description: '' })

  const lots = data?.data ?? []

  if (isLoading) return <div className="text-neutral-500">Carregando...</div>

  return (
    <div>
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-2xl font-bold">Lotes</h2>
        <button onClick={() => setShowForm(!showForm)} className="flex items-center gap-2 bg-neutral-900 text-white px-4 py-2 rounded-md text-sm">
          <Plus className="h-4 w-4" /> Novo Lote
        </button>
      </div>

      {showForm && (
        <form onSubmit={e => { e.preventDefault(); createLot.mutate(form); setShowForm(false) }}
          className="bg-white rounded-xl border p-6 mb-6 grid grid-cols-2 gap-4">
          <input placeholder="Código (ex: L22)" value={form.code} onChange={e => setForm({...form, code: e.target.value})}
            className="border rounded-md px-3 py-2 text-sm" required />
          <select value={form.category} onChange={e => setForm({...form, category: e.target.value})}
            className="border rounded-md px-3 py-2 text-sm">
            <option value="fattening">Engorda</option><option value="rearing">Recria</option>
            <option value="finishing">Terminação</option><option value="purchase">Compra</option>
          </select>
          <input type="date" placeholder="Data de início" value={form.start_date} onChange={e => setForm({...form, start_date: e.target.value})}
            className="border rounded-md px-3 py-2 text-sm" required />
          <input type="date" placeholder="Data prevista de venda" value={form.expected_end_date} onChange={e => setForm({...form, expected_end_date: e.target.value})}
            className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Fazenda ID" value={form.farm_id} onChange={e => setForm({...form, farm_id: e.target.value})}
            className="border rounded-md px-3 py-2 text-sm" required />
          <input placeholder="Descrição" value={form.description} onChange={e => setForm({...form, description: e.target.value})}
            className="border rounded-md px-3 py-2 text-sm col-span-2" />
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-2">Criar Lote</button>
        </form>
      )}

      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-neutral-50 border-b">
            <tr>
              <th className="text-left px-4 py-3">Código</th>
              <th className="text-left px-4 py-3">Categoria</th>
              <th className="text-right px-4 py-3">Qtd</th>
              <th className="text-right px-4 py-3">Peso Méd.</th>
              <th className="text-right px-4 py-3">GMD</th>
              <th className="text-right px-4 py-3">ROI</th>
              <th className="text-center px-4 py-3">Status</th>
              <th className="px-4 py-3"></th>
            </tr>
          </thead>
          <tbody>
            {lots.map((lot: any) => (
              <tr key={lot.id} className="border-b hover:bg-neutral-50">
                <td className="px-4 py-3"><Link to={`/lots/${lot.id}`} className="text-neutral-900 font-medium hover:underline">{lot.code}</Link></td>
                <td className="px-4 py-3 text-neutral-500">{lot.category}</td>
                <td className="px-4 py-3 text-right">{lot.quantity}</td>
                <td className="px-4 py-3 text-right">{lot.avg_weight_kg ? `${Number(lot.avg_weight_kg).toFixed(1)} kg` : '-'}</td>
                <td className="px-4 py-3 text-right">{lot.gmd_kg ? `${Number(lot.gmd_kg).toFixed(3)}` : '-'}</td>
                <td className="px-4 py-3 text-right">{lot.roi_percent ? `${Number(lot.roi_percent).toFixed(1)}%` : '-'}</td>
                <td className="px-4 py-3 text-center">
                  <span className={`text-xs px-2 py-1 rounded-full ${lot.status === 'active' ? 'bg-green-100 text-green-700' : 'bg-neutral-100 text-neutral-500'}`}>{lot.status}</span>
                </td>
                <td className="px-4 py-3">
                  <button onClick={() => deleteLot.mutate(lot.id)} className="text-red-400 hover:text-red-600"><Trash2 className="h-4 w-4" /></button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
EOF

# ==================== LOT DETAIL ====================
cat > "$BASE/pages/LotDetail.tsx" << 'EOF'
import { useParams, Link } from 'react-router-dom'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus, ArrowLeft } from 'lucide-react'
import { useState } from 'react'

export default function LotDetail() {
  const { id } = useParams()
  const { data, isLoading } = useFetch(`/lots/${id}`)
  const { data: animalsData } = useFetch('/animals', { 'filter[lot_id]': id, per_page: 100 })
  const createAnimal = useCreate('/animals')
  const createWeight = useCreate(`/animals/__ID__/weights`)
  const closeLot = useCreate(`/lots/${id}/close`)
  const [showAnimal, setShowAnimal] = useState(false)
  const [showWeight, setShowWeight] = useState(false)
  const [animalForm, setAnimalForm] = useState({ lot_id: id || '', farm_id: '', tag: '', sex: 'male', breed: '', category: 'yearling', initial_weight_kg: '', entry_date: '', purchase_cost: '' })
  const [weightAnimal, setWeightAnimal] = useState('')
  const [weightKg, setWeightKg] = useState('')
  const lot = data?.data

  if (isLoading) return <div className="text-neutral-500">Carregando...</div>
  if (!lot) return <div className="text-red-500">Lote não encontrado</div>

  const animals = animalsData?.data ?? []

  return (
    <div>
      <Link to="/lots" className="flex items-center gap-2 text-sm text-neutral-500 hover:text-neutral-900 mb-4"><ArrowLeft className="h-4 w-4" /> Voltar</Link>

      <div className="flex justify-between items-start mb-6">
        <div>
          <h2 className="text-2xl font-bold">Lote {lot.code}</h2>
          <p className="text-neutral-500">{lot.description || lot.category}</p>
        </div>
        <div className="flex gap-2">
          {lot.status === 'active' && (
            <button onClick={() => closeLot.mutate({ end_date: new Date().toISOString().slice(0, 10) })}
              className="bg-orange-500 text-white px-4 py-2 rounded-md text-sm">Encerrar Lote</button>
          )}
          <button onClick={() => setShowAnimal(!showAnimal)}
            className="flex items-center gap-2 bg-neutral-900 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Animal</button>
          <button onClick={() => setShowWeight(!showWeight)}
            className="flex items-center gap-2 bg-neutral-700 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Pesagem</button>
        </div>
      </div>

      <div className="grid grid-cols-4 gap-4 mb-6">
        {[{l:'Quantidade',v:lot.quantity},{l:'Peso Médio',v:lot.avg_weight_kg?`${Number(lot.avg_weight_kg).toFixed(1)} kg`:'-'},{l:'GMD',v:lot.gmd_kg?`${Number(lot.gmd_kg).toFixed(3)} kg/dia`:'-'},{l:'ROI',v:lot.roi_percent?`${Number(lot.roi_percent).toFixed(1)}%`:'-'},{l:'Capital',v:`R$ ${Number(lot.capital_invested || 0).toLocaleString()}`},{l:'Custos',v:`R$ ${Number(lot.total_costs || 0).toLocaleString()}`},{l:'Receitas',v:`R$ ${Number(lot.total_revenues || 0).toLocaleString()}`},{l:'Status',v:lot.status}].map(({l,v})=>(
          <div key={l} className="bg-white rounded-xl border p-3"><div className="text-xs text-neutral-500">{l}</div><div className="font-semibold">{v}</div></div>
        ))}
      </div>

      {showAnimal && (
        <form onSubmit={e => { e.preventDefault(); createAnimal.mutate(animalForm); setShowAnimal(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-3 gap-3">
          <input placeholder="Brinco" value={animalForm.tag} onChange={e => setAnimalForm({...animalForm, tag: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <select value={animalForm.sex} onChange={e => setAnimalForm({...animalForm, sex: e.target.value})} className="border rounded-md px-3 py-2 text-sm">
            <option value="male">Macho</option><option value="female">Fêmea</option></select>
          <input placeholder="Raça" value={animalForm.breed} onChange={e => setAnimalForm({...animalForm, breed: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input type="number" step="0.1" placeholder="Peso inicial (kg)" value={animalForm.initial_weight_kg} onChange={e => setAnimalForm({...animalForm, initial_weight_kg: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="date" value={animalForm.entry_date} onChange={e => setAnimalForm({...animalForm, entry_date: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input placeholder="Fazenda ID" value={animalForm.farm_id} onChange={e => setAnimalForm({...animalForm, farm_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-3">Adicionar Animal</button>
        </form>
      )}

      {showWeight && (
        <form onSubmit={e => { e.preventDefault(); createWeight.mutate({ animal_id: weightAnimal, weight_kg: Number(weightKg), weighed_at: new Date().toISOString().slice(0,10) }); setShowWeight(false) }}
          className="bg-white rounded-xl border p-4 mb-4 flex gap-3">
          <input placeholder="Animal ID" value={weightAnimal} onChange={e => setWeightAnimal(e.target.value)} className="border rounded-md px-3 py-2 text-sm flex-1" required />
          <input type="number" step="0.1" placeholder="Peso (kg)" value={weightKg} onChange={e => setWeightKg(e.target.value)} className="border rounded-md px-3 py-2 text-sm w-40" required />
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm">Registrar Pesagem</button>
        </form>
      )}

      <h3 className="font-semibold mb-3">Animais ({animals.length})</h3>
      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-neutral-50 border-b">
            <tr>
              <th className="text-left px-4 py-3">Brinco</th><th className="text-left px-4 py-3">Sexo</th><th className="text-left px-4 py-3">Raça</th>
              <th className="text-right px-4 py-3">Peso Inicial</th><th className="text-right px-4 py-3">Peso Atual</th><th className="text-center px-4 py-3">Status</th>
            </tr>
          </thead>
          <tbody>
            {animals.map((a: any) => (
              <tr key={a.id} className="border-b hover:bg-neutral-50">
                <td className="px-4 py-3 font-medium">{a.tag}</td><td className="px-4 py-3 text-neutral-500">{a.sex}</td>
                <td className="px-4 py-3 text-neutral-500">{a.breed || '-'}</td>
                <td className="px-4 py-3 text-right">{Number(a.initial_weight_kg).toFixed(1)} kg</td>
                <td className="px-4 py-3 text-right">{a.current_weight_kg ? `${Number(a.current_weight_kg).toFixed(1)} kg` : '-'}</td>
                <td className="px-4 py-3 text-center"><span className={`text-xs px-2 py-1 rounded-full ${a.status === 'active' ? 'bg-green-100 text-green-700' : 'bg-neutral-100 text-neutral-500'}`}>{a.status}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
EOF

# ==================== FINANCIAL ====================
cat > "$BASE/pages/Financial.tsx" << 'EOF'
import { useState } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus } from 'lucide-react'

export default function Financial() {
  const { data: costsData } = useFetch('/costs', { per_page: 50 })
  const { data: revenuesData } = useFetch('/revenues', { per_page: 50 })
  const { data: cashFlow } = useFetch('/cash-flow')
  const createCost = useCreate('/costs')
  const createRevenue = useCreate('/revenues')
  const [showCost, setShowCost] = useState(false)
  const [showRevenue, setShowRevenue] = useState(false)
  const [costForm, setCostForm] = useState({ category_id: '', description: '', amount: '', cost_date: '', lot_id: '', farm_id: '' })
  const [revenueForm, setRevenueForm] = useState({ category_id: '', description: '', amount: '', revenue_date: '', lot_id: '', farm_id: '' })

  const costs = costsData?.data ?? []
  const revenues = revenuesData?.data ?? []
  const cf = cashFlow?.data

  return (
    <div>
      <h2 className="text-2xl font-bold mb-6">Financeiro</h2>

      <div className="grid grid-cols-3 gap-4 mb-6">
        <div className="bg-white rounded-xl border p-4"><div className="text-sm text-neutral-500">Receitas</div><div className="text-xl font-bold text-green-600">R$ {Number(cf?.total_income || 0).toLocaleString()}</div></div>
        <div className="bg-white rounded-xl border p-4"><div className="text-sm text-neutral-500">Despesas</div><div className="text-xl font-bold text-red-600">R$ {Number(cf?.total_expense || 0).toLocaleString()}</div></div>
        <div className="bg-white rounded-xl border p-4"><div className="text-sm text-neutral-500">Saldo</div><div className="text-xl font-bold">R$ {Number(cf?.closing_balance || 0).toLocaleString()}</div></div>
      </div>

      <div className="flex gap-4 mb-6">
        <button onClick={() => { setShowCost(!showCost); setShowRevenue(false) }} className="flex items-center gap-2 bg-red-50 text-red-700 px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Nova Despesa</button>
        <button onClick={() => { setShowRevenue(!showRevenue); setShowCost(false) }} className="flex items-center gap-2 bg-green-50 text-green-700 px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Nova Receita</button>
      </div>

      {showCost && (
        <form onSubmit={e => { e.preventDefault(); createCost.mutate(costForm); setShowCost(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-3 gap-3">
          <input placeholder="Descrição" value={costForm.description} onChange={e => setCostForm({...costForm, description: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="number" step="0.01" placeholder="Valor" value={costForm.amount} onChange={e => setCostForm({...costForm, amount: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="date" value={costForm.cost_date} onChange={e => setCostForm({...costForm, cost_date: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input placeholder="Lote ID (opcional)" value={costForm.lot_id} onChange={e => setCostForm({...costForm, lot_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Fazenda ID (opcional)" value={costForm.farm_id} onChange={e => setCostForm({...costForm, farm_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Categoria ID" value={costForm.category_id} onChange={e => setCostForm({...costForm, category_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-3">Registrar Despesa</button>
        </form>
      )}

      {showRevenue && (
        <form onSubmit={e => { e.preventDefault(); createRevenue.mutate(revenueForm); setShowRevenue(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-3 gap-3">
          <input placeholder="Descrição" value={revenueForm.description} onChange={e => setRevenueForm({...revenueForm, description: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="number" step="0.01" placeholder="Valor" value={revenueForm.amount} onChange={e => setRevenueForm({...revenueForm, amount: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="date" value={revenueForm.revenue_date} onChange={e => setRevenueForm({...revenueForm, revenue_date: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input placeholder="Lote ID (opcional)" value={revenueForm.lot_id} onChange={e => setRevenueForm({...revenueForm, lot_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Fazenda ID (opcional)" value={revenueForm.farm_id} onChange={e => setRevenueForm({...revenueForm, farm_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Categoria ID" value={revenueForm.category_id} onChange={e => setRevenueForm({...revenueForm, category_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-3">Registrar Receita</button>
        </form>
      )}

      <div className="grid grid-cols-2 gap-6">
        <div>
          <h3 className="font-semibold mb-3">Despesas</h3>
          <div className="bg-white rounded-xl border overflow-hidden">
            <table className="w-full text-sm">
              <thead className="bg-neutral-50 border-b"><tr><th className="text-left px-4 py-3">Descrição</th><th className="text-right px-4 py-3">Valor</th><th className="text-left px-4 py-3">Data</th><th className="text-center px-4 py-3">Status</th></tr></thead>
              <tbody>{costs.map((c: any) => (
                <tr key={c.id} className="border-b"><td className="px-4 py-3">{c.description}</td><td className="px-4 py-3 text-right text-red-600">R$ {Number(c.amount).toLocaleString()}</td><td className="px-4 py-3 text-neutral-500">{c.cost_date}</td><td className="px-4 py-3 text-center"><span className={`text-xs px-2 py-1 rounded-full ${c.status === 'paid' ? 'bg-green-100 text-green-700' : 'bg-yellow-100 text-yellow-700'}`}>{c.status}</span></td></tr>
              ))}</tbody>
            </table>
          </div>
        </div>
        <div>
          <h3 className="font-semibold mb-3">Receitas</h3>
          <div className="bg-white rounded-xl border overflow-hidden">
            <table className="w-full text-sm">
              <thead className="bg-neutral-50 border-b"><tr><th className="text-left px-4 py-3">Descrição</th><th className="text-right px-4 py-3">Valor</th><th className="text-left px-4 py-3">Data</th><th className="text-center px-4 py-3">Status</th></tr></thead>
              <tbody>{revenues.map((r: any) => (
                <tr key={r.id} className="border-b"><td className="px-4 py-3">{r.description}</td><td className="px-4 py-3 text-right text-green-600">R$ {Number(r.amount).toLocaleString()}</td><td className="px-4 py-3 text-neutral-500">{r.revenue_date}</td><td className="px-4 py-3 text-center"><span className={`text-xs px-2 py-1 rounded-full ${r.status === 'received' ? 'bg-green-100 text-green-700' : 'bg-yellow-100 text-yellow-700'}`}>{r.status}</span></td></tr>
              ))}</tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  )
}
EOF

# ==================== COMMERCIAL ====================
cat > "$BASE/pages/Commercial.tsx" << 'EOF'
import { useState } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus } from 'lucide-react'

export default function Commercial() {
  const { data: salesData } = useFetch('/sales', { per_page: 50 })
  const { data: lotsData } = useFetch('/lots', { per_page: 50, 'filter[status]': 'active' })
  const createSale = useCreate('/sales')
  const [showSale, setShowSale] = useState(false)
  const [saleForm, setSaleForm] = useState({ lot_id: '', customer_id: '', farm_id: '', sale_date: '', price_per_arroba: '', discounts: '0', commissions: '0', taxes: '0', items: [{ animal_id: '', weight_kg: '' }] })

  const sales = salesData?.data ?? []

  return (
    <div>
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-2xl font-bold">Comercial</h2>
        <button onClick={() => setShowSale(!showSale)} className="flex items-center gap-2 bg-neutral-900 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Nova Venda</button>
      </div>

      {showSale && (
        <form onSubmit={e => { e.preventDefault(); createSale.mutate(saleForm); setShowSale(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-3 gap-3">
          <select value={saleForm.lot_id} onChange={e => setSaleForm({...saleForm, lot_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required>
            <option value="">Selecione o lote</option>
            {(lotsData?.data ?? []).map((l: any) => <option key={l.id} value={l.id}>{l.code}</option>)}
          </select>
          <input placeholder="Cliente ID" value={saleForm.customer_id} onChange={e => setSaleForm({...saleForm, customer_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input placeholder="Fazenda ID" value={saleForm.farm_id} onChange={e => setSaleForm({...saleForm, farm_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="date" value={saleForm.sale_date} onChange={e => setSaleForm({...saleForm, sale_date: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="number" step="0.01" placeholder="Preço por @" value={saleForm.price_per_arroba} onChange={e => setSaleForm({...saleForm, price_per_arroba: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="number" step="0.01" placeholder="Descontos" value={saleForm.discounts} onChange={e => setSaleForm({...saleForm, discounts: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          {saleForm.items.map((item, i) => (
            <div key={i} className="col-span-3 flex gap-3">
              <input placeholder="Animal ID" value={item.animal_id} onChange={e => { const items = [...saleForm.items]; items[i]!.animal_id = e.target.value; setSaleForm({...saleForm, items}) }} className="border rounded-md px-3 py-2 text-sm flex-1" required />
              <input type="number" step="0.1" placeholder="Peso (kg)" value={item.weight_kg} onChange={e => { const items = [...saleForm.items]; items[i]!.weight_kg = e.target.value; setSaleForm({...saleForm, items}) }} className="border rounded-md px-3 py-2 text-sm w-40" required />
              {i > 0 && <button onClick={() => setSaleForm({...saleForm, items: saleForm.items.filter((_, j) => j !== i)})} className="text-red-500">Remover</button>}
            </div>
          ))}
          <button type="button" onClick={() => setSaleForm({...saleForm, items: [...saleForm.items, { animal_id: '', weight_kg: '' }]})} className="text-blue-600 text-sm col-span-3">+ Adicionar animal</button>
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-3">Registrar Venda</button>
        </form>
      )}

      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-neutral-50 border-b"><tr><th className="text-left px-4 py-3">Data</th><th className="text-right px-4 py-3">Qtd</th><th className="text-right px-4 py-3">Peso Total</th><th className="text-right px-4 py-3">Preço/@</th><th className="text-right px-4 py-3">Bruto</th><th className="text-right px-4 py-3">Líquido</th></tr></thead>
          <tbody>{sales.map((s: any) => (
            <tr key={s.id} className="border-b"><td className="px-4 py-3">{s.sale_date}</td><td className="px-4 py-3 text-right">{s.quantity}</td><td className="px-4 py-3 text-right">{Number(s.total_weight_kg).toFixed(1)} kg</td><td className="px-4 py-3 text-right">R$ {Number(s.price_per_arroba).toFixed(2)}</td><td className="px-4 py-3 text-right">R$ {Number(s.gross_amount).toLocaleString()}</td><td className="px-4 py-3 text-right font-medium">R$ {Number(s.net_amount).toLocaleString()}</td></tr>
          ))}</tbody>
        </table>
      </div>
    </div>
  )
}
EOF

# ==================== SUPPLIERS / CUSTOMERS ====================
cat > "$BASE/pages/Suppliers.tsx" << 'EOF'
import { useState } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus } from 'lucide-react'

export default function Suppliers() {
  const { data, isLoading } = useFetch('/suppliers', { per_page: 50 })
  const createSupplier = useCreate('/suppliers')
  const [showForm, setShowForm] = useState(false)
  const [form, setForm] = useState({ name: '', document: '', email: '', phone: '', category: 'animal_supplier' })
  const suppliers = data?.data ?? []
  if (isLoading) return <div className="text-neutral-500">Carregando...</div>
  return (
    <div>
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-2xl font-bold">Fornecedores</h2>
        <button onClick={() => setShowForm(!showForm)} className="flex items-center gap-2 bg-neutral-900 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Novo</button>
      </div>
      {showForm && (
        <form onSubmit={e => { e.preventDefault(); createSupplier.mutate(form); setShowForm(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-2 gap-3">
          <input placeholder="Nome" value={form.name} onChange={e => setForm({...form, name: e.target.value})} className="border rounded-md px-3 py-2 text-sm col-span-2" required />
          <input placeholder="Documento" value={form.document} onChange={e => setForm({...form, document: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Telefone" value={form.phone} onChange={e => setForm({...form, phone: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input type="email" placeholder="E-mail" value={form.email} onChange={e => setForm({...form, email: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <select value={form.category} onChange={e => setForm({...form, category: e.target.value})} className="border rounded-md px-3 py-2 text-sm">
            <option value="animal_supplier">Fornecedor de Animais</option><option value="feed_supplier">Insumos</option><option value="vet">Veterinário</option><option value="other">Outro</option></select>
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-2">Cadastrar</button>
        </form>
      )}
      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-neutral-50 border-b"><tr><th className="text-left px-4 py-3">Nome</th><th className="text-left px-4 py-3">Documento</th><th className="text-left px-4 py-3">Telefone</th><th className="text-left px-4 py-3">Categoria</th></tr></thead>
          <tbody>{suppliers.map((s: any) => (
            <tr key={s.id} className="border-b"><td className="px-4 py-3 font-medium">{s.name}</td><td className="px-4 py-3 text-neutral-500">{s.document || '-'}</td><td className="px-4 py-3">{s.phone || '-'}</td><td className="px-4 py-3 text-neutral-500">{s.category}</td></tr>
          ))}</tbody>
        </table>
      </div>
    </div>
  )
}
EOF

cat > "$BASE/pages/Customers.tsx" << 'EOF'
import { useState } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus } from 'lucide-react'

export default function Customers() {
  const { data, isLoading } = useFetch('/customers', { per_page: 50 })
  const createCustomer = useCreate('/customers')
  const [showForm, setShowForm] = useState(false)
  const [form, setForm] = useState({ name: '', document: '', email: '', phone: '', customer_type: 'slaughterhouse' })
  const customers = data?.data ?? []
  if (isLoading) return <div className="text-neutral-500">Carregando...</div>
  return (
    <div>
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-2xl font-bold">Clientes</h2>
        <button onClick={() => setShowForm(!showForm)} className="flex items-center gap-2 bg-neutral-900 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Novo</button>
      </div>
      {showForm && (
        <form onSubmit={e => { e.preventDefault(); createCustomer.mutate(form); setShowForm(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-2 gap-3">
          <input placeholder="Nome" value={form.name} onChange={e => setForm({...form, name: e.target.value})} className="border rounded-md px-3 py-2 text-sm col-span-2" required />
          <input placeholder="Documento" value={form.document} onChange={e => setForm({...form, document: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Telefone" value={form.phone} onChange={e => setForm({...form, phone: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input type="email" placeholder="E-mail" value={form.email} onChange={e => setForm({...form, email: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <select value={form.customer_type} onChange={e => setForm({...form, customer_type: e.target.value})} className="border rounded-md px-3 py-2 text-sm">
            <option value="slaughterhouse">Frigorífico</option><option value="broker">Intermediador</option><option value="other">Outro</option></select>
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-2">Cadastrar</button>
        </form>
      )}
      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-neutral-50 border-b"><tr><th className="text-left px-4 py-3">Nome</th><th className="text-left px-4 py-3">Documento</th><th className="text-left px-4 py-3">Telefone</th><th className="text-left px-4 py-3">Tipo</th></tr></thead>
          <tbody>{customers.map((c: any) => (
            <tr key={c.id} className="border-b"><td className="px-4 py-3 font-medium">{c.name}</td><td className="px-4 py-3 text-neutral-500">{c.document || '-'}</td><td className="px-4 py-3">{c.phone || '-'}</td><td className="px-4 py-3 text-neutral-500">{c.customer_type}</td></tr>
          ))}</tbody>
        </table>
      </div>
    </div>
  )
}
EOF

echo "Frontend pages created."
