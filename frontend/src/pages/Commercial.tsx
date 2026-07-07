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
