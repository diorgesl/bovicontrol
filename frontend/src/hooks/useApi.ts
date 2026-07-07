import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import api from '../api/client'

export function useFetch(path: string, params?: Record<string, any>) {
  return useQuery({
    queryKey: [path, params],
    queryFn: () => api.get(path, { params }).then(r => r.data),
  })
}

export function useCreate(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (data: any) => api.post(path, data).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
  })
}

export function useUpdate(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: ({ id, ...data }: any) => api.put(`${path}/${id}`, data).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
  })
}

export function useDelete(path: string) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (id: string) => api.delete(`${path}/${id}`).then(r => r.data),
    onSuccess: () => { qc.invalidateQueries() },
  })
}
