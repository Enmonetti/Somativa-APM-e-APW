import axios from 'axios'

export const TOKEN_KEY = 'mangeflix_token'
export const REFRESH_KEY = 'mangeflix_refresh'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://127.0.0.1:8000/api',
  timeout: 15000,
})

// Ganchos configurados no main.js (evita importação circular com a store).
let aoExpirarSessao = () => {}
let aoRenovarToken = () => {}
export function definirAoExpirarSessao(funcao) {
  aoExpirarSessao = funcao
}
export function definirAoRenovarToken(funcao) {
  aoRenovarToken = funcao
}

api.interceptors.request.use((config) => {
  const token = localStorage.getItem(TOKEN_KEY)
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

// Se várias requisições falharem ao mesmo tempo, renovamos o token uma única vez.
let renovacaoEmAndamento = null

async function renovarAcesso() {
  const refresh = localStorage.getItem(REFRESH_KEY)
  if (!refresh) throw new Error('Sem refresh token')
  const { data } = await axios.post(`${api.defaults.baseURL}/token/refresh/`, { refresh })
  localStorage.setItem(TOKEN_KEY, data.access)
  aoRenovarToken(data.access)
  return data.access
}

const ROTAS_PUBLICAS = /\/(login|cadastro|token\/refresh)\//

api.interceptors.response.use(
  (resposta) => resposta,
  async (erro) => {
    const original = erro.config
    const expirou = erro.response?.status === 401 && original && !ROTAS_PUBLICAS.test(original.url || '')

    if (expirou && !original._jaTentouRenovar) {
      original._jaTentouRenovar = true
      try {
        renovacaoEmAndamento ??= renovarAcesso().finally(() => {
          renovacaoEmAndamento = null
        })
        const novoToken = await renovacaoEmAndamento
        original.headers.Authorization = `Bearer ${novoToken}`
        return api(original)
      } catch {
        aoExpirarSessao()
      }
    }
    return Promise.reject(erro)
  },
)

export default api
