import { useState } from 'react'
import { useFetch, useCreate, useUpdate, useDelete } from '../hooks/useApi'
import { Plus, Pencil, Trash2, MapPin, ExternalLink } from 'lucide-react'
import MapPicker from '../components/ui/MapPicker'

function unformatMoney(v: string): string {
  if (!v) return ''
  const n = parseFloat(v.replace(/\./g, '').replace(',', '.'))
  return isNaN(n) ? '' : String(n)
}
function formatMoney(raw: string): string {
  const n = parseFloat(raw)
  if (isNaN(n)) return raw
  return n.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })
}

const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />
const Field = ({ label, children }: { label: string; children: React.ReactNode }) => (
  <div><label className="block text-[0.6875rem] font-semibold uppercase tracking-wider text-steel mb-1">{label}</label>{children}</div>
)
const BtnGroup = ({ options, value, onChange }: { options: { value: string; label: string }[]; value: string; onChange: (v: string) => void }) => (
  <div className="flex rounded-md overflow-hidden border border-sand">
    {options.map((o, i) => (
      <button key={o.value} type="button" onClick={() => onChange(o.value)}
        className={`flex-1 text-sm py-2 px-3 transition-colors ${value === o.value ? 'bg-leather text-paper font-medium' : 'bg-white text-ink hover:bg-linen'} ${i > 0 ? 'border-l border-sand' : ''}`}>
        {o.label}
      </button>
    ))}
  </div>
)

const statusLabel: Record<string, string> = { active: 'Ativa', inactive: 'Inativa', leased: 'Arrendada' }
const areaTypeLabel: Record<string, string> = { owned: 'Própria', leased: 'Arrendada' }
/** Format raw phone digits to (00) 0 0000-0000 */
function formatPhone(v: string): string {
  const d = v.replace(/\D/g, '').slice(0, 11)
  if (d.length <= 2) return d
  if (d.length <= 6) return `(${d.slice(0, 2)}) ${d.slice(2)}`
  if (d.length <= 10) return `(${d.slice(0, 2)}) ${d.slice(2, 6)}-${d.slice(6)}`
  return `(${d.slice(0, 2)}) ${d.slice(2, 7)}-${d.slice(7)}`
}

