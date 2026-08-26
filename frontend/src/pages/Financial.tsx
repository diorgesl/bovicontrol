import { useState } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { useLots, useFarms, useCategories } from '../hooks/useSelects'
import FieldSelect from '../components/ui/FieldSelect'
import { label, costStatus, revenueStatus } from '../lib/labels'
import { Plus, Eye, Pencil, Trash2 } from 'lucide-react'

const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />

export default function Financial() {
  const { data: costsData } = useFetch('/costs', { per_page: 50 })
  const { data: revenuesData } = useFetch('/revenues', { per_page: 50 })
  const { data: cashFlow } = useFetch('/cash-flow')
  const createCost = useCreate('/costs')
  const createRevenue = useCreate('/revenues')
  const { options: lots } = useLots()
  const { options: farms } = useFarms()
  const { options: costCats } = useCategories('cost')
  const { options: revenueCats } = useCategories('revenue')

  const [showCost, setShowCost] = useState(false)
  const [showRevenue, setShowRevenue] = useState(false)
  const [cf, setCf] = useState({ category_id: '', description: '', amount: '', cost_date: '', lot_id: '', farm_id: '' })
  const [rf, setRf] = useState({ category_id: '', description: '', amount: '', revenue_date: '', lot_id: '', farm_id: '' })

  const costs = costsData?.data ?? []
  const revenues = revenuesData?.data ?? []
  const cfd = cashFlow?.data

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div><h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Financeiro</h2><p className="text-steel text-sm mt-1">Custos, receitas e fluxo de caixa</p></div>
        <div className="flex gap-2">
          <button onClick={() => { setShowCost(!showCost); setShowRevenue(false) }} className="bg-clay hover:bg-[#B04030] text-white font-medium text-sm px-4 py-2 rounded-md inline-flex items-center gap-2 transition-colors"><Plus className="h-4 w-4" /> Despesa</button>
          <button onClick={() => { setShowRevenue(!showRevenue); setShowCost(false) }} className="bg-moss hover:bg-[#3D5535] text-white font-medium text-sm px-4 py-2 rounded-md inline-flex items-center gap-2 transition-colors"><Plus className="h-4 w-4" /> Receita</button>
        </div>
      </div>

      <div className="grid grid-cols-3 gap-4 mb-6">
        {[{ l: 'Receitas', v: cfd?.total_income, c: 'text-moss', p: 'R$ ' },{ l: 'Despesas', v: cfd?.total_expense, c: 'text-clay', p: 'R$ ' },{ l: 'Saldo', v: cfd?.closing_balance, c: 'text-ink', p: '' }].map(({ l, v, c, p }) => (
          <div key={l} className="bg-white border border-sand rounded-lg p-5 shadow-sm">
            <div className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel">{l}</div>
            <div className={`font-display text-xl font-semibold mt-1 ${c}`}>{p}{Number(v || 0).toLocaleString()}</div>
          </div>
        ))}
      </div>

      {showCost && (
        <form onSubmit={e => { e.preventDefault(); createCost.mutateAsync(cf).then(() => { setShowCost(false); setCf({ category_id: '', description: '', amount: '', cost_date: '', lot_id: '', farm_id: '' }) }).catch(() => {}) }}
          className="bg-white border border-sand rounded-lg p-5 mb-4 grid grid-cols-3 gap-3 shadow-sm">
          <Input placeholder="Descrição" value={cf.description} onChange={(e: any) => setCf({...cf, description: e.target.value})} required />
          <Input type="number" step="0.01" placeholder="Valor (R$)" value={cf.amount} onChange={(e: any) => setCf({...cf, amount: e.target.value})} required />
          <Input type="date" value={cf.cost_date} onChange={(e: any) => setCf({...cf, cost_date: e.target.value})} required />
          <FieldSelect label="Categoria" options={costCats} value={cf.category_id} onChange={(e: any) => setCf({...cf, category_id: e.target.value})} required />
          <FieldSelect label="Lote" options={lots} value={cf.lot_id} onChange={(e: any) => setCf({...cf, lot_id: e.target.value})} placeholder="Geral (sem lote)" />
          <FieldSelect label="Fazenda" options={farms} value={cf.farm_id} onChange={(e: any) => setCf({...cf, farm_id: e.target.value})} placeholder="Geral (sem fazenda)" />
          <div className="col-span-3 flex gap-3">
            <button type="submit" className="bg-clay hover:bg-[#B04030] text-white font-medium text-sm px-4 py-2 rounded-md transition-colors">Registrar despesa</button>
            <button type="button" onClick={() => setShowCost(false)} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md">Cancelar</button>
          </div>
        </form>
      )}

      {showRevenue && (
        <form onSubmit={e => { e.preventDefault(); createRevenue.mutateAsync(rf).then(() => { setShowRevenue(false); setRf({ category_id: '', description: '', amount: '', revenue_date: '', lot_id: '', farm_id: '' }) }).catch(() => {}) }}
          className="bg-white border border-sand rounded-lg p-5 mb-4 grid grid-cols-3 gap-3 shadow-sm">
          <Input placeholder="Descrição" value={rf.description} onChange={(e: any) => setRf({...rf, description: e.target.value})} required />
          <Input type="number" step="0.01" placeholder="Valor (R$)" value={rf.amount} onChange={(e: any) => setRf({...rf, amount: e.target.value})} required />
          <Input type="date" value={rf.revenue_date} onChange={(e: any) => setRf({...rf, revenue_date: e.target.value})} required />
          <FieldSelect label="Categoria" options={revenueCats} value={rf.category_id} onChange={(e: any) => setRf({...rf, category_id: e.target.value})} required />
          <FieldSelect label="Lote" options={lots} value={rf.lot_id} onChange={(e: any) => setRf({...rf, lot_id: e.target.value})} placeholder="Geral (sem lote)" />
          <FieldSelect label="Fazenda" options={farms} value={rf.farm_id} onChange={(e: any) => setRf({...rf, farm_id: e.target.value})} placeholder="Geral (sem fazenda)" />
          <div className="col-span-3 flex gap-3">
            <button type="submit" className="bg-moss hover:bg-[#3D5535] text-white font-medium text-sm px-4 py-2 rounded-md transition-colors">Registrar receita</button>
            <button type="button" onClick={() => setShowRevenue(false)} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md">Cancelar</button>
          </div>
        </form>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {[{ title: 'Despesas', data: costs, c: 'text-clay', map: costStatus }, { title: 'Receitas', data: revenues, c: 'text-moss', map: revenueStatus }].map(({ title, data, c, map }) => (
          <div key={title}>
            <h3 className="font-display text-lg font-semibold text-ink mb-3">{title}</h3>
            <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
              <table className="w-full">
                <thead><tr className="border-b border-sand bg-linen/50">{['Descrição','Valor','Data','Status',''].map(h => <th key={h} className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-4 py-3 text-left">{h}</th>)}</tr></thead>
                <tbody>
                  {data.length === 0 && <tr><td colSpan={5} className="px-4 py-12 text-center text-steel text-sm">Nenhum registro</td></tr>}
                  {data.map((r: any) => (
                    <tr key={r.id} className="border-b border-sand/50 hover:bg-cream transition-colors">
                      <td className="px-4 py-3 text-sm">{r.description}</td>
                      <td className={`px-4 py-3 text-sm font-medium ${c}`}>R$ {Number(r.amount).toLocaleString()}</td>
                      <td className="px-4 py-3 text-steel text-sm">{r.cost_date || r.revenue_date}</td>
                      <td className="px-4 py-3"><span className={`inline-flex text-[0.625rem] font-bold uppercase tracking-wider px-2 py-0.5 rounded-full ${r.status === 'paid' || r.status === 'received' ? 'bg-moss/10 text-moss' : 'bg-brass/10 text-brass'}`}>{label(map, r.status)}</span></td>
                      <td className="px-4 py-3 flex gap-1"><button className="text-steel/40 hover:text-ink transition-colors"><Eye className="h-3.5 w-3.5" /></button><button className="text-steel/40 hover:text-brass transition-colors"><Pencil className="h-3.5 w-3.5" /></button><button className="text-steel/40 hover:text-clay transition-colors"><Trash2 className="h-3.5 w-3.5" /></button></td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}
