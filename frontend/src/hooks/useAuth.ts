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
