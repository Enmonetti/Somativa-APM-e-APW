import api from './api'

// params aceitos pela API: search, genero, ordering
export async function listarFilmes(params = {}) {
  const { data } = await api.get('/filmes/', { params })
  return data
}

export async function listarGeneros() {
  const { data } = await api.get('/generos/')
  return data
}

export async function obterFilme(id) {
  const { data } = await api.get(`/filmes/${id}/`)
  return data
}

export async function listarFavoritos() {
  const { data } = await api.get('/favoritos/')
  return data
}

export async function favoritarFilme(filmeId) {
  const { data } = await api.post('/favoritos/', { filme_id: filmeId })
  return data
}

export async function removerFavorito(favoritoId) {
  await api.delete(`/favoritos/${favoritoId}/`)
}
