import { useParams, Link } from 'react-router-dom'
import { useFetch, useCreate } from '../hooks/useApi'
import { Plus, ArrowLeft } from 'lucide-react'
import { useState } from 'react'

export default function LotDetail() {
  const { id } = useParams()
  const { data, isLoading } = useFetch(`/lots/${id}`)
  const { data: animalsData } = useFetch('/animals', { 'filter[lot_id]': id, per_page: 100 })
  const createAnimal = useCreate('/animals')
  const createWeight = useCreate(`/animals/__ID__/weights`)
  const closeLot = useCreate(`/lots/${id}/close`)
  const [showAnimal, setShowAnimal] = useState(false)
  const [showWeight, setShowWeight] = useState(false)
  const [animalForm, setAnimalForm] = useState({ lot_id: id || '', farm_id: '', tag: '', sex: 'male', breed: '', category: 'yearling', initial_weight_kg: '', entry_date: '', purchase_cost: '' })
  const [weightAnimal, setWeightAnimal] = useState('')
  const [weightKg, setWeightKg] = useState('')
  const lot = data?.data

  if (isLoading) return <div className="text-neutral-500">Carregando...</div>
  if (!lot) return <div className="text-red-500">Lote não encontrado</div>

  const animals = animalsData?.data ?? []

  return (
    <div>
      <Link to="/lots" className="flex items-center gap-2 text-sm text-neutral-500 hover:text-neutral-900 mb-4"><ArrowLeft className="h-4 w-4" /> Voltar</Link>

      <div className="flex justify-between items-start mb-6">
        <div>
          <h2 className="text-2xl font-bold">Lote {lot.code}</h2>
          <p className="text-neutral-500">{lot.description || lot.category}</p>
        </div>
        <div className="flex gap-2">
          {lot.status === 'active' && (
            <button onClick={() => closeLot.mutate({ end_date: new Date().toISOString().slice(0, 10) })}
              className="bg-orange-500 text-white px-4 py-2 rounded-md text-sm">Encerrar Lote</button>
          )}
          <button onClick={() => setShowAnimal(!showAnimal)}
            className="flex items-center gap-2 bg-neutral-900 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Animal</button>
          <button onClick={() => setShowWeight(!showWeight)}
            className="flex items-center gap-2 bg-neutral-700 text-white px-4 py-2 rounded-md text-sm"><Plus className="h-4 w-4" /> Pesagem</button>
        </div>
      </div>

      <div className="grid grid-cols-4 gap-4 mb-6">
        {[{l:'Quantidade',v:lot.quantity},{l:'Peso Médio',v:lot.avg_weight_kg?`${Number(lot.avg_weight_kg).toFixed(1)} kg`:'-'},{l:'GMD',v:lot.gmd_kg?`${Number(lot.gmd_kg).toFixed(3)} kg/dia`:'-'},{l:'ROI',v:lot.roi_percent?`${Number(lot.roi_percent).toFixed(1)}%`:'-'},{l:'Capital',v:`R$ ${Number(lot.capital_invested || 0).toLocaleString()}`},{l:'Custos',v:`R$ ${Number(lot.total_costs || 0).toLocaleString()}`},{l:'Receitas',v:`R$ ${Number(lot.total_revenues || 0).toLocaleString()}`},{l:'Status',v:lot.status}].map(({l,v})=>(
          <div key={l} className="bg-white rounded-xl border p-3"><div className="text-xs text-neutral-500">{l}</div><div className="font-semibold">{v}</div></div>
        ))}
      </div>

      {showAnimal && (
        <form onSubmit={e => { e.preventDefault(); createAnimal.mutate(animalForm); setShowAnimal(false) }}
          className="bg-white rounded-xl border p-4 mb-4 grid grid-cols-3 gap-3">
          <input placeholder="Brinco" value={animalForm.tag} onChange={e => setAnimalForm({...animalForm, tag: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <select value={animalForm.sex} onChange={e => setAnimalForm({...animalForm, sex: e.target.value})} className="border rounded-md px-3 py-2 text-sm">
            <option value="male">Macho</option><option value="female">Fêmea</option></select>
          <input placeholder="Raça" value={animalForm.breed} onChange={e => setAnimalForm({...animalForm, breed: e.target.value})} className="border rounded-md px-3 py-2 text-sm" />
          <input type="number" step="0.1" placeholder="Peso inicial (kg)" value={animalForm.initial_weight_kg} onChange={e => setAnimalForm({...animalForm, initial_weight_kg: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input type="date" value={animalForm.entry_date} onChange={e => setAnimalForm({...animalForm, entry_date: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <input placeholder="Fazenda ID" value={animalForm.farm_id} onChange={e => setAnimalForm({...animalForm, farm_id: e.target.value})} className="border rounded-md px-3 py-2 text-sm" required />
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm col-span-3">Adicionar Animal</button>
        </form>
      )}

      {showWeight && (
        <form onSubmit={e => { e.preventDefault(); createWeight.mutate({ animal_id: weightAnimal, weight_kg: Number(weightKg), weighed_at: new Date().toISOString().slice(0,10) }); setShowWeight(false) }}
          className="bg-white rounded-xl border p-4 mb-4 flex gap-3">
          <input placeholder="Animal ID" value={weightAnimal} onChange={e => setWeightAnimal(e.target.value)} className="border rounded-md px-3 py-2 text-sm flex-1" required />
          <input type="number" step="0.1" placeholder="Peso (kg)" value={weightKg} onChange={e => setWeightKg(e.target.value)} className="border rounded-md px-3 py-2 text-sm w-40" required />
          <button type="submit" className="bg-neutral-900 text-white px-4 py-2 rounded-md text-sm">Registrar Pesagem</button>
        </form>
      )}

      <h3 className="font-semibold mb-3">Animais ({animals.length})</h3>
      <div className="bg-white rounded-xl border overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-neutral-50 border-b">
            <tr>
              <th className="text-left px-4 py-3">Brinco</th><th className="text-left px-4 py-3">Sexo</th><th className="text-left px-4 py-3">Raça</th>
              <th className="text-right px-4 py-3">Peso Inicial</th><th className="text-right px-4 py-3">Peso Atual</th><th className="text-center px-4 py-3">Status</th>
            </tr>
          </thead>
          <tbody>
            {animals.map((a: any) => (
              <tr key={a.id} className="border-b hover:bg-neutral-50">
                <td className="px-4 py-3 font-medium">{a.tag}</td><td className="px-4 py-3 text-neutral-500">{a.sex}</td>
                <td className="px-4 py-3 text-neutral-500">{a.breed || '-'}</td>
                <td className="px-4 py-3 text-right">{Number(a.initial_weight_kg).toFixed(1)} kg</td>
                <td className="px-4 py-3 text-right">{a.current_weight_kg ? `${Number(a.current_weight_kg).toFixed(1)} kg` : '-'}</td>
                <td className="px-4 py-3 text-center"><span className={`text-xs px-2 py-1 rounded-full ${a.status === 'active' ? 'bg-green-100 text-green-700' : 'bg-neutral-100 text-neutral-500'}`}>{a.status}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
