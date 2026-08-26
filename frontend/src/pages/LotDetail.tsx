import { useParams, Link } from 'react-router-dom'
import { useFetch, useCreate } from '../hooks/useApi'
import { useFarms, useAnimals, useBreeds } from '../hooks/useSelects'
import FieldSelect from '../components/ui/FieldSelect'
import { label, lotCategory, animalStatus } from '../lib/labels'
import { Plus, ArrowLeft } from 'lucide-react'
import { useState } from 'react'

const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />
const Select = (p: any) => <select {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />

export default function LotDetail() {
  const { id } = useParams()
  const { data, isLoading } = useFetch(`/lots/${id}`)
  const { data: animalsData } = useFetch('/animals', { 'filter[lot_id]': id, per_page: 100 })
  const createAnimal = useCreate('/animals')
  const closeLot = useCreate(`/lots/${id}/close`)
  const [showAnimal, setShowAnimal] = useState(false)
  const [showWeight, setShowWeight] = useState(false)
  const [af, setAf] = useState({ lot_id: id || '', farm_id: '', tag: '', sex: 'male', breed: '', category: 'yearling', initial_weight_kg: '', entry_date: '', purchase_cost: '' })
  const [wa, setWa] = useState('')
  const [wk, setWk] = useState('')
  const lot = data?.data
  const { options: farmOptions } = useFarms()
  const { options: animalOptions } = useAnimals(id || '')
  const { options: breedOptions } = useBreeds()

  if (isLoading) return <div className="text-steel text-sm">Carregando...</div>
  if (!lot) return <div className="text-clay">Lote não encontrado</div>

  const animals = animalsData?.data ?? []
  const metrics = [
    { l: 'Quantidade', v: lot.quantity },
    { l: 'Peso médio', v: lot.avg_weight_kg ? `${Number(lot.avg_weight_kg).toFixed(1)} kg` : '-' },
    { l: 'GMD', v: lot.gmd_kg ? `${Number(lot.gmd_kg).toFixed(3)} kg/dia` : '-' },
    { l: 'ROI', v: lot.roi_percent ? `${Number(lot.roi_percent).toFixed(1)}%` : '-' },
    { l: 'Capital investido', v: `R$ ${Number(lot.capital_invested || 0).toLocaleString()}` },
    { l: 'Custos totais', v: `R$ ${Number(lot.total_costs || 0).toLocaleString()}` },
    { l: 'Receitas', v: `R$ ${Number(lot.total_revenues || 0).toLocaleString()}` },
    { l: 'Status', v: lot.status },
  ]

  return (
    <div>
      <Link to="/lots" className="inline-flex items-center gap-2 text-sm text-steel hover:text-ink transition-colors mb-4"><ArrowLeft className="h-4 w-4" /> Voltar para lotes</Link>

      <div className="flex items-start justify-between mb-6">
        <div>
          <h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Lote {lot.code}</h2>
          <p className="text-steel text-sm mt-1">{lot.description || label(lotCategory, lot.category)} · {lot.purpose}</p>
        </div>
        <div className="flex gap-2">
          {lot.status === 'active' && (
            <button onClick={() => { if (confirm('Encerrar este lote?')) closeLot.mutate({ end_date: new Date().toISOString().slice(0, 10) }) }}
              className="bg-white border border-clay/30 text-clay font-medium text-sm px-4 py-2 rounded-md hover:bg-clay/5 transition-colors">Encerrar lote</button>
          )}
          {lot.status === 'active' && (
            <>
              <button onClick={() => setShowAnimal(!showAnimal)} className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md inline-flex items-center gap-2 transition-colors"><Plus className="h-4 w-4" /> Animal</button>
              <button onClick={() => setShowWeight(!showWeight)} className="bg-brass hover:bg-[#A0700A] text-white font-medium text-sm px-4 py-2 rounded-md inline-flex items-center gap-2 transition-colors"><Plus className="h-4 w-4" /> Pesagem</button>
            </>
          )}
        </div>
      </div>

      <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-6">
        {metrics.map(({ l, v }) => (
          <div key={l} className="bg-white border border-sand rounded-lg p-4 shadow-sm">
            <div className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel">{l}</div>
            <div className="font-semibold text-ink mt-1">{v}</div>
          </div>
        ))}
      </div>

      {showAnimal && (
        <form onSubmit={e => { e.preventDefault(); createAnimal.mutateAsync(af).then(() => setShowAnimal(false)).catch(() => {}) }}
          className="bg-white border border-sand rounded-lg p-5 mb-4 grid grid-cols-3 gap-3 shadow-sm">
          <Input placeholder="Brinco" value={af.tag} onChange={(e: any) => setAf({...af, tag: e.target.value})} required />
          <Select value={af.sex} onChange={(e: any) => setAf({...af, sex: e.target.value})}><option value="male">Macho</option><option value="female">Fêmea</option></Select>
          <FieldSelect label="Raça" options={breedOptions} value={af.breed} onChange={(e: any) => setAf({...af, breed: e.target.value})} placeholder="Selecione..." />
          <Input type="number" step="0.1" placeholder="Peso inicial (kg)" value={af.initial_weight_kg} onChange={(e: any) => setAf({...af, initial_weight_kg: e.target.value})} required />
          <Input type="date" value={af.entry_date} onChange={(e: any) => setAf({...af, entry_date: e.target.value})} required />
          <FieldSelect label="Fazenda" options={farmOptions} value={af.farm_id} onChange={(e: any) => setAf({...af, farm_id: e.target.value})} required />
          <div className="col-span-3 flex gap-3">
            <button type="submit" className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md transition-colors">Adicionar animal</button>
            <button type="button" onClick={() => setShowAnimal(false)} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md hover:border-leather transition-colors">Cancelar</button>
          </div>
        </form>
      )}

      {showWeight && (
        <form onSubmit={e => { e.preventDefault(); createAnimal.mutateAsync({ animal_id: wa, weight_kg: Number(wk), weighed_at: new Date().toISOString().slice(0,10) }).then(() => setShowWeight(false)).catch(() => {}) }}
          className="bg-white border border-sand rounded-lg p-5 mb-4 flex gap-3 items-end shadow-sm">
          <div className="flex-1"><FieldSelect label="Animal" options={animalOptions} value={wa} onChange={(e: any) => setWa(e.target.value)} required /></div>
          <div className="w-40"><Input type="number" step="0.1" placeholder="Peso (kg)" value={wk} onChange={(e: any) => setWk(e.target.value)} required /></div>
          <button type="submit" className="bg-brass hover:bg-[#A0700A] text-white font-medium text-sm px-4 py-2 rounded-md transition-colors shrink-0">Registrar</button>
        </form>
      )}

      <h3 className="font-display text-lg font-semibold text-ink mb-3">Animais ({animals.length})</h3>
      <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
        <table className="w-full">
          <thead>
            <tr className="border-b border-sand bg-linen/50">
              {['Brinco','Sexo','Raça','Peso inicial','Peso atual','Status'].map(h => <th key={h} className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-5 py-3 text-left">{h}</th>)}
            </tr>
          </thead>
          <tbody>
            {animals.length === 0 && <tr><td colSpan={6} className="px-5 py-12 text-center text-steel text-sm">Nenhum animal neste lote</td></tr>}
            {animals.map((a: any) => (
              <tr key={a.id} className="border-b border-sand/50 hover:bg-cream transition-colors">
                <td className="px-5 py-3 font-semibold text-ink text-sm">{a.tag}</td>
                <td className="px-5 py-3 text-steel text-sm">{a.sex}</td>
                <td className="px-5 py-3 text-steel text-sm">{a.breed || '-'}</td>
                <td className="px-5 py-3 text-sm">{Number(a.initial_weight_kg).toFixed(1)} kg</td>
                <td className="px-5 py-3 text-sm font-medium">{a.current_weight_kg ? `${Number(a.current_weight_kg).toFixed(1)} kg` : '-'}</td>
                <td className="px-5 py-3"><span className={`inline-flex text-[0.625rem] font-bold uppercase tracking-wider px-2 py-0.5 rounded-full ${a.status === 'active' ? 'bg-moss/10 text-moss' : 'bg-steel/10 text-steel'}`}>{label(animalStatus, a.status)}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
