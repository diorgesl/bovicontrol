import { useState } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus, Eye, Trash2 } from 'lucide-react'

const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />
const Select = (p: any) => <select {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />

export default function Commercial() {
  const { data: salesData } = useFetch('/sales', { per_page: 50 })
  const { data: lotsData } = useFetch('/lots', { per_page: 50, 'filter[status]': 'active' })
  const createSale = useCreate('/sales')
  const [show, setShow] = useState(false)
  const [sf, setSf] = useState({ lot_id: '', customer_id: '', farm_id: '', sale_date: '', price_per_arroba: '', discounts: '0', commissions: '0', taxes: '0', items: [{ animal_id: '', weight_kg: '' }] })
  const sales = salesData?.data ?? []

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div>
          <h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Comercial</h2>
          <p className="text-steel text-sm mt-1">Vendas e histórico</p>
        </div>
        <button onClick={() => setShow(!show)} className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md inline-flex items-center gap-2 transition-colors"><Plus className="h-4 w-4" /> Nova venda</button>
      </div>

      {show && (
        <form onSubmit={e => { e.preventDefault(); createSale.mutate(sf); setShow(false) }}
          className="bg-white border border-sand rounded-lg p-5 mb-6 grid grid-cols-3 gap-3 shadow-sm">
          <div><label className="block text-[0.6875rem] font-semibold uppercase tracking-wider text-steel mb-1">Lote</label>
            <Select value={sf.lot_id} onChange={(e: any) => setSf({...sf, lot_id: e.target.value})} required>
              <option value="">Selecione...</option>{(lotsData?.data ?? []).map((l: any) => <option key={l.id} value={l.id}>{l.code}</option>)}
            </Select>
          </div>
          <Input placeholder="Cliente ID" value={sf.customer_id} onChange={(e: any) => setSf({...sf, customer_id: e.target.value})} required />
          <Input placeholder="Fazenda ID" value={sf.farm_id} onChange={(e: any) => setSf({...sf, farm_id: e.target.value})} required />
          <Input type="date" value={sf.sale_date} onChange={(e: any) => setSf({...sf, sale_date: e.target.value})} required />
          <Input type="number" step="0.01" placeholder="Preço por @" value={sf.price_per_arroba} onChange={(e: any) => setSf({...sf, price_per_arroba: e.target.value})} required />
          <Input type="number" step="0.01" placeholder="Descontos" value={sf.discounts} onChange={(e: any) => setSf({...sf, discounts: e.target.value})} />
          {sf.items.map((item, i) => (
            <div key={i} className="col-span-3 flex gap-3 items-end">
              <div className="flex-1"><Input placeholder="Animal ID" value={item.animal_id} onChange={(e: any) => { const items = [...sf.items]; items[i] = {...items[i]!, animal_id: e.target.value}; setSf({...sf, items}) }} required /></div>
              <div className="w-36"><Input type="number" step="0.1" placeholder="Peso (kg)" value={item.weight_kg} onChange={(e: any) => { const items = [...sf.items]; items[i] = {...items[i]!, weight_kg: e.target.value}; setSf({...sf, items}) }} required /></div>
              {i > 0 && <button type="button" onClick={() => setSf({...sf, items: sf.items.filter((_, j) => j !== i)})} className="text-clay text-sm pb-2">Remover</button>}
            </div>
          ))}
          <button type="button" onClick={() => setSf({...sf, items: [...sf.items, { animal_id: '', weight_kg: '' }]})} className="text-brass text-sm font-medium col-span-3">+ Adicionar animal</button>
          <div className="col-span-3 flex gap-3">
            <button type="submit" className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md transition-colors">Registrar venda</button>
            <button type="button" onClick={() => setShow(false)} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md">Cancelar</button>
          </div>
        </form>
      )}

      <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
        <table className="w-full">
          <thead><tr className="border-b border-sand bg-linen/50">{['Data','Qtd','Peso total','Preço/@','Bruto','Líquido',''].map(h => <th key={h} className={`text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-4 py-3 ${h === 'Data' ? 'text-left' : 'text-right'}`}>{h}</th>)}</tr></thead>
          <tbody>
            {sales.length === 0 && <tr><td colSpan={7} className="px-4 py-12 text-center text-steel text-sm">Nenhuma venda registrada</td></tr>}
            {sales.map((s: any) => (
              <tr key={s.id} className="border-b border-sand/50 hover:bg-cream transition-colors">
                <td className="px-4 py-3 text-sm">{s.sale_date}</td>
                <td className="px-4 py-3 text-right text-sm">{s.quantity}</td>
                <td className="px-4 py-3 text-right text-sm">{Number(s.total_weight_kg).toFixed(1)} kg</td>
                <td className="px-4 py-3 text-right text-sm">R$ {Number(s.price_per_arroba).toFixed(2)}</td>
                <td className="px-4 py-3 text-right text-sm">R$ {Number(s.gross_amount).toLocaleString()}</td>
                <td className="px-4 py-3 text-right text-sm font-semibold text-moss">R$ {Number(s.net_amount).toLocaleString()}</td>
                <td className="px-4 py-3 flex gap-1"><button className="text-steel/40 hover:text-ink transition-colors"><Eye className="h-3.5 w-3.5" /></button><button className="text-steel/40 hover:text-clay transition-colors"><Trash2 className="h-3.5 w-3.5" /></button></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
