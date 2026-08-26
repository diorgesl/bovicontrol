import { useState } from 'react'
import { Link } from 'react-router-dom'
import { useFetch, useCreate, useUpdate, useDelete } from '../hooks/useApi'
import { useFarms } from '../hooks/useSelects'
import FieldSelect from '../components/ui/FieldSelect'
import { label, lotCategory } from '../lib/labels'
import { Plus, Pencil, Trash2, Eye } from 'lucide-react'

const Field = ({ label, children }: { label: string; children: React.ReactNode }) => (
  <div><label className="block text-[0.6875rem] font-semibold uppercase tracking-wider text-steel mb-1">{label}</label>{children}</div>
)
const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />
const Select = (p: any) => <select {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />

export default function LotList() {
  const { data, isLoading } = useFetch('/lots', { per_page: 50 })
  const createLot = useCreate('/lots')
  const updateLot = useUpdate('/lots')
  const deleteLot = useDelete('/lots')
  const [show, setShow] = useState(false)
  const [editId, setEditId] = useState<string | null>(null)
  const [f, setF] = useState({ farm_id: '', code: '', category: 'fattening', purpose: 'fattening', start_date: '', expected_end_date: '', description: '', capital_invested: '', females_count: '', males_count: '' })

  const { options: farmOptions } = useFarms()
  const lots = data?.data ?? []
  if (isLoading) return <div className="text-steel text-sm">Carregando...</div>

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div>
          <h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Lotes</h2>
          <p className="text-steel text-sm mt-1">{lots.length} lotes</p>
        </div>
        <button onClick={() => setShow(!show)} className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2.5 rounded-md inline-flex items-center gap-2 transition-colors">
          <Plus className="h-4 w-4" /> Novo lote
        </button>
      </div>

      {show && (
        <form onSubmit={e => { e.preventDefault(); const payload: any = { ...f }; if (!payload.expected_end_date) delete payload.expected_end_date; if (!payload.description) delete payload.description; if (!payload.capital_invested) delete payload.capital_invested; if (!payload.females_count) delete payload.females_count; if (!payload.males_count) delete payload.males_count; const action = editId ? updateLot.mutateAsync({ id: editId, ...payload }) : createLot.mutateAsync(payload); action.then(() => { setShow(false); setEditId(null) }).catch(() => {}) }} className="bg-white border border-sand rounded-lg p-5 mb-6 grid grid-cols-2 md:grid-cols-4 gap-4 shadow-sm">
          <div className="col-span-2 md:col-span-1"><Field label="Código"><Input placeholder="ex: L22" value={f.code} onChange={(e: any) => setF({...f, code: e.target.value})} required /></Field></div>
          <Field label="Categoria">
            <Select value={f.category} onChange={(e: any) => setF({...f, category: e.target.value})}>
              <option value="fattening">Engorda</option><option value="rearing">Recria</option><option value="finishing">Terminação</option><option value="purchase">Compra</option>
            </Select>
          </Field>
          <Field label="Início"><Input type="date" value={f.start_date} onChange={(e: any) => setF({...f, start_date: e.target.value})} required /></Field>
          <Field label="Venda prevista"><Input type="date" value={f.expected_end_date} onChange={(e: any) => setF({...f, expected_end_date: e.target.value})} /></Field>
          <div className="col-span-2"><FieldSelect label="Fazenda" options={farmOptions} value={f.farm_id} onChange={(e: any) => setF({...f, farm_id: e.target.value})} required /></div>
          <Field label="Investimento (R$)">
            <Input type="number" step="0.01" placeholder="0,00" value={f.capital_invested}
              onChange={(e: any) => setF({...f, capital_invested: e.target.value})} />
          </Field>
          <Field label="Fêmeas (qtd.)">
            <Input type="number" step="1" min="0" placeholder="0" value={f.females_count}
              onChange={(e: any) => setF({...f, females_count: e.target.value})} />
          </Field>
          <Field label="Machos (qtd.)">
            <Input type="number" step="1" min="0" placeholder="0" value={f.males_count}
              onChange={(e: any) => setF({...f, males_count: e.target.value})} />
          </Field>
          {(createLot.isError || updateLot.isError) && (
            <div className="col-span-2 md:col-span-4 text-sm text-clay bg-clay/5 border border-clay/20 rounded-md px-3 py-2">
              {(createLot.error as any)?.response?.data?.error?.message
                || (updateLot.error as any)?.response?.data?.error?.message
                || (createLot.error as any)?.response?.data?.message
                || (updateLot.error as any)?.response?.data?.message
                || 'Erro ao salvar lote'}
            </div>
          )}
          <div className="col-span-2 md:col-span-4 flex gap-3">
            <button type="submit" disabled={createLot.isPending || updateLot.isPending} className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md transition-colors disabled:opacity-50 disabled:cursor-not-allowed">
              {createLot.isPending || updateLot.isPending ? 'Salvando...' : editId ? 'Salvar' : 'Criar lote'}
            </button>
            <button type="button" onClick={() => { setShow(false); setEditId(null) }} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md hover:border-leather hover:text-leather transition-colors">Cancelar</button>
          </div>
        </form>
      )}

      <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
        <table className="w-full">
          <thead>
            <tr className="border-b border-sand bg-linen/50">
              {['Código','Categoria','Animais','Peso méd.','GMD','ROI','Status',''].map(h => (
                <th key={h} className={`text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-5 py-3 ${h === 'Código' || h === 'Categoria' ? 'text-left' : h === '' ? 'w-10' : 'text-right'}`}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {lots.length === 0 && <tr><td colSpan={8} className="px-5 py-16 text-center text-steel text-sm">Nenhum lote cadastrado</td></tr>}
            {lots.map((lot: any) => (
              <tr key={lot.id} className="border-b border-sand/50 hover:bg-cream transition-colors">
                <td className="px-5 py-3.5"><Link to={`/lots/${lot.id}`} className="font-semibold text-ink hover:text-brass transition-colors">{lot.code}</Link></td>
                <td className="px-5 py-3.5 text-steel text-sm">{label(lotCategory, lot.category)}</td>
                <td className="px-5 py-3.5 text-right font-medium text-sm">{lot.quantity}</td>
                <td className="px-5 py-3.5 text-right text-sm">{lot.avg_weight_kg ? `${Number(lot.avg_weight_kg).toFixed(0)} kg` : '-'}</td>
                <td className="px-5 py-3.5 text-right text-sm font-medium">{lot.gmd_kg ? Number(lot.gmd_kg).toFixed(3) : '-'}</td>
                <td className="px-5 py-3.5 text-right text-sm"><span className={Number(lot.roi_percent) > 0 ? 'text-moss font-medium' : 'text-clay'}>{lot.roi_percent ? `${Number(lot.roi_percent).toFixed(1)}%` : '-'}</span></td>
                <td className="px-5 py-3.5 text-center"><span className={`inline-flex text-[0.625rem] font-bold uppercase tracking-wider px-2 py-0.5 rounded-full ${lot.status === 'active' ? 'bg-moss/10 text-moss' : 'bg-steel/10 text-steel'}`}>{lot.status}</span></td>
                <td className="px-5 py-3.5">
                  <div className="flex items-center gap-1 justify-end">
                    <Link to={`/lots/${lot.id}`} className="p-1.5 text-steel/40 hover:text-ink transition-colors rounded" title="Ver"><Eye className="h-3.5 w-3.5" /></Link>
                    <button onClick={() => { setF({ farm_id: lot.farm_id, code: lot.code, category: lot.category, purpose: lot.purpose, start_date: lot.start_date, expected_end_date: lot.expected_end_date || '', description: lot.description || '', capital_invested: lot.capital_invested ? String(Number(lot.capital_invested)) : '', females_count: lot.females_count ? String(lot.females_count) : '', males_count: lot.males_count ? String(lot.males_count) : '' }); setEditId(lot.id); setShow(true) }} className="p-1.5 text-steel/40 hover:text-brass transition-colors rounded" title="Editar"><Pencil className="h-3.5 w-3.5" /></button>
                    <button onClick={() => { if (confirm('Excluir?')) deleteLot.mutate(lot.id) }} className="p-1.5 text-steel/40 hover:text-clay transition-colors rounded" title="Excluir"><Trash2 className="h-3.5 w-3.5" /></button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
