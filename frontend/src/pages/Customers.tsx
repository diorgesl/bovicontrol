import { useState } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus } from 'lucide-react'

export default function Customers() {
  const { data, isLoading } = useFetch('/customers', { per_page: 50 })
  const createCustomer = useCreate('/customers')
  const [showForm, setShowForm] = useState(false)
  const [form, setForm] = useState({ name: '', document: '', email: '', phone: '', customer_type: 'slaughterhouse' })
  const customers = data?.data ?? []
  if (isLoading) return <div className="text-neutral-500">Carregando...</div>
  return (
    <div>
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-2xl font-bold">Clientes</h2>
        <button onClick={() => setShowForm(!showForm)} className="flex items-center gap-2 bg-neutral-900 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Novo</button>
      </div>
      {showForm && (
        <form onSubmit={e => { e.preventDefault(); createCustomer.mutate(form); setShowForm(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-2 gap-3">
          <input placeholder="Nome" value={form.name} onChange={e => setForm({...form, name: e.target.value})} className="border rounded-md px-3 py-2 text-sm col-span-2" required />
          <input placeholder="Documento" value={form.document} onChange={e => setForm({...form, document: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input placeholder="Telefone" value={form.phone} onChange={e => setForm({...form, phone: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input type="email" placeholder="E-mail" value={form.email} onChange={e => setForm({...form, email: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <select value={form.customer_type} onChange={e => setForm({...form, customer_type: e.target.value})} className="border rounded-md px-3 py-2 text-sm">
            <option value="slaughterhouse">Frigorífico</option><option value="broker">Intermediador</option><option value="other">Outro</option></select>
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-2">Cadastrar</button>
        </form>
      )}
      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-neutral-50 border-b"><tr><th className="text-left px-4 py-3">Nome</th><th className="text-left px-4 py-3">Documento</th><th className="text-left px-4 py-3">Telefone</th><th className="text-left px-4 py-3">Tipo</th></tr></thead>
          <tbody>{customers.map((c: any) => (
            <tr key={c.id} className="border-b"><td className="px-4 py-3 font-medium">{c.name}</td><td className="px-4 py-3 text-neutral-500">{c.document || '-'}</td><td className="px-4 py-3">{c.phone || '-'}</td><td className="px-4 py-3 text-neutral-500">{c.customer_type}</td></tr>
          ))}</tbody>
        </table>
      </div>
    </div>
  )
}
