import { useState, useEffect, useMemo, useRef } from 'react'
import { useFetch, useCreate } from '../hooks/useApi'
import { useLots, useFarms, useCustomers, useAnimals } from '../hooks/useSelects'
import FieldSelect from '../components/ui/FieldSelect'
import { Plus, Eye, Trash2, X } from 'lucide-react'

const Input = (p: any) => <input {...p} className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10" />

const Label = ({ children }: { children: React.ReactNode }) => (
  <label className="block text-[0.6875rem] font-semibold uppercase tracking-wider text-steel mb-1">{children}</label>
)

/** Parse a Brazilian-formatted currency string (e.g. "1.234,56") to a clean float string */
function unformatPrice(val: string): string {
  if (!val) return ''
  const num = parseFloat(val.replace(/\./g, '').replace(',', '.'))
  return isNaN(num) ? '' : String(num)
}

/** Format a raw numeric string to Brazilian currency display (e.g. "1234.56" → "1.234,56") */
function formatPrice(raw: string): string {
  const num = parseFloat(raw)
  if (isNaN(num)) return raw
  return num.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })
}

export default function Commercial() {
  const { data: salesData } = useFetch('/sales', { per_page: 50 })
  const createSale = useCreate('/sales')
  const { options: lots, lotById } = useLots()
  const { options: farms } = useFarms()
  const { options: customers } = useCustomers()
  const [show, setShow] = useState(false)
  const [sf, setSf] = useState({
    lot_id: '', customer_id: '', farm_id: '', sale_date: '',
    price_per_arroba: '', discounts: '', commissions: '', taxes: '',
    items: [] as { animal_id: string; weight_kg: string }[],
  })
  const { animals, isLoading: animalsLoading } = useAnimals(sf.lot_id)
  const sales = salesData?.data ?? []
  const prevLotId = useRef(sf.lot_id)

  // Auto-populate items + farm when lot changes and animals load
  useEffect(() => {
    if (!sf.lot_id) {
      setSf(prev => ({ ...prev, items: [], farm_id: '' }))
      prevLotId.current = ''
      return
    }

    if (animalsLoading || animals.length === 0) {
      prevLotId.current = sf.lot_id
      return
    }

    // Populate when lot changed or items are empty
    if (sf.lot_id !== prevLotId.current || sf.items.length === 0) {
      prevLotId.current = sf.lot_id
      const lot = lotById[sf.lot_id]
      if (!lot) return
      setSf(prev => ({
        ...prev,
        farm_id: lot.farm_id,
        items: animals.map((a: any) => ({
          animal_id: a.id,
          weight_kg: String(a.current_weight_kg || a.initial_weight_kg || ''),
        })),
      }))
    }
  }, [sf.lot_id, animalsLoading, animals.length])

  // Lot summary
  const summary = useMemo(() => {
    const lot = sf.lot_id ? lotById[sf.lot_id] : null
    if (!lot || sf.items.length === 0) return null

    // Lot duration: from start_date to sale_date (or today if no sale date)
    const endDate = sf.sale_date
      ? new Date(sf.sale_date + 'T00:00:00')
      : new Date()
    const startDate = lot.start_date ? new Date(lot.start_date + 'T00:00:00') : null
    const daysActive = startDate
      ? Math.floor((endDate.getTime() - startDate.getTime()) / (1000 * 60 * 60 * 24))
      : 0

    const totalKg = sf.items.reduce((s, i) => s + (Number(i.weight_kg) || 0), 0)
    const totalArroba = totalKg / 15
    const avgKg = totalKg / sf.items.length

    // Total weight gain (current - initial) across all animals
    const totalGainKg = sf.items.reduce((s, i) => {
      const animal = animals.find((a: any) => a.id === i.animal_id)
      const initial = animal ? Number(animal.initial_weight_kg) : 0
      const current = Number(i.weight_kg) || 0
      return s + (current - initial)
    }, 0)

    // Gross revenue = total @ × price/@
    const price = parseFloat(sf.price_per_arroba.replace(/\./g, '').replace(',', '.')) || 0
    const grossRevenue = totalArroba * price
    const discounts = Number(sf.discounts) || 0
    const commissions = Number(sf.commissions) || 0
    const taxes = Number(sf.taxes) || 0
    const netRevenue = grossRevenue - discounts - commissions - taxes
    const avgProfit = netRevenue / sf.items.length

    return { daysActive, totalKg, totalArroba, avgKg, totalGainKg, netRevenue, count: sf.items.length, avgProfit }
  }, [sf.lot_id, sf.items, lotById, sf.sale_date, sf.price_per_arroba, sf.discounts, sf.commissions, sf.taxes, animals])

  const resetForm = () => setSf({
    lot_id: '', customer_id: '', farm_id: '', sale_date: '',
    price_per_arroba: '', discounts: '', commissions: '', taxes: '',
    items: [],
  })

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div>
          <h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Comercial</h2>
          <p className="text-steel text-sm mt-1">Vendas e histórico</p>
        </div>
        <button
          onClick={() => setShow(!show)}
          className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md inline-flex items-center gap-2 transition-colors"
        >
          <Plus className="h-4 w-4" /> Nova venda
        </button>
      </div>

      {show && (
        <form
          onSubmit={e => {
            e.preventDefault()
            const payload = {
              ...sf,
              price_per_arroba: unformatPrice(sf.price_per_arroba),
            }
            createSale.mutateAsync(payload).then(() => {
              setShow(false)
              resetForm()
            }).catch(() => {})
          }}
          className="bg-white border border-sand rounded-lg p-5 mb-6 shadow-sm space-y-4"
        >
          {/* Row 1: Lot, Customer, Farm, Date */}
          <div className="grid grid-cols-4 gap-3">
            <FieldSelect
              label="Lote"
              options={lots}
              value={sf.lot_id}
              onChange={(e: any) => setSf({ ...sf, lot_id: e.target.value })}
              required
            />
            <FieldSelect
              label="Cliente"
              options={customers}
              value={sf.customer_id}
              onChange={(e: any) => setSf({ ...sf, customer_id: e.target.value })}
              required
            />
            <FieldSelect
              label="Fazenda"
              options={farms}
              value={sf.farm_id}
              disabled
              placeholder={sf.lot_id ? 'Automática (lote)' : 'Selecione o lote primeiro'}
            />
            <div>
              <Label>Data da venda</Label>
              <Input
                type="date"
                value={sf.sale_date}
                onChange={(e: any) => setSf({ ...sf, sale_date: e.target.value })}
                required
              />
            </div>
          </div>

          {/* Row 2: Price/@ (currency), Discounts, Commissions, Taxes */}
          <div className="grid grid-cols-4 gap-3">
            <div>
              <Label>Preço por @</Label>
              <div className="relative">
                <span className="absolute left-3 top-1/2 -translate-y-1/2 text-sm text-steel font-medium select-none">R$</span>
                <input
                  type="text"
                  inputMode="decimal"
                  placeholder="0,00"
                  value={sf.price_per_arroba}
                  onChange={(e: any) => {
                    let raw = e.target.value.replace(/[^\d.,]/g, '')
                    // prevent multiple comma/dot separators
                    const parts = raw.split(/[.,]/)
                    if (parts.length > 2) raw = parts[0] + ',' + parts.slice(1).join('')
                    setSf({ ...sf, price_per_arroba: raw })
                  }}
                  onBlur={() => {
                    if (sf.price_per_arroba) {
                      setSf({ ...sf, price_per_arroba: formatPrice(unformatPrice(sf.price_per_arroba)) })
                    }
                  }}
                  onFocus={(e: any) => {
                    const num = parseFloat(e.target.value.replace(/\./g, '').replace(',', '.'))
                    if (!isNaN(num)) {
                      setSf({ ...sf, price_per_arroba: num.toString().replace('.', ',') })
                    }
                  }}
                  required
                  className="w-full border border-sand rounded-md pl-10 pr-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10"
                />
              </div>
            </div>
            <div>
              <Label>Descontos</Label>
              <Input
                type="number"
                step="0.01"
                placeholder="0,00"
                value={sf.discounts}
                onChange={(e: any) => setSf({ ...sf, discounts: e.target.value })}
              />
            </div>
            <div>
              <Label>Comissões</Label>
              <Input
                type="number"
                step="0.01"
                placeholder="0,00"
                value={sf.commissions}
                onChange={(e: any) => setSf({ ...sf, commissions: e.target.value })}
              />
            </div>
            <div>
              <Label>Impostos</Label>
              <Input
                type="number"
                step="0.01"
                placeholder="0,00"
                value={sf.taxes}
                onChange={(e: any) => setSf({ ...sf, taxes: e.target.value })}
              />
            </div>
          </div>

          {/* Animals table */}
          {sf.lot_id && (
            <div>
              <div className="flex items-center justify-between mb-2">
                <label className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel">
                  Animais do lote
                  {animalsLoading && (
                    <span className="font-normal normal-case text-steel/60 ml-1">(carregando...)</span>
                  )}
                </label>
                <span className="text-xs text-steel">{sf.items.length} animais</span>
              </div>
              <div className="border border-sand rounded-md overflow-hidden">
                <table className="w-full">
                  <thead>
                    <tr className="border-b border-sand bg-linen/50">
                      <th className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-3 py-2 text-left">Animal</th>
                      <th className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-3 py-2 text-right w-28">Peso Inicial</th>
                      <th className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-3 py-2 text-right w-28">Peso Atual</th>
                      <th className="text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-3 py-2 text-right w-24">Ganho</th>
                      <th className="w-10" />
                    </tr>
                  </thead>
                  <tbody>
                    {sf.items.length === 0 && !animalsLoading && (
                      <tr>
                        <td colSpan={5} className="px-3 py-6 text-center text-steel text-sm">
                          Nenhum animal ativo no lote
                        </td>
                      </tr>
                    )}
                    {sf.items.map((item, i) => {
                      const animal = animals.find((a: any) => a.id === item.animal_id)
                      const initial = animal ? Number(animal.initial_weight_kg) : 0
                      const current = Number(item.weight_kg) || 0
                      const gain = current - initial
                      return (
                        <tr
                          key={item.animal_id || i}
                          className="border-b border-sand/30 hover:bg-cream transition-colors"
                        >
                          <td className="px-3 py-2 text-sm font-medium text-ink">
                            {animal?.tag || '—'}
                          </td>
                          <td className="px-3 py-2 text-sm text-right text-steel">
                            {animal ? `${initial.toFixed(1)} kg` : '—'}
                          </td>
                          <td className="px-3 py-2">
                            <input
                              type="number"
                              step="0.1"
                              min="1"
                              value={item.weight_kg}
                              onChange={(e: any) => {
                                const items = [...sf.items]
                                items[i] = { ...items[i]!, weight_kg: e.target.value }
                                setSf({ ...sf, items })
                              }}
                              required
                              className="w-full border border-sand rounded-md px-2 py-1.5 text-sm text-right bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10"
                            />
                          </td>
                          <td className="px-3 py-2 text-right">
                            {animal ? (
                              <span className={`text-sm font-medium ${gain >= 0 ? 'text-moss' : 'text-clay'}`}>
                                {gain >= 0 ? '+' : ''}{gain.toFixed(1)} kg
                              </span>
                            ) : (
                              <span className="text-sm text-steel">—</span>
                            )}
                          </td>
                          <td className="px-1 py-2">
                            <button
                              type="button"
                              onClick={() =>
                                setSf({ ...sf, items: sf.items.filter((_, j) => j !== i) })
                              }
                              className="text-steel/40 hover:text-clay transition-colors p-1"
                              title="Remover animal da venda"
                            >
                              <X className="h-3.5 w-3.5" />
                            </button>
                          </td>
                        </tr>
                      )
                    })}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* Lot summary */}
          {summary && (
            <div className="bg-linen/50 border border-sand rounded-md p-3 grid grid-cols-2 md:grid-cols-4 gap-3">
              <div>
                <span className="text-[0.625rem] font-semibold uppercase tracking-wider text-steel block">
                  Tempo do lote
                </span>
                <span className="text-sm font-medium text-ink">{summary.daysActive} dias</span>
              </div>
              <div>
                <span className="text-[0.625rem] font-semibold uppercase tracking-wider text-steel block">
                  Animais
                </span>
                <span className="text-sm font-medium text-ink">{summary.count}</span>
              </div>
              <div>
                <span className="text-[0.625rem] font-semibold uppercase tracking-wider text-steel block">
                  Peso total (kg)
                </span>
                <span className="text-sm font-medium text-ink">
                  {summary.totalKg.toFixed(1)} kg
                </span>
              </div>
              <div>
                <span className="text-[0.625rem] font-semibold uppercase tracking-wider text-steel block">
                  Peso total (@)
                </span>
                <span className="text-sm font-medium text-ink">
                  {summary.totalArroba.toFixed(2)} @
                </span>
              </div>
              <div>
                <span className="text-[0.625rem] font-semibold uppercase tracking-wider text-steel block">
                  Média do lote
                </span>
                <span className="text-sm font-medium text-ink">
                  {summary.avgKg.toFixed(1)} kg
                </span>
              </div>
              <div>
                <span className="text-[0.625rem] font-semibold uppercase tracking-wider text-steel block">
                  Ganho total de peso
                </span>
                <span className={`text-sm font-medium ${summary.totalGainKg >= 0 ? 'text-moss' : 'text-clay'}`}>
                  {summary.totalGainKg >= 0 ? '+' : ''}{summary.totalGainKg.toFixed(1)} kg
                </span>
              </div>
              <div>
                <span className="text-[0.625rem] font-semibold uppercase tracking-wider text-steel block">
                  Lucro total do lote
                </span>
                <span className={`text-sm font-medium ${summary.netRevenue > 0 ? 'text-moss' : 'text-clay'}`}>
                  R$ {summary.netRevenue.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                </span>
              </div>
              <div>
                <span className="text-[0.625rem] font-semibold uppercase tracking-wider text-steel block">
                  Lucro médio/animal
                </span>
                <span className={`text-sm font-medium ${summary.avgProfit > 0 ? 'text-moss' : 'text-clay'}`}>
                  R$ {summary.avgProfit.toLocaleString('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                </span>
              </div>
            </div>
          )}

          <div className="flex gap-3 pt-2">
            <button
              type="submit"
              className="bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm px-4 py-2 rounded-md transition-colors"
            >
              Registrar venda
            </button>
            <button
              type="button"
              onClick={() => setShow(false)}
              className="bg-white border border-sand text-ink font-medium text-sm px-4 py-2 rounded-md"
            >
              Cancelar
            </button>
          </div>
        </form>
      )}

      {/* Sales history table */}
      <div className="bg-white border border-sand rounded-lg overflow-hidden shadow-sm">
        <table className="w-full">
          <thead>
            <tr className="border-b border-sand bg-linen/50">
              {['Data', 'Qtd', 'Peso total', 'Preço/@', 'Bruto', 'Líquido', ''].map(h => (
                <th
                  key={h}
                  className={`text-[0.6875rem] font-semibold uppercase tracking-wider text-steel px-4 py-3 ${h === 'Data' ? 'text-left' : 'text-right'}`}
                >
                  {h}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {sales.length === 0 && (
              <tr>
                <td colSpan={7} className="px-4 py-12 text-center text-steel text-sm">
                  Nenhuma venda registrada
                </td>
              </tr>
            )}
            {sales.map((s: any) => (
              <tr
                key={s.id}
                className="border-b border-sand/50 hover:bg-cream transition-colors"
              >
                <td className="px-4 py-3 text-sm">{s.sale_date}</td>
                <td className="px-4 py-3 text-right text-sm">{s.quantity}</td>
                <td className="px-4 py-3 text-right text-sm">
                  {Number(s.total_weight_kg).toFixed(1)} kg
                </td>
                <td className="px-4 py-3 text-right text-sm">
                  R$ {Number(s.price_per_arroba).toFixed(2)}
                </td>
                <td className="px-4 py-3 text-right text-sm">
                  R$ {Number(s.gross_amount).toLocaleString()}
                </td>
                <td className="px-4 py-3 text-right text-sm font-semibold text-moss">
                  R$ {Number(s.net_amount).toLocaleString()}
                </td>
                <td className="px-4 py-3 flex gap-1">
                  <button className="text-steel/40 hover:text-ink transition-colors">
                    <Eye className="h-3.5 w-3.5" />
                  </button>
                  <button className="text-steel/40 hover:text-clay transition-colors">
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
