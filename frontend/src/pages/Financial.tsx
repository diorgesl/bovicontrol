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
