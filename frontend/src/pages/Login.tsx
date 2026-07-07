import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { z } from 'zod'
import { useAuth } from '../hooks/useAuth'
import { Loader2 } from 'lucide-react'

const loginSchema = z.object({
  email: z.string().email('E-mail inválido'),
  password: z.string().min(8, 'Mínimo de 8 caracteres'),
  tenant_slug: z.string().min(1, 'Informe o domínio'),
})
type LoginForm = z.infer<typeof loginSchema>

export default function Login() {
  const { login, error } = useAuth()
  const { register, handleSubmit, formState: { errors, isSubmitting } } = useForm<LoginForm>({ resolver: zodResolver(loginSchema) })

  return (
    <div className="min-h-screen flex bg-paper">
      {/* Brand panel */}
      <div className="hidden lg:flex w-1/2 flex-col justify-between p-12 relative overflow-hidden" style={{ background: 'linear-gradient(160deg, #2C1810 0%, #3D2218 40%, #1A0E08 100%)' }}>
        <div>
          <h1 className="font-display text-3xl font-semibold text-paper tracking-tight">BoviControl</h1>
          <p className="text-steel/50 text-sm mt-2 font-medium tracking-wide">Plataforma de inteligência financeira para pecuária de corte</p>
        </div>
        <div className="space-y-4">
          <p className="font-display text-2xl text-paper/80 leading-relaxed max-w-md">&ldquo;Seu lote perdeu R$ 12.430 de margem nos últimos 14 dias. Vender em até 5 dias.&rdquo;</p>
          <p className="text-steel/50 text-sm">Dados zootécnicos transformados em decisão financeira.</p>
        </div>
        <div className="absolute -bottom-20 -right-20 w-80 h-80 rounded-full bg-brass/10 blur-3xl" />
      </div>

      {/* Login form */}
      <div className="flex-1 flex items-center justify-center px-6">
        <div className="w-full max-w-sm">
          <div className="lg:hidden mb-10 text-center">
            <h1 className="font-display text-2xl font-semibold text-ink">BoviControl</h1>
          </div>
          <h2 className="font-display text-2xl font-semibold text-ink mb-1">Entrar</h2>
          <p className="text-steel text-sm mb-8">Acesse sua conta</p>
          <form onSubmit={handleSubmit(login)} className="space-y-4">
            <div>
              <label className="block text-xs font-semibold uppercase tracking-wider text-steel mb-1.5">Domínio</label>
              <input placeholder="sua-fazenda" {...register('tenant_slug')}
                className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10 transition-colors" />
              {errors.tenant_slug && <p className="text-xs text-clay mt-1">{errors.tenant_slug.message}</p>}
            </div>
            <div>
              <label className="block text-xs font-semibold uppercase tracking-wider text-steel mb-1.5">E-mail</label>
              <input type="email" placeholder="joao@fazenda.com.br" {...register('email')}
                className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10 transition-colors" />
              {errors.email && <p className="text-xs text-clay mt-1">{errors.email.message}</p>}
            </div>
            <div>
              <label className="block text-xs font-semibold uppercase tracking-wider text-steel mb-1.5">Senha</label>
              <input type="password" placeholder="••••••••" {...register('password')}
                className="w-full border border-sand rounded-md px-3 py-2 text-sm bg-white text-ink placeholder:text-steel/40 focus:outline-none focus:border-brass focus:ring-2 focus:ring-brass/10 transition-colors" />
              {errors.password && <p className="text-xs text-clay mt-1">{errors.password.message}</p>}
            </div>
            {error && <div className="bg-clay/10 border border-clay/20 text-clay text-sm px-4 py-3 rounded-md">{error}</div>}
            <button type="submit" disabled={isSubmitting}
              className="w-full bg-leather hover:bg-[#3D2218] text-paper font-medium text-sm py-2.5 rounded-md flex items-center justify-center gap-2 transition-colors disabled:opacity-60">
              {isSubmitting && <Loader2 className="animate-spin h-4 w-4" />}
              Entrar
            </button>
          </form>
          <p className="text-center text-xs text-steel mt-8">Esqueceu a senha? Contate o administrador.</p>
        </div>
      </div>
    </div>
  )
}
