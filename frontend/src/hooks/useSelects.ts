import { useFetch } from './useApi'

interface Option {
  value: string
  label: string
  weightKg?: number
}

export function useLots(farmId?: string): { options: Option[]; lotById: Record<string, any>; isLoading: boolean } {
  const params: Record<string, any> = { per_page: 100 }
  if (farmId) params['filter[status]'] = 'active'
  const { data, isLoading } = useFetch('/lots', params)
  const lots = data?.data ?? []
  return {
    options: lots.map((l: any) => ({ value: l.id, label: l.code })),
    lotById: Object.fromEntries(lots.map((l: any) => [l.id, l])),
    isLoading,
  }
}

export function useFarms(): { options: Option[]; isLoading: boolean } {
  const { data, isLoading } = useFetch('/farms', { per_page: 50 })
  return {
    options: (data?.data ?? []).map((f: any) => ({ value: f.id, label: f.name })),
    isLoading,
  }
}

export function useCategories(type?: 'cost' | 'revenue'): { options: Option[]; isLoading: boolean } {
  const params: Record<string, any> = { per_page: 50 }
  if (type) params['filter[type]'] = type
  const { data, isLoading } = useFetch('/categories', params)
  return {
    options: (data?.data ?? []).map((c: any) => ({ value: c.id, label: c.name })),
    isLoading,
  }
}

export function useCustomers(): { options: Option[]; isLoading: boolean } {
  const { data, isLoading } = useFetch('/customers', { per_page: 50 })
  return {
    options: (data?.data ?? []).map((c: any) => ({ value: c.id, label: c.name })),
    isLoading,
  }
}

export function useSuppliers(): { options: Option[]; isLoading: boolean } {
  const { data, isLoading } = useFetch('/suppliers', { per_page: 50 })
  return {
    options: (data?.data ?? []).map((s: any) => ({ value: s.id, label: s.name })),
    isLoading,
  }
}

export function useAnimals(lotId: string): { options: Option[]; animals: any[]; weightByAnimalId: Record<string, number>; isLoading: boolean } {
  const enabled = lotId.length > 0
  const { data, isLoading } = useFetch(
    '/animals',
    { 'filter[lot_id]': lotId, 'filter[status]': 'active', per_page: 500 },
    enabled,
  )
  const animals = data?.data ?? []
  return {
    options: animals.map((a: any) => ({
      value: a.id,
      label: `${a.tag} (${Number(a.current_weight_kg || a.initial_weight_kg).toFixed(0)} kg)`,
      weightKg: Number(a.current_weight_kg || a.initial_weight_kg),
    })),
    animals,
    weightByAnimalId: Object.fromEntries(animals.map((a: any) => [a.id, Number(a.current_weight_kg || a.initial_weight_kg)])),
    isLoading,
  }
}

export function useBreeds(): { options: { value: string; label: string }[] } {
  return {
    options: [
      'Nelore', 'Nelore PO', 'Angus', 'Brahman', 'Brangus', 'Tabapuã',
      'Guzerá', 'Gir', 'Senepol', 'Hereford', 'Braford', 'Charolês',
      'Simmental', 'Bonsmara', 'Canchim', 'Caracu', 'Wagyu',
    ].map(b => ({ value: b, label: b })),
  }
}
