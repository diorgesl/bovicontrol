import { useState } from 'react'
import { useFetch, useCreate, useUpdate, useDelete } from '../hooks/useApi'
import { Plus, Pencil, Trash2 } from 'lucide-react'

const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />
const Select = (p: any) => <select {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />

export default function Suppliers() {
  const { data, isLoading } = useFetch('/suppliers', { per_page: 50 })
  const createSupplier = useCreate('/suppliers')
  const updateSupplier = useUpdate('/suppliers')
  const deleteSupplier = useDelete('/suppliers')
  const [show, setShow] = useState(false)
  const [editId, setEditId] = useState<string | null>(null)
  const [f, setF] = useState({ name: '', document: '', email: '', phone: '', category: 'animal_supplier' })
  const suppliers = data?.data ?? []

  if (isLoading) return <div className="text-steel text-sm">Carregando...</div>

  const resetForm = () => { setF({ name: '', document: '', email: '', phone: '', category: 'animal_supplier' }); setEditId(null); setShow(false) }

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div><h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Fornecedores</h2><p className="text-steel text-sm mt-1">{suppliers.length} fornecedores</p></div>
        <button onClick={() => { resetForm(); setShow(true) }} className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md inline-flex items-center gap-2 transition-colors"><Plus className="h-4 w-4" /> Novo</button>
      </div>

      {show && (
        <form onSubmit={e => { e.preventDefault(); editId ? updateSupplier.mutate({ id: editId, ...f }) : createSupplier.mutate(f); resetForm() }}
          className="bg-white border border-sand rounded-lg p-5 mb-6 grid grid-cols-2 gap-3 shadow-sm">
          <div className="col-span-2"><Input placeholder="Nome" value={f.name} onChange={(e: any) => setF({...f, name: e.target.value})} required /></div>
          <Input placeholder="CPF/CNPJ" value={f.document} onChange={(e: any) => setF({...f, document: e.target.value})} />
          <Input placeholder="Telefone" value={f.phone} onChange={(e: any) => setF({...f, phone: e.target.value})} />
          <Input type="email" placeholder="E-mail" value={f.email} onChange={(e: any) => setF({...f, email: e.target.value})} />
          <Select value={f.category} onChange={(e: any) => setF({...f, category: e.target.value})}>
            <option value="animal_supplier">Fornecedor de Animais</option><option value="feed_supplier">Insumos</option><option value="vet">Veterinário</option><option value="other">Outro</option>
          </Select>
          <div className="col-span-2 flex gap-3">
            <button type="submit" className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md transition-colors">{editId ? 'Salvar' : 'Cadastrar'}</button>
            <button type="button" onClick={resetForm} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md">Cancelar</button>
          </div>
        </form>
      )}

      <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
        <table className="w-full">
          <thead><tr className="border-b border-sand bg-linen/50">{['Nome','CPF/CNPJ','Telefone','Categoria',''].map(h => <th key={h} className={`text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-4 py-3 ${h === 'Nome' ? 'text-left' : h === '' ? 'w-24 text-right' : 'text-left'}`}>{h}</th>)}</tr></thead>
          <tbody>
            {suppliers.length === 0 && <tr><td colSpan={5} className="px-4 py-12 text-center text-steel text-sm">Nenhum fornecedor</td></tr>}
            {suppliers.map((s: any) => (
              <tr key={s.id} className="border-b border-sand/50 hover:bg-cream transition-colors">
                <td className="px-4 py-3 text-sm font-semibold text-ink">{s.name}</td>
                <td className="px-4 py-3 text-steel text-sm">{s.document || '-'}</td>
                <td className="px-4 py-3 text-sm">{s.phone || '-'}</td>
                <td className="px-4 py-3 text-steel text-sm">{s.category}</td>
                <td className="px-4 py-3">
                  <div className="flex items-center gap-1 justify-end">
                    <button onClick={() => { setF({ name: s.name, document: s.document || '', email: s.email || '', phone: s.phone || '', category: s.category }); setEditId(s.id); setShow(true) }} className="p-1.5 text-steel/40 hover:text-brass transition-colors rounded" title="Editar"><Pencil className="h-3.5 w-3.5" /></button>
                    <button onClick={() => { if (confirm(`Excluir ${s.name}?`)) deleteSupplier.mutate(s.id) }} className="p-1.5 text-steel/40 hover:text-clay transition-colors rounded" title="Excluir"><Trash2 className="h-3.5 w-3.5" /></button>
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
