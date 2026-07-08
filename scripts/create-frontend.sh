#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/frontend/src"

mkdir -p "$BASE/lib" "$BASE/components/ui" "$BASE/api" "$BASE/hooks" "$BASE/pages"

# Path aliases in tsconfig and vite
cat > "$BASE/../tsconfig.json" << 'EOF'
{
  "compilerOptions": {
    "target": "ES2020", "useDefineForClassFields": true, "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "module": "ESNext", "skipLibCheck": true, "moduleResolution": "bundler",
    "allowImportingTsExtensions": true, "isolatedModules": true, "moduleDetection": "force",
    "noEmit": true, "jsx": "react-jsx", "strict": true, "noUnusedLocals": true,
    "noUnusedParameters": true, "noFallthroughCasesInSwitch": true, "noUncheckedIndexedAccess": true,
    "baseUrl": ".", "paths": { "@/*": ["./src/*"] }
  },
  "include": ["src"]
}
EOF

cat > "$BASE/../vite.config.ts" << 'EOF'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import path from 'path'
export default defineConfig({
  plugins: [react()],
  resolve: { alias: { '@': path.resolve(__dirname, './src') } },
  server: { port: 5173, host: true },
})
EOF

# Utils for shadcn
cat > "$BASE/lib/utils.ts" << 'EOF'
import { type ClassValue, clsx } from 'clsx'
import { twMerge } from 'tailwind-merge'
export function cn(...inputs: ClassValue[]) { return twMerge(clsx(inputs)) }
EOF

# API Client
cat > "$BASE/api/client.ts" << 'EOF'
import axios from 'axios'
const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://localhost:8080/api/v1',
  headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
})
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('access_token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  const tenantId = localStorage.getItem('tenant_id')
  if (tenantId) config.headers['X-Tenant-Id'] = tenantId
  return config
})
api.interceptors.response.use(
  (response) => response,
  async (error) => {
    if (error.response?.status === 401 && !error.config._retry) {
      error.config._retry = true
      const refreshToken = localStorage.getItem('refresh_token')
      if (refreshToken) {
        try {
          const { data } = await axios.post(
            `${import.meta.env.VITE_API_URL || 'http://localhost:8080/api/v1'}/auth/refresh`,
            { refresh_token: refreshToken }
          )
          localStorage.setItem('access_token', data.data.access_token)
          localStorage.setItem('refresh_token', data.data.refresh_token)
          error.config.headers.Authorization = `Bearer ${data.data.access_token}`
          return api(error.config)
        } catch { localStorage.clear(); window.location.href = '/login' }
      }
    }
    return Promise.reject(error)
  }
)
export default api
EOF

# useAuth hook
cat > "$BASE/hooks/useAuth.ts" << 'EOF'
import { useState, useCallback } from 'react'
import { useNavigate } from 'react-router-dom'
import api from '../api/client'
interface LoginData { email: string; password: string; tenant_slug: string }
interface User { id: string; name: string; email: string; role: string; tenant: { id: string; name: string; slug: string } }
export function useAuth() {
  const [user, setUser] = useState<User | null>(() => {
    const stored = localStorage.getItem('user'); return stored ? JSON.parse(stored) : null
  })
  const [error, setError] = useState<string | null>(null)
  const navigate = useNavigate()
  const login = useCallback(async (data: LoginData) => {
    setError(null)
    try {
      const response = await api.post('/auth/login', data)
      const { access_token, refresh_token, user } = response.data.data
      localStorage.setItem('access_token', access_token)
      localStorage.setItem('refresh_token', refresh_token)
      localStorage.setItem('tenant_id', user.tenant.id)
      localStorage.setItem('user', JSON.stringify(user))
      setUser(user)
      navigate('/dashboard')
    } catch (err: any) { setError(err.response?.data?.error?.message || 'Erro ao fazer login') }
  }, [navigate])
  const logout = useCallback(() => { localStorage.clear(); setUser(null); navigate('/login') }, [navigate])
  return { user, login, logout, error, isAuthenticated: !!user }
}
EOF

# Login page
cat > "$BASE/pages/Login.tsx" << 'EOF'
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
EOF

# App.tsx
cat > "$BASE/App.tsx" << 'EOF'
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import Login from './pages/Login'
const queryClient = new QueryClient({ defaultOptions: { queries: { retry: 1, staleTime: 30_000 } } })
function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const token = localStorage.getItem('access_token'); if (!token) return <Navigate to="/login" replace />; return <>{children}</>
}
export default function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<Login />} />
          <Route path="/dashboard" element={<ProtectedRoute><div className="p-8"><h1 className="text-2xl font-bold">Dashboard</h1></div></ProtectedRoute>} />
          <Route path="*" element={<Navigate to="/login" replace />} />
        </Routes>
      </BrowserRouter>
    </QueryClientProvider>
  )
}
EOF

# main.tsx
cat > "$BASE/main.tsx" << 'EOF'
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App'
import './index.css'
ReactDOM.createRoot(document.getElementById('root')!).render(<React.StrictMode><App /></React.StrictMode>)
EOF

echo "Frontend files created."
