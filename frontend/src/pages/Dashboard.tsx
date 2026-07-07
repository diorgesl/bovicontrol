import { useFetch } from '../hooks/useApi'
import { TrendingUp, TrendingDown, DollarSign, Scale, Beef, Target } from 'lucide-react'

const kpiConfig = [
  { key: 'active_lots', label: 'Lotes ativos', icon: Beef, color: '#2C1810', format: (v: any) => v ?? '-' },
  { key: 'total_animals', label: 'Animais', icon: Target, color: '#4A6741', format: (v: any) => v ?? '-' },
  { key: 'capital_invested', label: 'Capital investido', icon: DollarSign, color: '#1B2838', prefix: 'R$ ', format: (v: any) => v ? `${Number(v).toLocaleString()}` : '-' },
  { key: 'net_position', label: 'Resultado líquido', icon: TrendingUp, color: '#B8860B', prefix: 'R$ ', format: (v: any) => {
    if (!v) return '-'
    const n = Number(v)
    return `${n >= 0 ? '+' : ''}${n.toLocaleString()}`
  }},
  { key: 'avg_roi_percent', label: 'ROI médio', icon: TrendingUp, color: '#4A6741', format: (v: any) => v != null ? `${Number(v).toFixed(1)}%` : '-' },
  { key: 'avg_weight_kg', label: 'Peso médio', icon: Scale, color: '#6B7B8D', format: (v: any) => v ? `${Number(v).toFixed(0)} kg` : '-' },
  { key: 'avg_gmd_kg', label: 'GMD médio', icon: TrendingUp, color: '#B8860B', format: (v: any) => v ? `${Number(v).toFixed(3)} kg/dia` : '-' },
  { key: 'total_costs', label: 'Custos totais', icon: TrendingDown, color: '#C4553A', prefix: 'R$ ', format: (v: any) => v ? `${Number(v).toLocaleString()}` : '-' },
]

export default function Dashboard() {
  const { data, isLoading } = useFetch('/dashboard/widgets/kpi-summary')
  const d = data?.data?.indicators

  if (isLoading) return <div className="text-[#6B7B8D] text-sm">Carregando...</div>

  return (
    <div>
      <h2 className="font-display text-[1.75rem] font-semibold text-[#1B2838] tracking-tight mb-1">Painel</h2>
      <p className="text-[#6B7B8D] text-sm mb-8">Visão geral da operação</p>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        {kpiConfig.map(({ key, label, icon: Icon, color, format }) => (
          <div key={key} className="card kpi-card p-5" style={{ borderLeftColor: color }}>
            <div className="flex items-start justify-between mb-3">
              <span className="kpi-label">{label}</span>
              <Icon className="h-4 w-4 shrink-0" style={{ color }} />
            </div>
            <div className="kpi-number">{format(d?.[key])}</div>
          </div>
        ))}
      </div>

      <div className="mt-10 card p-8 text-center">
        <p className="font-display text-xl text-[#1B2838] mb-2">Bem-vindo ao BoviControl</p>
        <p className="text-[#6B7B8D] text-sm max-w-md mx-auto">
          Navegue pelos lotes para ver o desempenho de cada unidade de negócio.
          Registre pesagens, custos e vendas para manter os indicadores atualizados.
        </p>
      </div>
    </div>
  )
}
