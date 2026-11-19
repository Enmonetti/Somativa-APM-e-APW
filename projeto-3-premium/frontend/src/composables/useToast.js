import { reactive } from 'vue'

export const toasts = reactive([])
let proximoId = 1

export function removerToast(id) {
  const posicao = toasts.findIndex((toast) => toast.id === id)
  if (posicao >= 0) toasts.splice(posicao, 1)
}

// tipo: 'sucesso' | 'erro'
export function mostrarToast(texto, tipo = 'sucesso', duracaoMs = 3200) {
  const id = proximoId++
  toasts.push({ id, texto, tipo })
  setTimeout(() => removerToast(id), duracaoMs)
}
