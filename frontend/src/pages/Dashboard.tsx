import { useFetch } from '../hooks/useApi'

export default function Dashboard() {
  const { data, isLoading } = useFetch('/dashboard/widgets/kpi-summary')
  const d = data?.data?.indicators

  if (isLoading) return <div className="text-neutral-500">Carregando...</div>

  const cards = [
    { label: 'Lotes Ativos', value: d?.active_lots ?? '-', color: 'border-blue-500' },
    { label: 'Total Animais', value: d?.total_animals ?? '-', color: 'border-green-500' },
    { label: 'Capital Investido', value: d?.capital_invested ? `R$ ${Number(d.capital_invested).toLocaleString()}` : '-', color: 'border-purple-500' },
    { label: 'ROI Médio', value: d?.avg_roi_percent != null ? `${d.avg_roi_percent}%` : '-', color: 'border-orange-500' },
    { label: 'GMD Médio', value: d?.avg_gmd_kg ? `${d.avg_gmd_kg} kg/dia` : '-', color: 'border-teal-500' },
    { label: 'Peso Médio', value: d?.avg_weight_kg ? `${d.avg_weight_kg} kg` : '-', color: 'border-pink-500' },
    { label: 'Receitas', value: d?.total_revenues ? `R$ ${Number(d.total_revenues).toLocaleString()}` : '-', color: 'border-emerald-500' },
    { label: 'Custos', value: d?.total_costs ? `R$ ${Number(d.total_costs).toLocaleString()}` : '-', color: 'border-red-500' },
  ]

  return (
    <div>
      <h2 className="text-2xl font-bold mb-6">Dashboard</h2>
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        {cards.map(({ label, value, color }) => (
          <div key={label} className={`bg-white rounded-xl border-l-4 ${color} p-4 shadow-sm`}>
            <div className="text-sm text-neutral-500">{label}</div>
            <div className="text-xl font-bold mt-1">{value}</div>
          </div>
        ))}
      </div>
    </div>
  )
}
