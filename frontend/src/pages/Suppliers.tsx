import { useState } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus } from 'lucide-react'

export default function Suppliers() {
  const { data, isLoading } = useFetch('/suppliers', { per_page: 50 })
  const createSupplier = useCreate('/suppliers')
  const [showForm, setShowForm] = useState(false)
  const [form, setForm] = useState({ name: '', document: '', email: '', phone: '', category: 'animal_supplier' })
  const suppliers = data?.data ?? []
  if (isLoading) return <div className="text-neutral-500">Carregando...</div>
  return (
    <div>
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-2xl font-bold">Fornecedores</h2>
        <button onClick={() => setShowForm(!showForm)} className="flex items-center gap-2 bg-neutral-900 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Novo</button>
      </div>
      {showForm && (
        <form onSubmit={e => { e.preventDefault(); createSupplier.mutate(form); setShowForm(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-2 gap-3">
          <input placeholder="Nome" value={form.name} onChange={e => setForm({...form, name: e.target.value})} className="border rounded-md px-3 py-2 text-sm col-span-2" required />
          <input placeholder="Documento" value={form.document} onChange={e => setForm({...form, document: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Telefone" value={form.phone} onChange={e => setForm({...form, phone: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input type="email" placeholder="E-mail" value={form.email} onChange={e => setForm({...form, email: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <select value={form.category} onChange={e => setForm({...form, category: e.target.value})} className="border rounded-md px-3 py-2 text-sm">
            <option value="animal_supplier">Fornecedor de Animais</option><option value="feed_supplier">Insumos</option><option value="vet">Veterinário</option><option value="other">Outro</option></select>
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-2">Cadastrar</button>
        </form>
      )}
      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-neutral-50 border-b"><tr><th className="text-left px-4 py-3">Nome</th><th className="text-left px-4 py-3">Documento</th><th className="text-left px-4 py-3">Telefone</th><th className="text-left px-4 py-3">Categoria</th></tr></thead>
          <tbody>{suppliers.map((s: any) => (
            <tr key={s.id} className="border-b"><td className="px-4 py-3 font-medium">{s.name}</td><td className="px-4 py-3 text-neutral-500">{s.document || '-'}</td><td className="px-4 py-3">{s.phone || '-'}</td><td className="px-4 py-3 text-neutral-500">{s.category}</td></tr>
          ))}</tbody>
        </table>
      </div>
    </div>
  )
}
