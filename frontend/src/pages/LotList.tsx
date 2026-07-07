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

  if (isLoading) return <div className="text-[#6B7B8D] text-sm">Carregando...</div>

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div>
          <h2 className="font-display text-[1.75rem] font-semibold text-[#1B2838] tracking-tight mb-1">Lotes</h2>
          <p className="text-[#6B7B8D] text-sm">{lots.length} lotes cadastrados</p>
        </div>
        <button onClick={() => setShowForm(!showForm)} className="btn-primary">
          <Plus className="h-4 w-4" /> Novo lote
        </button>
      </div>

      {showForm && (
        <form onSubmit={e => { e.preventDefault(); createLot.mutate(form); setShowForm(false) }}
          className="card p-5 mb-6 grid grid-cols-2 md:grid-cols-4 gap-4">
          <div className="col-span-2 md:col-span-1">
            <label className="text-xs font-semibold uppercase tracking-wider text-[#6B7B8D] mb-1 block">Código</label>
            <input placeholder="ex: L22" value={form.code} onChange={e => setForm({...form, code: e.target.value})}
              className="input-field w-full" required />
          </div>
          <div>
            <label className="text-xs font-semibold uppercase tracking-wider text-[#6B7B8D] mb-1 block">Categoria</label>
            <select value={form.category} onChange={e => setForm({...form, category: e.target.value})} className="input-field w-full">
              <option value="fattening">Engorda</option><option value="rearing">Recria</option>
              <option value="finishing">Terminação</option><option value="purchase">Compra</option>
            </select>
          </div>
          <div>
            <label className="text-xs font-semibold uppercase tracking-wider text-[#6B7B8D] mb-1 block">Início</label>
            <input type="date" value={form.start_date} onChange={e => setForm({...form, start_date: e.target.value})}
              className="input-field w-full" required />
          </div>
          <div>
            <label className="text-xs font-semibold uppercase tracking-wider text-[#6B7B8D] mb-1 block">Venda prevista</label>
            <input type="date" value={form.expected_end_date} onChange={e => setForm({...form, expected_end_date: e.target.value})}
              className="input-field w-full" />
          </div>
          <div className="col-span-2">
            <label className="text-xs font-semibold uppercase tracking-wider text-[#6B7B8D] mb-1 block">Fazenda ID</label>
            <input placeholder="ID da fazenda" value={form.farm_id} onChange={e => setForm({...form, farm_id: e.target.value})}
              className="input-field w-full" required />
          </div>
          <div className="col-span-2 md:col-span-4 flex gap-3">
            <button type="submit" className="btn-primary">Criar lote</button>
            <button type="button" onClick={() => setShowForm(false)} className="btn-secondary">Cancelar</button>
          </div>
        </form>
      )}

      <div className="card overflow-hidden">
        <table className="w-full">
          <thead>
            <tr className="border-b border-[#E8E2D8]">
              <th className="table-header text-left px-5 py-3">Código</th>
              <th className="table-header text-left px-5 py-3">Categoria</th>
              <th className="table-header text-right px-5 py-3">Animais</th>
              <th className="table-header text-right px-5 py-3">Peso méd.</th>
              <th className="table-header text-right px-5 py-3">GMD</th>
              <th className="table-header text-right px-5 py-3">ROI</th>
              <th className="table-header text-center px-5 py-3">Status</th>
              <th className="table-header px-5 py-3 w-10"></th>
            </tr>
          </thead>
          <tbody>
            {lots.length === 0 && (
              <tr><td colSpan={8} className="px-5 py-12 text-center text-[#6B7B8D] text-sm">Nenhum lote cadastrado. Crie seu primeiro lote acima.</td></tr>
            )}
            {lots.map((lot: any) => (
              <tr key={lot.id} className="table-row">
                <td className="px-5 py-3.5">
                  <Link to={`/lots/${lot.id}`} className="font-semibold text-[#1B2838] hover:text-[#B8860B] transition-colors">{lot.code}</Link>
                </td>
                <td className="px-5 py-3.5 text-[#6B7B8D] text-sm">{lot.category}</td>
                <td className="px-5 py-3.5 text-right font-medium">{lot.quantity}</td>
                <td className="px-5 py-3.5 text-right">{lot.avg_weight_kg ? `${Number(lot.avg_weight_kg).toFixed(0)} kg` : '-'}</td>
                <td className="px-5 py-3.5 text-right font-medium">{lot.gmd_kg ? Number(lot.gmd_kg).toFixed(3) : '-'}</td>
                <td className="px-5 py-3.5 text-right">
                  <span className={Number(lot.roi_percent) > 0 ? 'text-[#4A6741]' : 'text-[#C4553A]'}>
                    {lot.roi_percent ? `${Number(lot.roi_percent).toFixed(1)}%` : '-'}
                  </span>
                </td>
                <td className="px-5 py-3.5 text-center">
                  <span className={`inline-flex text-[0.6875rem] font-semibold uppercase tracking-wider px-2 py-1 rounded-full ${lot.status === 'active' ? 'badge-active' : 'badge-closed'}`}>{lot.status}</span>
                </td>
                <td className="px-5 py-3.5">
                  <button onClick={() => { if (confirm('Excluir este lote?')) deleteLot.mutate(lot.id) }} className="btn-danger">
                    <Trash2 className="h-3.5 w-3.5" />
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
