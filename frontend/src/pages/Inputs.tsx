import { useState } from 'react'
import { useFetch, useCreate, useDelete } from '../hooks/useApi'
import { useLots, useFarms } from '../hooks/useSelects'
import FieldSelect from '../components/ui/FieldSelect'
import { Plus, Trash2, Syringe, FlaskConical, Pill, Package } from 'lucide-react'

const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />
const Field = ({ label, children }: { label: string; children: React.ReactNode }) => (
  <div><label className="block text-[0.6875rem] font-semibold uppercase tracking-wider text-steel mb-1">{label}</label>{children}</div>
)

const typeIcons: Record<string, any> = { vaccine: Syringe, supplement: FlaskConical, medicine: Pill, other: Package }
const typeLabel: Record<string, string> = { vaccine: 'Vacina', supplement: 'Suplemento', medicine: 'Medicamento', other: 'Outro' }

export default function Inputs() {
  const { data, isLoading } = useFetch('/inputs', { per_page: 50 })
  const createInput = useCreate('/inputs')
  const deleteInput = useDelete('/inputs')
  const [show, setShow] = useState(false)
  const [f, setF] = useState({ farm_id: '', lot_id: '', name: '', type: 'vaccine', applied_date: '', quantity: '', unit: 'ml', cost: '', notes: '' })
  const { options: farmOptions } = useFarms()
  const { options: lotOptions } = useLots()

  const inputs = data?.data ?? []
  if (isLoading) return <div className="text-steel text-sm">Carregando...</div>

  const resetForm = () => {
    setF({ farm_id: '', lot_id: '', name: '', type: 'vaccine', applied_date: '', quantity: '', unit: 'ml', cost: '', notes: '' })
    setShow(false)
  }

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div>
          <h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Insumos</h2>
          <p className="text-steel text-sm mt-1">Vacinas, suplementos e medicamentos</p>
        </div>
        <button onClick={() => setShow(!show)} className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2.5 rounded-md inline-flex items-center gap-2 transition-colors">
          <Plus className="h-4 w-4" /> Novo insumo
        </button>
      </div>

      {show && (
        <form onSubmit={e => {
          e.preventDefault()
          const payload: any = { ...f }
          if (!payload.lot_id) delete payload.lot_id
          if (!payload.quantity) delete payload.quantity
          if (!payload.cost) delete payload.cost
          if (!payload.notes) delete payload.notes
          createInput.mutateAsync(payload).then(() => resetForm()).catch(() => {})
        }}
          className="bg-white border border-sand rounded-lg p-5 mb-6 grid grid-cols-2 md:grid-cols-4 gap-4 shadow-sm"
        >
          <Field label="Nome"><Input placeholder="ex: Vacina Aftosa" value={f.name} onChange={(e: any) => setF({...f, name: e.target.value})} required /></Field>
          <Field label="Tipo">
            <select value={f.type} onChange={(e: any) => setF({...f, type: e.target.value})}
              className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10">
              <option value="vaccine">Vacina</option><option value="supplement">Suplemento</option><option value="medicine">Medicamento</option><option value="other">Outro</option>
            </select>
          </Field>
          <FieldSelect label="Fazenda" options={farmOptions} value={f.farm_id} onChange={(e: any) => setF({...f, farm_id: e.target.value})} required />
          <FieldSelect label="Lote" options={lotOptions} value={f.lot_id} onChange={(e: any) => setF({...f, lot_id: e.target.value})} placeholder="Geral (sem lote)" />
          <Field label="Data"><Input type="date" value={f.applied_date} onChange={(e: any) => setF({...f, applied_date: e.target.value})} required /></Field>
          <div className="flex gap-2">
            <div className="flex-1"><Field label="Qtd."><Input type="number" step="0.01" placeholder="0" value={f.quantity} onChange={(e: any) => setF({...f, quantity: e.target.value})} /></Field></div>
            <div className="w-24"><Field label="Un.">
              <select value={f.unit} onChange={(e: any) => setF({...f, unit: e.target.value})}
                className="w-full border border-sand rounded-md px-2 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10">
                <option value="ml">ml</option><option value="g">g</option><option value="dose">dose</option><option value="kg">kg</option><option value="L">L</option>
              </select>
            </Field></div>
          </div>
          <Field label="Custo (R$)"><Input type="number" step="0.01" placeholder="0,00" value={f.cost} onChange={(e: any) => setF({...f, cost: e.target.value})} /></Field>
          <div className="col-span-2 md:col-span-4 flex gap-3">
            <button type="submit" disabled={createInput.isPending}
              className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md transition-colors disabled:opacity-50 disabled:cursor-not-allowed">
              {createInput.isPending ? 'Salvando...' : 'Criar insumo'}
            </button>
            <button type="button" onClick={resetForm} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md">Cancelar</button>
          </div>
        </form>
      )}

      <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
        <table className="w-full">
          <thead>
            <tr className="border-b border-sand bg-linen/50">
              {['Insumo','Tipo','Data','Qtd.','Custo','',''].map(h => (
                <th key={h} className={`text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-5 py-3 ${h === 'Insumo' ? 'text-left' : h === '' ? 'w-10' : 'text-right'}`}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {inputs.length === 0 && <tr><td colSpan={6} className="px-5 py-16 text-center text-steel text-sm">Nenhum insumo registrado</td></tr>}
            {inputs.map((inp: any) => {
              const Icon = typeIcons[inp.type] || Package
              return (
                <tr key={inp.id} className="border-b border-sand/50 hover:bg-cream transition-colors">
                  <td className="px-5 py-3.5">
                    <div className="flex items-center gap-2">
                      <Icon className="h-3.5 w-3.5 text-steel/40 shrink-0" />
                      <span className="font-medium text-sm text-ink">{inp.name}</span>
                    </div>
                  </td>
                  <td className="px-5 py-3.5 text-steel text-sm">{typeLabel[inp.type] || inp.type}</td>
                  <td className="px-5 py-3.5 text-right text-sm">{inp.applied_date}</td>
                  <td className="px-5 py-3.5 text-right text-sm">{inp.quantity ? `${Number(inp.quantity)} ${inp.unit || ''}` : '-'}</td>
                  <td className="px-5 py-3.5 text-right text-sm">{inp.cost ? `R$ ${Number(inp.cost).toFixed(2)}` : '-'}</td>
                  <td className="px-5 py-3.5">
                    <button onClick={() => { if (confirm('Excluir?')) deleteInput.mutate(inp.id) }} className="p-1.5 text-steel/40 hover:text-clay transition-colors rounded" title="Excluir"><Trash2 className="h-3.5 w-3.5" /></button>
                  </td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>
    </div>
  )
}
