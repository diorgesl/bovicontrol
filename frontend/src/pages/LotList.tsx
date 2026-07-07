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
