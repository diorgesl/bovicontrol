// Map backend enum/slug values to Portuguese display labels

export const lotCategory: Record<string, string> = {
  purchase: 'Compra',
  rearing: 'Recria',
  fattening: 'Engorda',
  finishing: 'Terminação',
}

export const lotStatus: Record<string, string> = {
  active: 'Ativo',
  closed: 'Encerrado',
}

export const animalStatus: Record<string, string> = {
  active: 'Ativo',
  sold: 'Vendido',
  died: 'Morto',
  transferred: 'Transferido',
}

export const supplierCategory: Record<string, string> = {
  animal_supplier: 'Fornecedor de Animais',
  feed_supplier: 'Fornecedor de Insumos',
  vet: 'Veterinário',
  other: 'Outro',
}

export const customerType: Record<string, string> = {
  slaughterhouse: 'Frigorífico',
  broker: 'Intermediador',
  other: 'Outro',
}

export const costStatus: Record<string, string> = {
  pending: 'Pendente',
  paid: 'Pago',
  overdue: 'Vencido',
  cancelled: 'Cancelado',
}

export const revenueStatus: Record<string, string> = {
  pending: 'Pendente',
  received: 'Recebido',
  overdue: 'Vencido',
  cancelled: 'Cancelado',
}

export const paymentMethod: Record<string, string> = {
  pix: 'PIX',
  bank_transfer: 'Transferência',
  cash: 'Dinheiro',
  credit: 'Crédito',
}

export const healthRecordType: Record<string, string> = {
  vaccine: 'Vacina',
  medication: 'Medicamento',
  procedure: 'Procedimento',
  exam: 'Exame',
}

export const label = (map: Record<string, string>, key: string | undefined | null): string => {
  if (!key) return '-'
  return map[key] ?? key
}

// Brazilian beef cattle breeds
export const cattleBreeds = [
  'Nelore', 'Nelore PO', 'Angus', 'Angus PO', 'Brahman', 'Brangus', 'Tabapuã',
  'Guzerá', 'Gir', 'Senepol', 'Hereford', 'Braford', 'Charolês',
  'Simmental', 'Bonsmara', 'Canchim', 'Caracu', 'Simental', 'Wagyu',
]
