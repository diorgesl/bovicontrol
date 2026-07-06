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
    <div className="min-h-screen flex items-center justify-center bg-neutral-50 p-4">
      <div className="w-full max-w-md bg-white rounded-xl shadow-sm border p-8">
        <div className="text-center mb-8">
          <h1 className="text-2xl font-bold">🐂 BoviControl</h1>
          <p className="text-neutral-500 text-sm mt-1">Plataforma de inteligência financeira para pecuária de corte</p>
        </div>
        <form onSubmit={handleSubmit(login)} className="space-y-4">
          <div>
            <label htmlFor="tenant_slug" className="block text-sm font-medium mb-1">Domínio da Empresa</label>
            <input id="tenant_slug" placeholder="sua-fazenda" {...register('tenant_slug')}
              className="w-full rounded-md border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-neutral-900" />
            {errors.tenant_slug && <p className="text-sm text-red-500 mt-1">{errors.tenant_slug.message}</p>}
          </div>
          <div>
            <label htmlFor="email" className="block text-sm font-medium mb-1">E-mail</label>
            <input id="email" type="email" placeholder="joao@fazenda.com.br" {...register('email')}
              className="w-full rounded-md border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-neutral-900" />
            {errors.email && <p className="text-sm text-red-500 mt-1">{errors.email.message}</p>}
          </div>
          <div>
            <label htmlFor="password" className="block text-sm font-medium mb-1">Senha</label>
            <input id="password" type="password" placeholder="••••••••" {...register('password')}
              className="w-full rounded-md border px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-neutral-900" />
            {errors.password && <p className="text-sm text-red-500 mt-1">{errors.password.message}</p>}
          </div>
          {error && <p className="text-sm text-red-500 text-center">{error}</p>}
          <button type="submit" disabled={isSubmitting}
            className="w-full bg-neutral-900 text-white rounded-md py-2 text-sm font-medium hover:bg-neutral-800 disabled:opacity-50 flex items-center justify-center gap-2">
            {isSubmitting && <Loader2 className="animate-spin h-4 w-4" />}
            Entrar
          </button>
        </form>
      </div>
    </div>
  )
}