export default function Areas() {
  const { data, isLoading } = useFetch('/farms', { per_page: 50 })
  const createFarm = useCreate('/farms')
  const updateFarm = useUpdate('/farms')
  const deleteFarm = useDelete('/farms')
  const [show, setShow] = useState(false)
  const [editId, setEditId] = useState<string | null>(null)
  const [f, setF] = useState({
    name: '', code: '', total_area_ha: '', usable_area_ha: '', capacity: '',
    area_type: 'owned', lessor_name: '', lessor_phone: '', payment_type: 'monthly', payment_value: '',
    lat: '', lng: '', status: 'active',
  })

  const farms = data?.data ?? []
  if (isLoading) return <div className="text-steel text-sm">Carregando...</div>

  const hasCoords = f.lat && f.lng

  const resetForm = () => {
    setF({ name: '', code: '', total_area_ha: '', usable_area_ha: '', capacity: '', area_type: 'owned', lessor_name: '', lessor_phone: '', payment_type: 'monthly', payment_value: '', lat: '', lng: '', status: 'active' })
    setEditId(null); setShow(false)
  }

  const buildPayload = () => {
    const payload: any = { ...f }
    // Clean empties
    ;['code', 'total_area_ha', 'usable_area_ha', 'capacity'].forEach(k => { if (!payload[k]) delete payload[k] })
    if (f.area_type === 'owned') {
      delete payload.lessor_name; delete payload.lessor_phone; delete payload.payment_type; delete payload.payment_value
    } else {
      if (!payload.lessor_name) delete payload.lessor_name
      payload.payment_value = unformatMoney(payload.payment_value)
      if (!payload.payment_value) delete payload.payment_value
    }
    // Build coordinates json
    if (f.lat && f.lng) {
      payload.coordinates = { lat: Number(f.lat), lng: Number(f.lng) }
    } else {
      delete payload.coordinates
    }
    delete payload.lat; delete payload.lng
    delete payload.area_type_raw // just in case
    payload.company_id = localStorage.getItem('tenant_id') || 'd1e5f6a7-b8c9-4d2e-8f3a-1b2c3d4e5f6a'
    return payload
  }

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div>
          <h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Áreas</h2>
          <p className="text-steel text-sm mt-1">Fazendas e áreas de arrendamento</p>
        </div>
        <button onClick={() => setShow(!show)} className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2.5 rounded-md inline-flex items-center gap-2 transition-colors">
          <Plus className="h-4 w-4" /> Nova área
        </button>
      </div>

      {show && (
        <form onSubmit={e => {
          e.preventDefault()
          const payload = buildPayload()
          const action = editId ? updateFarm.mutateAsync({ id: editId, ...payload }) : createFarm.mutateAsync(payload)
          action.then(() => resetForm()).catch(() => {})
        }}
          className="bg-white border border-sand rounded-lg p-5 mb-6 shadow-sm space-y-4"
        >
          {/* Basic info */}
          <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
            <div className="col-span-2 md:col-span-1"><Field label="Nome"><Input placeholder="ex: Fazenda Boa Safra" value={f.name} onChange={(e: any) => setF({...f, name: e.target.value})} required /></Field></div>
            <Field label="Código"><Input placeholder="ex: FBS" value={f.code} onChange={(e: any) => setF({...f, code: e.target.value})} /></Field>
            <Field label="Área total (ha)"><Input type="number" step="0.01" placeholder="0,00" value={f.total_area_ha} onChange={(e: any) => setF({...f, total_area_ha: e.target.value})} /></Field>
            <Field label="Área útil (ha)"><Input type="number" step="0.01" placeholder="0,00" value={f.usable_area_ha} onChange={(e: any) => setF({...f, usable_area_ha: e.target.value})} /></Field>
          </div>

          {/* Area type toggle */}
          <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
            <div>
              <Field label="Tipo de área">
                <BtnGroup
                  options={[{ value: 'owned', label: 'Própria' }, { value: 'leased', label: 'Arrendada' }]}
                  value={f.area_type}
                  onChange={(v) => setF({...f, area_type: v})}
                />
              </Field>
            </div>
            <Field label="Capacidade (animais)"><Input type="number" step="1" placeholder="0" value={f.capacity} onChange={(e: any) => setF({...f, capacity: e.target.value})} /></Field>
            {editId && (
              <Field label="Status">
                <select value={f.status} onChange={(e: any) => setF({...f, status: e.target.value})}
                  className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10">
                  <option value="active">Ativa</option><option value="inactive">Inativa</option><option value="leased">Arrendada</option>
                </select>
              </Field>
            )}
          </div>

          {/* Lease fields — only when arrendada */}
          {f.area_type === 'leased' && (
            <div className="grid grid-cols-2 md:grid-cols-4 gap-3 bg-linen/30 border border-sand/50 rounded-md p-3">
              <div className="md:col-span-1"><Field label="Arrendatário"><Input placeholder="Nome do arrendatário" value={f.lessor_name} onChange={(e: any) => setF({...f, lessor_name: e.target.value})} required={f.area_type === 'leased'} /></Field></div>
              <div className="md:col-span-1">
                <Field label="Contato">
                  <Input
                    placeholder="(00) 0 0000-0000"
                    value={f.lessor_phone}
                    onChange={(e: any) => setF({...f, lessor_phone: formatPhone(e.target.value)})}
                    inputMode="tel"
                  />
                </Field>
              </div>
              <div>
                <Field label="Pagamento">
                  <BtnGroup
                    options={[{ value: 'monthly', label: 'Mensal' }, { value: 'per_animal', label: 'Por animal' }]}
                    value={f.payment_type}
                    onChange={(v) => setF({...f, payment_type: v})}
                  />
                </Field>
              </div>
              <div>
                <Field label={`Valor (${f.payment_type === 'monthly' ? 'R$/mês' : 'R$/animal'})`}>
                  <div className="relative">
                    <span className="absolute left-3 top-1/2 -translate-y-1/2 text-sm text-steel font-medium select-none">R$</span>
                    <input
                      type="text"
                      inputMode="decimal"
                      placeholder="0,00"
                      value={f.payment_value}
                      onChange={(e: any) => {
                        let raw = e.target.value.replace(/[^\d.,]/g, '')
                        const parts = raw.split(/[.,]/)
                        if (parts.length > 2) raw = parts[0] + ',' + parts.slice(1).join('')
                        setF({...f, payment_value: raw})
                      }}
                      onBlur={() => {
                        if (f.payment_value) setF({...f, payment_value: formatMoney(unformatMoney(f.payment_value))})
                      }}
                      onFocus={(e: any) => {
                        const n = parseFloat(e.target.value.replace(/\./g, '').replace(',', '.'))
                        if (!isNaN(n)) setF({...f, payment_value: n.toString().replace('.', ',')})
                      }}
                      required={f.area_type === 'leased'}
                      className="w-full border border-sand rounded-md pl-10 pr-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10"
                    />
                  </div>
                </Field>
              </div>
            </div>
          )}

          {/* Geolocation */}
          <div>
            <label className="block text-[0.6875rem] font-semibold uppercase tracking-wider text-steel mb-2">Geolocalização</label>
            <MapPicker
              lat={f.lat ? Number(f.lat) : undefined}
              lng={f.lng ? Number(f.lng) : undefined}
              onChange={(coords) => setF({ ...f, lat: String(coords.lat), lng: String(coords.lng) })}
            />
            <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mt-3">
              <Field label="Latitude">
                <Input placeholder="Clique no mapa" value={f.lat} onChange={(e: any) => setF({...f, lat: e.target.value})} />
              </Field>
              <Field label="Longitude">
                <Input placeholder="Clique no mapa" value={f.lng} onChange={(e: any) => setF({...f, lng: e.target.value})} />
              </Field>
              {hasCoords && (
                <div className="flex items-end gap-2 pb-0.5">
                  <a href={`https://www.google.com/maps?q=${f.lat},${f.lng}`} target="_blank" rel="noopener noreferrer"
                    className="inline-flex items-center gap-1.5 text-sm font-medium text-brass hover:text-leather transition-colors">
                    <ExternalLink className="h-3.5 w-3.5" /> Ver no Google Maps
                  </a>
                </div>
              )}
            </div>
          </div>

          <div className="flex gap-3 pt-1">
            <button type="submit" disabled={createFarm.isPending || updateFarm.isPending}
              className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md transition-colors disabled:opacity-50 disabled:cursor-not-allowed">
              {createFarm.isPending || updateFarm.isPending ? 'Salvando...' : editId ? 'Salvar' : 'Criar área'}
            </button>
            <button type="button" onClick={resetForm} className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md">Cancelar</button>
          </div>
        </form>
      )}

      {/* Table */}
      <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
        <table className="w-full">
          <thead>
            <tr className="border-b border-sand bg-linen/50">
              {['Nome','Código','Tipo','Área total','Área útil','Capacidade','Status',''].map(h => (
                <th key={h} className={`text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-5 py-3 ${h === 'Nome' ? 'text-left' : h === '' ? 'w-10' : 'text-right'}`}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {farms.length === 0 && <tr><td colSpan={8} className="px-5 py-16 text-center text-steel text-sm">Nenhuma área cadastrada</td></tr>}
            {farms.map((farm: any) => {
              const coords = typeof farm.coordinates === 'string' ? JSON.parse(farm.coordinates || '{}') : (farm.coordinates || {})
              return (
                <tr key={farm.id} className="border-b border-sand/50 hover:bg-cream transition-colors">
                  <td className="px-5 py-3.5">
                    <div className="flex items-center gap-2">
                      <MapPin className="h-3.5 w-3.5 text-steel/40 shrink-0" />
                      <div>
                        <span className="font-medium text-sm text-ink">{farm.name}</span>
                        {farm.area_type === 'leased' && farm.lessor_name && (
                          <span className="text-[0.625rem] text-steel ml-1.5">— {farm.lessor_name}</span>
                        )}
                      </div>
                    </div>
                  </td>
                  <td className="px-5 py-3.5 text-steel text-sm">{farm.code || '-'}</td>
                  <td className="px-5 py-3.5 text-sm">{areaTypeLabel[farm.area_type] || 'Própria'}</td>
                  <td className="px-5 py-3.5 text-right text-sm">{farm.total_area_ha ? `${Number(farm.total_area_ha).toLocaleString('pt-BR')} ha` : '-'}</td>
                  <td className="px-5 py-3.5 text-right text-sm">{farm.usable_area_ha ? `${Number(farm.usable_area_ha).toLocaleString('pt-BR')} ha` : '-'}</td>
                  <td className="px-5 py-3.5 text-right text-sm">{farm.capacity ?? '-'}</td>
                  <td className="px-5 py-3.5 text-center">
                    <span className={`inline-flex text-[0.625rem] font-bold uppercase tracking-wider px-2 py-0.5 rounded-full ${farm.status === 'active' ? 'bg-moss/10 text-moss' : farm.status === 'leased' ? 'bg-brass/10 text-brass' : 'bg-steel/10 text-steel'}`}>
                      {statusLabel[farm.status] || farm.status}
                    </span>
                  </td>
                  <td className="px-5 py-3.5">
                    <div className="flex items-center gap-1 justify-end">
                      {coords.lat && (
                        <a href={`https://www.google.com/maps?q=${coords.lat},${coords.lng}`} target="_blank" rel="noopener noreferrer"
                          className="p-1.5 text-steel/40 hover:text-brass transition-colors rounded" title="Abrir no mapa">
                          <ExternalLink className="h-3.5 w-3.5" />
                        </a>
                      )}
                      <button onClick={() => {
                        const c = typeof farm.coordinates === 'string' ? JSON.parse(farm.coordinates || '{}') : (farm.coordinates || {})
                        setF({
                          name: farm.name, code: farm.code || '',
                          total_area_ha: farm.total_area_ha ? String(Number(farm.total_area_ha)) : '',
                          usable_area_ha: farm.usable_area_ha ? String(Number(farm.usable_area_ha)) : '',
                          capacity: farm.capacity ? String(farm.capacity) : '',
                          area_type: farm.area_type || 'owned',
                          lessor_name: farm.lessor_name || '', lessor_phone: farm.lessor_phone || '',
                          payment_type: farm.payment_type || 'monthly',
                          payment_value: farm.payment_value ? formatMoney(String(Number(farm.payment_value))) : '',
                          lat: c.lat ? String(c.lat) : '', lng: c.lng ? String(c.lng) : '',
                          status: farm.status,
                        })
                        setEditId(farm.id); setShow(true)
                      }} className="p-1.5 text-steel/40 hover:text-brass transition-colors rounded" title="Editar"><Pencil className="h-3.5 w-3.5" /></button>
                      <button onClick={() => { if (confirm('Excluir esta área?')) deleteFarm.mutate(farm.id) }} className="p-1.5 text-steel/40 hover:text-clay transition-colors rounded" title="Excluir"><Trash2 className="h-3.5 w-3.5" /></button>
                    </div>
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
