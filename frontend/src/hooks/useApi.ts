import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import api from '../api/client'

export function useFetch(path: string, params?: Record<string, any>, enabled = true) {
  return useQuery({
    queryKey: [path, params],
    queryFn: () => api.get(path, { params }).then(r => r.data),
    enabled,
  })
}

export function useCreate(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (data: any) => api.post(path, data).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
    onError: (error: any) => {
      const detail = error?.response?.data?.error?.message
        || error?.response?.data?.message
        || (typeof error?.response?.data?.errors === 'object' ? Object.values(error.response.data.errors).flat().join('\n') : null)
        || error?.message
        || 'Erro ao criar registro'
      alert(detail)
    },
  })
}

export function useUpdate(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: ({ id, ...data }: any) => api.put(`${path}/${id}`, data).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
    onError: (error: any) => {
      const detail = error?.response?.data?.error?.message
        || error?.response?.data?.message
        || (typeof error?.response?.data?.errors === 'object' ? Object.values(error.response.data.errors).flat().join('\n') : null)
        || error?.message
        || 'Erro ao atualizar registro'
      alert(detail)
    },
  })
}

export function useDelete(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (id: string) => api.delete(`${path}/${id}`).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
    onError: (error: any) => {
      const detail = error?.response?.data?.error?.message
        || error?.response?.data?.message
        || error?.message
        || 'Erro ao excluir registro'
      alert(detail)
    },
  })
}
