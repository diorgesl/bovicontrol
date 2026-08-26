import { useState } from 'react'
import { useFetch, useCreate, useUpdate, useDelete } from '../hooks/useApi'
import { Plus, Pencil, Trash2 } from 'lucide-react'
import { label, customerType } from '../lib/labels'

const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />

export default function Customers() {
  const { data, isLoading } = useFetch('/customers', { per_page: 50 })
  const createCustomer = useCreate('/customers')
  const updateCustomer = useUpdate('/customers')
  const deleteCustomer = useDelete('/customers')
  const [show, setShow] = useState(false)
  const [editId, setEditId] = useState<string | null>(null)
  const [f, setF] = useState({ name: '', document: '', email: '', phone: '', customer_type: 'slaughterhouse' })
  const customers = data?.data ?? []

  if (isLoading) return <div className="text-steel text-sm">Carregando...</div>

  const resetForm = () => { setF({ name: '', document: '', email: '', phone: '', customer_type: 'slaughterhouse' }); setEditId(null); setShow(false) }

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div><h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Clientes</h2><p className="text-steel text-sm mt-1">{customers.length} clientes</p></div>
        <button onClick={() => { resetForm(); setShow(true) }} className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md inline-flex items-center gap-2 transition-colors"><Plus className="h-4 w-4" /> Novo</button>
      </div>

      {show && (
        <form onSubmit={e => { e.preventDefault(); const a = editId ? updateCustomer.mutateAsync({ id: editId, ...f }) : createCustomer.mutateAsync(f); a.then(() => resetForm()).catch(() => {}) }}
          className="bg-white border border-sand rounded-lg p-5 mb-6 grid grid-cols-2 gap-3 shadow-sm">
          <div className="col-span-2"><Input placeholder="Nome" value={f.name} onChange={(e: any) => setF({...f, name: e.target.value})} required /></div>
          <Input placeholder="CPF/CNPJ" value={f.document} onChange={(e: any) => setF({...f, document: e.target.value})} />
          <Input placeholder="Telefone" value={f.phone} onChange={(e: any) => setF({...f, phone: e.target.value})} />
          <Input type="email" placeholder="E-mail" value={f.email} onChange={(e: any) => setF({...f, email: e.target.value})} />
          <select value={f.customer_type} onChange={(e: any) => setF({...f, customer_type: e.target.value})} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10">
            {Object.entries(customerType).map(([v, l]) => <option key={v} value={v}>{l}</option>)}
          </select>
          <div className="col-span-2 flex gap-3">
            <button type="submit" className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md transition-colors">{editId ? 'Salvar' : 'Cadastrar'}</button>
            <button type="button" onClick={resetForm} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md">Cancelar</button>
          </div>
        </form>
      )}

      <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
        <table className="w-full">
          <thead><tr className="border-b border-sand bg-linen/50">{['Nome','CPF/CNPJ','Telefone','Tipo',''].map(h => <th key={h} className={`text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-4 py-3 ${h === 'Nome' ? 'text-left' : h === '' ? 'w-24 text-right' : 'text-left'}`}>{h}</th>)}</tr></thead>
          <tbody>
            {customers.length === 0 && <tr><td colSpan={5} className="px-4 py-12 text-center text-steel text-sm">Nenhum cliente</td></tr>}
            {customers.map((c: any) => (
              <tr key={c.id} className="border-b border-sand/50 hover:bg-cream transition-colors">
                <td className="px-4 py-3 text-sm font-semibold text-ink">{c.name}</td>
                <td className="px-4 py-3 text-steel text-sm">{c.document || '-'}</td>
                <td className="px-4 py-3 text-sm">{c.phone || '-'}</td>
                <td className="px-4 py-3 text-steel text-sm">{label(customerType, c.customer_type)}</td>
                <td className="px-4 py-3">
                  <div className="flex items-center gap-1 justify-end">
                    <button onClick={() => { setF({ name: c.name, document: c.document || '', email: c.email || '', phone: c.phone || '', customer_type: c.customer_type }); setEditId(c.id); setShow(true) }} className="p-1.5 text-steel/40 hover:text-brass transition-colors rounded" title="Editar"><Pencil className="h-3.5 w-3.5" /></button>
                    <button onClick={() => { if (confirm(`Excluir ${c.name}?`)) deleteCustomer.mutate(c.id) }} className="p-1.5 text-steel/40 hover:text-clay transition-colors rounded" title="Excluir"><Trash2 className="h-3.5 w-3.5" /></button>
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
