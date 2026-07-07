import { useFetch } from '../hooks/useApi'
import { TrendingUp, TrendingDown, DollarSign, Scale, Beef, Target } from 'lucide-react'

const kpis = [
  { key: 'active_lots', label: 'Lotes ativos', icon: Beef, color: 'border-leather', textColor: 'text-leather', format: (v: any) => v ?? '-' },
  { key: 'total_animals', label: 'Animais', icon: Target, color: 'border-moss', textColor: 'text-moss', format: (v: any) => v ?? '-' },
  { key: 'capital_invested', label: 'Capital investido', icon: DollarSign, color: 'border-ink', textColor: 'text-ink', format: (v: any) => v ? `R$ ${Number(v).toLocaleString()}` : '-' },
  { key: 'net_position', label: 'Resultado líquido', icon: TrendingUp, color: 'border-brass', textColor: 'text-brass', format: (v: any) => {
    if (!v) return '-'; const n = Number(v); return `${n >= 0 ? '+' : ''}R$ ${n.toLocaleString()}`
  }},
  { key: 'avg_roi_percent', label: 'ROI médio', icon: TrendingUp, color: 'border-moss', textColor: 'text-moss', format: (v: any) => v != null ? `${Number(v).toFixed(1)}%` : '-' },
  { key: 'avg_weight_kg', label: 'Peso médio', icon: Scale, color: 'border-steel', textColor: 'text-steel', format: (v: any) => v ? `${Number(v).toFixed(0)} kg` : '-' },
  { key: 'avg_gmd_kg', label: 'GMD médio', icon: TrendingUp, color: 'border-brass', textColor: 'text-brass', format: (v: any) => v ? `${Number(v).toFixed(3)} kg/dia` : '-' },
  { key: 'total_costs', label: 'Custos totais', icon: TrendingDown, color: 'border-clay', textColor: 'text-clay', format: (v: any) => v ? `R$ ${Number(v).toLocaleString()}` : '-' },
]

export default function Dashboard() {
  const { data, isLoading } = useFetch('/dashboard/widgets/kpi-summary')
  const d = data?.data?.indicators

  if (isLoading) return <div className="text-steel text-sm animate-pulse">Carregando...</div>

  return (
    <div>
      <h2 className="font-display text-[1.75rem] font-semibold text-ink tracking-tight">Painel</h2>
      <p className="text-steel text-sm mt-1 mb-8">Visão geral da sua operação</p>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        {kpis.map(({ key, label, icon: Icon, color, format }) => (
          <div key={key} className={`bg-white border-l-4 ${color} rounded-lg border border-sand border-l-4 shadow-sm p-5`}>
            <div className="flex items-start justify-between mb-3">
              <span className="text-[0.6875rem] font-semibold uppercase tracking-widest text-steel">{label}</span>
              <Icon className="h-4 w-4 text-steel/50" />
            </div>
            <div className="font-display text-[2rem] font-semibold text-ink tracking-tight leading-tight">{format(d?.[key])}</div>
          </div>
        ))}
      </div>

      <div className="mt-10 bg-white rounded-lg border border-sand p-10 text-center shadow-sm">
        <p className="font-display text-xl text-ink mb-2">Bem-vindo ao BoviControl</p>
        <p className="text-steel text-sm max-w-md mx-auto">
          Navegue pelos lotes para acompanhar o desempenho de cada unidade de negócio.
          Registre pesagens, custos e vendas para manter os indicadores sempre atualizados.
        </p>
      </div>
    </div>
  )
}
