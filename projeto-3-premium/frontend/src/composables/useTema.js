import { ref } from 'vue'

const CHAVE = 'mangeflix_tema'

function temaInicial() {
  try {
    const salvo = localStorage.getItem(CHAVE)
    if (salvo === 'claro' || salvo === 'escuro') return salvo
  } catch {
    // localStorage indisponível: segue para a preferência do sistema.
  }
  return window.matchMedia?.('(prefers-color-scheme: dark)').matches ? 'escuro' : 'claro'
}

export const tema = ref(temaInicial())

function aplicar() {
  document.documentElement.dataset.tema = tema.value
}

export function iniciarTema() {
  aplicar()
}

export function alternarTema() {
  tema.value = tema.value === 'escuro' ? 'claro' : 'escuro'
  try {
    localStorage.setItem(CHAVE, tema.value)
  } catch {
    // sem problema: o tema só não será lembrado.
  }
  aplicar()
}
