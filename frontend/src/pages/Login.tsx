import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { z } from 'zod'
import { useAuth } from '../hooks/useAuth'
import { Loader2 } from 'lucide-react'

const loginSchema = z.object({
  email: z.string().email('E-mail inválido'),
  password: z.string().min(8, 'Mínimo de 8 caracteres'),
  tenant_slug: z.string().min(1, 'Informe o domínio da empresa'),
})
type LoginForm = z.infer<typeof loginSchema>

export default function Login() {
  const { login, error } = useAuth()
  const { register, handleSubmit, formState: { errors, isSubmitting } } = useForm<LoginForm>({ resolver: zodResolver(loginSchema) })

  return (
    <div className="min-h-screen flex bg-[#FBF7F0]">
      {/* Left panel — brand */}
      <div className="hidden lg:flex w-1/2 sidebar-bg flex-col justify-between p-12 relative overflow-hidden">
        <div>
          <h1 className="font-display text-3xl font-semibold text-[#FBF7F0] tracking-tight">BoviControl</h1>
          <p className="text-[#A8998C] text-sm mt-2 font-medium tracking-wide">Plataforma de inteligência financeira para pecuária de corte</p>
        </div>
        <div className="space-y-4">
          <p className="font-display text-2xl text-[#FBF7F0]/80 leading-relaxed max-w-md">
            &ldquo;Seu lote perdeu R$ 12.430 de margem nos últimos 14 dias. Vender em até 5 dias.&rdquo;
          </p>
          <p className="text-[#A8998C] text-sm">
            Dados zootécnicos transformados em decisão financeira.
          </p>
        </div>
        <div className="absolute -bottom-20 -right-20 w-80 h-80 rounded-full bg-[#B8860B]/10 blur-3xl" />
      </div>

      {/* Right panel — login form */}
      <div className="flex-1 flex items-center justify-center px-6">
        <div className="w-full max-w-sm">
          <div className="lg:hidden mb-10 text-center">
            <h1 className="font-display text-2xl font-semibold text-[#1B2838]">BoviControl</h1>
          </div>

          <h2 className="font-display text-2xl font-semibold text-[#1B2838] mb-1">Entrar</h2>
          <p className="text-[#6B7B8D] text-sm mb-8">Acesse sua conta para continuar</p>

          <form onSubmit={handleSubmit(login)} className="space-y-4">
            <div>
              <label htmlFor="tenant_slug" className="block text-xs font-semibold uppercase tracking-wider text-[#6B7B8D] mb-1.5">Domínio</label>
              <input id="tenant_slug" placeholder="sua-fazenda" {...register('tenant_slug')}
                className="input-field w-full" />
              {errors.tenant_slug && <p className="text-xs text-[#C4553A] mt-1">{errors.tenant_slug.message}</p>}
            </div>
            <div>
              <label htmlFor="email" className="block text-xs font-semibold uppercase tracking-wider text-[#6B7B8D] mb-1.5">E-mail</label>
              <input id="email" type="email" placeholder="joao@fazenda.com.br" {...register('email')}
                className="input-field w-full" />
              {errors.email && <p className="text-xs text-[#C4553A] mt-1">{errors.email.message}</p>}
            </div>
            <div>
              <label htmlFor="password" className="block text-xs font-semibold uppercase tracking-wider text-[#6B7B8D] mb-1.5">Senha</label>
              <input id="password" type="password" placeholder="••••••••" {...register('password')}
                className="input-field w-full" />
              {errors.password && <p className="text-xs text-[#C4553A] mt-1">{errors.password.message}</p>}
            </div>
            {error && (
              <div className="bg-[#FDF0EC] border border-[#F0C4B8] text-[#C4553A] text-sm px-4 py-3 rounded-md">{error}</div>
            )}
            <button type="submit" disabled={isSubmitting}
              className="btn-primary w-full justify-center py-2.5 text-sm">
              {isSubmitting && <Loader2 className="animate-spin h-4 w-4" />}
              Entrar
            </button>
          </form>

          <p className="text-center text-xs text-[#6B7B8D] mt-8">
            Esqueceu a senha? Entre em contato com o administrador da sua fazenda.
          </p>
        </div>
      </div>
    </div>
  )
}
