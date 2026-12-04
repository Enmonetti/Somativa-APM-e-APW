import { computed, reactive } from 'vue'
import api, { REFRESH_KEY, TOKEN_KEY } from '../services/api'

const USUARIO_KEY = 'mangeflix_usuario'

function lerUsuarioSalvo() {
  try {
    return JSON.parse(localStorage.getItem(USUARIO_KEY))
  } catch {
    return null
  }
}

export const sessao = reactive({
  token: localStorage.getItem(TOKEN_KEY),
  usuario: lerUsuarioSalvo(),
})

export const logado = computed(() => Boolean(sessao.token))

function iniciarSessao(data) {
  sessao.token = data.access
  sessao.usuario = data.usuario
  localStorage.setItem(TOKEN_KEY, data.access)
  localStorage.setItem(REFRESH_KEY, data.refresh)
  localStorage.setItem(USUARIO_KEY, JSON.stringify(data.usuario))
}

export async function login(identificador, senha) {
  const { data } = await api.post('/login/', { identificador, senha })
  iniciarSessao(data)
}

// Cadastra e já entra na conta (a API devolve os tokens junto).
// Se por algum motivo os tokens não vierem, faz o login com os mesmos dados.
export async function cadastrar(dados) {
  const { data } = await api.post('/cadastro/', dados)
  if (data.access) iniciarSessao(data)
  else await login(dados.email, dados.senha)
  return data
}

export function atualizarToken(novoAccess) {
  sessao.token = novoAccess
}

export function logout() {
  sessao.token = null
  sessao.usuario = null
  localStorage.removeItem(TOKEN_KEY)
  localStorage.removeItem(REFRESH_KEY)
  localStorage.removeItem(USUARIO_KEY)
}
