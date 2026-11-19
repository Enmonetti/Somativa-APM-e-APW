// Transforma os erros do Axios/DRF em textos amigáveis para a tela.

export function mensagemDeErro(erro, padrao = 'Algo deu errado. Tente novamente.') {
  if (!erro?.response) {
    return 'Não foi possível conectar ao servidor. Verifique se a API está rodando.'
  }
  const dados = erro.response.data
  if (!dados || typeof dados !== 'object') return padrao
  if (typeof dados.detail === 'string') return dados.detail
  if (dados.non_field_errors?.length) return dados.non_field_errors[0]
  const primeiro = Object.values(dados)[0]
  if (Array.isArray(primeiro) && primeiro.length) return String(primeiro[0])
  return padrao
}

// Devolve { campo: 'mensagem' } para mostrar o erro embaixo de cada input.
export function errosPorCampo(erro) {
  const dados = erro?.response?.data
  const resultado = {}
  if (dados && typeof dados === 'object') {
    for (const [campo, valor] of Object.entries(dados)) {
      resultado[campo] = Array.isArray(valor) ? String(valor[0]) : String(valor)
    }
  }
  return resultado
}
