// API "de mentirinha" para os testes: intercepta as chamadas HTTP do navegador
// e responde como o backend Django responderia (mesmas rotas e formatos).

const FILMES = [
  { id: 1, titulo: 'Matrix', sinopse: 'Um programador descobre a simulação.', genero: 'Ficção Científica', ano_lancamento: 1999, imagem: null },
  { id: 2, titulo: 'Mad Max', sinopse: 'Perseguição no deserto.', genero: 'Ação', ano_lancamento: 2015, imagem: null },
  { id: 3, titulo: 'Toy Story', sinopse: 'Brinquedos que ganham vida.', genero: 'Animação', ano_lancamento: 1995, imagem: null },
]

const USUARIO = { id: 1, nome: 'Ana Teste', email: 'ana@exemplo.com' }

function json(rota, status, corpo) {
  return rota.fulfill({ status, contentType: 'application/json', body: JSON.stringify(corpo) })
}

export async function mockarApi(page, { senhaCorreta = 'SenhaForte#2026' } = {}) {
  const estado = { favoritos: [], proximoFavorito: 1, cadastros: [] }

  const filmeComFavorito = (filme) => ({
    ...filme,
    favorito_id: estado.favoritos.find((f) => f.filme_id === filme.id)?.id ?? null,
  })

  await page.route('**/api/**', async (rota) => {
    const requisicao = rota.request()
    const metodo = requisicao.method()
    const caminho = new URL(requisicao.url()).pathname.replace(/^.*\/api/, '')
    const autenticado = Boolean(requisicao.headers()['authorization'])

    if (caminho === '/cadastro/' && metodo === 'POST') {
      estado.cadastros.push(requisicao.postDataJSON())
      return json(rota, 201, {
        mensagem: 'Conta criada com sucesso!',
        access: 'token-de-teste',
        refresh: 'refresh-de-teste',
        usuario: USUARIO,
      })
    }

    if (caminho === '/login/' && metodo === 'POST') {
      const { senha } = requisicao.postDataJSON()
      if (senha !== senhaCorreta) return json(rota, 400, { non_field_errors: ['Usuário ou senha inválidos.'] })
      return json(rota, 200, { access: 'token-de-teste', refresh: 'refresh-de-teste', usuario: USUARIO })
    }

    if (!autenticado) return json(rota, 401, { detail: 'As credenciais de autenticação não foram fornecidas.' })

    if (caminho === '/generos/') return json(rota, 200, ['Ação', 'Animação', 'Ficção Científica'])

    if (caminho === '/filmes/' && metodo === 'GET') {
      const url = new URL(requisicao.url())
      const busca = (url.searchParams.get('search') || '').toLowerCase()
      const genero = url.searchParams.get('genero')
      const lista = FILMES.filter((f) => (!genero || f.genero === genero) && (!busca || f.titulo.toLowerCase().includes(busca)))
      return json(rota, 200, lista.map(filmeComFavorito))
    }

    const detalhe = caminho.match(/^\/filmes\/(\d+)\/$/)
    if (detalhe && metodo === 'GET') {
      const filme = FILMES.find((f) => f.id === Number(detalhe[1]))
      return filme ? json(rota, 200, filmeComFavorito(filme)) : json(rota, 404, { detail: 'Não encontrado.' })
    }

    if (caminho === '/favoritos/' && metodo === 'GET') {
      return json(
        rota,
        200,
        estado.favoritos.map((f) => ({
          id: f.id,
          filme: { ...FILMES.find((filme) => filme.id === f.filme_id), favorito_id: f.id },
          data_favoritado: '2026-06-22T12:00:00Z',
        })),
      )
    }

    if (caminho === '/favoritos/' && metodo === 'POST') {
      const { filme_id } = requisicao.postDataJSON()
      if (estado.favoritos.some((f) => f.filme_id === filme_id)) {
        return json(rota, 400, { non_field_errors: ['Este filme já está nos seus favoritos.'] })
      }
      const favorito = { id: estado.proximoFavorito++, filme_id }
      estado.favoritos.push(favorito)
      const filme = FILMES.find((f) => f.id === filme_id)
      return json(rota, 201, { id: favorito.id, filme: { ...filme, favorito_id: favorito.id }, data_favoritado: '2026-06-22T12:00:00Z' })
    }

    const remocao = caminho.match(/^\/favoritos\/(\d+)\/$/)
    if (remocao && metodo === 'DELETE') {
      estado.favoritos = estado.favoritos.filter((f) => f.id !== Number(remocao[1]))
      return rota.fulfill({ status: 204 })
    }

    return json(rota, 404, { detail: 'Rota não simulada nos testes.' })
  })

  return estado
}

export const SENHA_CORRETA = 'SenhaForte#2026'
export const EMAIL = 'ana@exemplo.com'
