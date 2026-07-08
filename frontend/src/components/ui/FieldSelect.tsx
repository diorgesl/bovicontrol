import { Loader2 } from 'lucide-react'

interface Option { value: string; label: string }

interface FieldSelectProps extends React.SelectHTMLAttributes<HTMLSelectElement> {
  label: string
  options: Option[]
  isLoading?: boolean
  placeholder?: string
}

export default function FieldSelect({ label, options, isLoading, placeholder = 'Selecione...', ...props }: FieldSelectProps) {
  return (
    <div>
      <label className="block text-[0.6875rem] font-semibold uppercase tracking-wider text-steel mb-1">
        {label}
        {isLoading && <Loader2 className="inline-block h-3 w-3 ml-1 animate-spin text-steel/40" />}
      </label>
      <select
        {...props}
        disabled={isLoading || props.disabled}
        className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10 disabled:opacity-50 disabled:cursor-not-allowed"
      >
        <option value="">{isLoading ? 'Carregando...' : placeholder}</option>
        {options.map(o => <option key={o.value} value={o.value}>{o.label}</option>)}
      </select>
    </div>
  )
}
