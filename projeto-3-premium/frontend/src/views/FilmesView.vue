<script setup>
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import EstadoVazio from '../components/EstadoVazio.vue'
import FilmeCard from '../components/FilmeCard.vue'
import FilmeModal from '../components/FilmeModal.vue'
import Icone from '../components/Icone.vue'
import SkeletonCard from '../components/SkeletonCard.vue'
import { mostrarToast } from '../composables/useToast'
import { favoritarFilme, listarFilmes, listarGeneros, removerFavorito } from '../services/filmesService'
import { mensagemDeErro } from '../services/erros'
import { sessao } from '../stores/auth'

const filmes = ref([])
const generos = ref([])
const busca = ref('')
const generoAtivo = ref('')
const ordem = ref('titulo')
const carregando = ref(true)
const erro = ref('')
const ocupados = ref(new Set())
const filmeAberto = ref(null)

let numeroDaRequisicao = 0
let temporizadorBusca = null

const primeiroNome = computed(() => (sessao.usuario?.nome || '').split(' ')[0])
const totalFavoritos = computed(() => filmes.value.filter((filme) => filme.favorito_id).length)
const filtrando = computed(() => Boolean(busca.value.trim() || generoAtivo.value))

// Filme em destaque: um dos mais bem avaliados com foto, que muda a cada dia.
const destaque = computed(() => {
  const comFoto = filmes.value.filter((filme) => filme.imagem)
  const melhorNota = Math.max(...comFoto.map((filme) => Number(filme.nota) || 0))
  const melhores = comFoto.filter((filme) => (Number(filme.nota) || 0) === melhorNota)
  if (!melhores.length) return null
  const dia = Math.floor(Date.now() / 86_400_000)
  return melhores[dia % melhores.length]
})

async function carregar() {
  const minhaRequisicao = ++numeroDaRequisicao
  carregando.value = true
  erro.value = ''
  try {
    const dados = await listarFilmes({
      search: busca.value.trim() || undefined,
      genero: generoAtivo.value || undefined,
      ordering: ordem.value,
    })
    if (minhaRequisicao !== numeroDaRequisicao) return // chegou uma resposta mais nova
    filmes.value = dados
  } catch (e) {
    if (minhaRequisicao !== numeroDaRequisicao) return
    erro.value = mensagemDeErro(e, 'Não foi possível carregar o catálogo.')
  } finally {
    if (minhaRequisicao === numeroDaRequisicao) carregando.value = false
  }
}

async function alternarFavorito(filme) {
  if (ocupados.value.has(filme.id)) return
  ocupados.value.add(filme.id)
  try {
    if (filme.favorito_id) {
      await removerFavorito(filme.favorito_id)
      filme.favorito_id = null
      mostrarToast(`"${filme.titulo}" foi removido dos favoritos.`)
    } else {
      const favorito = await favoritarFilme(filme.id)
      filme.favorito_id = favorito.id
      mostrarToast(`"${filme.titulo}" foi adicionado aos favoritos!`)
    }
  } catch (e) {
    mostrarToast(mensagemDeErro(e), 'erro')
  } finally {
    ocupados.value.delete(filme.id)
  }
}

function limparFiltros() {
  busca.value = ''
  generoAtivo.value = ''
}

watch(busca, () => {
  clearTimeout(temporizadorBusca)
  temporizadorBusca = setTimeout(carregar, 300)
})
watch([generoAtivo, ordem], carregar)

onMounted(async () => {
  try {
    generos.value = await listarGeneros()
  } catch {
    // Sem os gêneros o catálogo continua funcionando, só sem os filtros.
  }
  carregar()
})
onBeforeUnmount(() => clearTimeout(temporizadorBusca))
</script>

<template>
  <main>
    <header class="topo">
      <div>
        <h1>Olá, {{ primeiroNome }} 👋</h1>
        <p class="sub">O que vamos assistir hoje?</p>
      </div>
      <div class="numeros" aria-label="Resumo">
        <span class="numero"><b>{{ filmes.length }}</b> {{ filmes.length === 1 ? 'filme' : 'filmes' }}</span>
        <span class="numero destaque"><b>{{ totalFavoritos }}</b> {{ totalFavoritos === 1 ? 'favorito' : 'favoritos' }}</span>
      </div>
    </header>

    <section
      v-if="destaque && !filtrando && !erro"
      class="hero"
      :style="{ '--fundo': `url(${destaque.imagem})` }"
      aria-label="Filme em destaque"
    >
      <img class="destaque-poster" :src="destaque.imagem" alt="" />
      <div class="destaque-info">
        <span class="selo">Em destaque hoje</span>
        <h2>{{ destaque.titulo }}</h2>
        <p class="destaque-meta">
          <span v-if="destaque.nota != null" class="estrela">★ {{ destaque.nota }}</span>
          <span>{{ destaque.ano_lancamento }}</span>
          <span v-if="destaque.genero">{{ destaque.genero }}</span>
          <span v-if="destaque.duracao">{{ destaque.duracao }}</span>
        </p>
        <p class="destaque-sinopse">{{ destaque.sinopse }}</p>
        <button type="button" class="btn btn-primario" @click="filmeAberto = destaque">Mais informações</button>
      </div>
    </section>

    <div class="ferramentas">
      <label class="busca">
        <Icone nome="busca" :tamanho="18" />
        <span class="somente-leitor">Buscar filmes</span>
        <input v-model="busca" type="search" placeholder="Buscar por título, gênero ou sinopse…" />
      </label>

      <select v-model="ordem" class="ordem" aria-label="Ordenar filmes">
        <option value="titulo">Título (A → Z)</option>
        <option value="-titulo">Título (Z → A)</option>
        <option value="-ano_lancamento">Mais recentes</option>
        <option value="ano_lancamento">Mais antigos</option>
      </select>
    </div>

    <div v-if="generos.length" class="chips" role="group" aria-label="Filtrar por gênero">
      <button type="button" class="chip" :class="{ ativo: generoAtivo === '' }" @click="generoAtivo = ''">Todos</button>
      <button
        v-for="genero in generos"
        :key="genero"
        type="button"
        class="chip"
        :class="{ ativo: generoAtivo === genero }"
        @click="generoAtivo = genero"
      >
        {{ genero }}
      </button>
    </div>

    <div v-if="carregando && !filmes.length" class="grade" aria-busy="true">
      <SkeletonCard v-for="n in 8" :key="n" />
    </div>

    <div v-else-if="erro" class="alerta alerta-erro" role="alert">
      {{ erro }} <a href="#" @click.prevent="carregar">Tentar de novo</a>
    </div>

    <EstadoVazio
      v-else-if="!filmes.length"
      :titulo="filtrando ? 'Nenhum filme encontrado' : 'O catálogo está vazio'"
      :texto="filtrando ? 'Tente outro termo de busca ou outro gênero.' : 'Cadastre filmes pelo Django Admin ou rode o comando seed_filmes.'"
    >
      <button v-if="filtrando" type="button" class="btn btn-suave" @click="limparFiltros">Limpar filtros</button>
    </EstadoVazio>

    <div v-else class="grade" :class="{ atualizando: carregando }">
      <FilmeCard
        v-for="filme in filmes"
        :key="filme.id"
        :filme="filme"
        :ocupado="ocupados.has(filme.id)"
        @alternar-favorito="alternarFavorito"
        @abrir="filmeAberto = $event"
      />
    </div>

    <FilmeModal
      v-if="filmeAberto"
      :filme="filmeAberto"
      :ocupado="ocupados.has(filmeAberto.id)"
      @alternar-favorito="alternarFavorito"
      @fechar="filmeAberto = null"
    />
  </main>
</template>

<style scoped>
.topo {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 1rem;
  margin-bottom: 1.75rem;
}
h1 {
  font-size: 2rem;
}
.sub {
  margin: 0.2rem 0 0;
  color: var(--muted);
}
.numeros {
  display: flex;
  gap: 0.6rem;
}
.numero {
  padding: 0.45rem 1rem;
  border-radius: 999px;
  background: var(--surface);
  border: 1px solid var(--border);
  color: var(--muted);
  font-size: 0.88rem;
  font-weight: 600;
}
.numero b {
  color: var(--text);
}
.numero.destaque {
  background: var(--accent-soft);
  border-color: transparent;
  color: var(--accent);
}
.numero.destaque b {
  color: var(--accent);
}

.hero {
  position: relative;
  isolation: isolate;
  overflow: hidden;
  display: flex;
  align-items: center;
  gap: 1.75rem;
  margin-bottom: 1.75rem;
  padding: 1.75rem;
  border-radius: calc(var(--radius) + 6px);
  color: #fff;
  background: #0b1020;
  box-shadow: var(--shadow);
}
.hero::before {
  content: '';
  position: absolute;
  inset: -40px;
  z-index: -2;
  background: var(--fundo) center / cover;
  filter: blur(28px) saturate(1.3);
  opacity: 0.75;
}
.hero::after {
  content: '';
  position: absolute;
  inset: 0;
  z-index: -1;
  background: linear-gradient(90deg, rgba(8, 12, 28, 0.92) 0%, rgba(8, 12, 28, 0.7) 55%, rgba(8, 12, 28, 0.35) 100%);
}
.destaque-poster {
  flex: none;
  width: 150px;
  aspect-ratio: 2 / 3;
  object-fit: cover;
  border-radius: 14px;
  box-shadow: 0 18px 40px rgba(0, 0, 0, 0.5);
}
.destaque-info {
  max-width: 640px;
}
.selo {
  display: inline-block;
  padding: 0.25rem 0.75rem;
  border-radius: 999px;
  background: var(--gradient);
  font-size: 0.72rem;
  font-weight: 800;
  letter-spacing: 0.06em;
  text-transform: uppercase;
}
.hero h2 {
  margin: 0.6rem 0 0.35rem;
  font-size: clamp(1.5rem, 3vw, 2.3rem);
  line-height: 1.15;
}
.destaque-meta {
  display: flex;
  flex-wrap: wrap;
  gap: 0.4rem 1rem;
  margin: 0 0 0.75rem;
  color: rgba(255, 255, 255, 0.8);
  font-size: 0.9rem;
  font-weight: 600;
}
.estrela {
  color: #fbbf24;
}
.destaque-sinopse {
  margin: 0 0 1.1rem;
  color: rgba(255, 255, 255, 0.85);
  line-height: 1.55;
  display: -webkit-box;
  -webkit-line-clamp: 3;
  line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.ferramentas {
  display: flex;
  gap: 0.75rem;
  margin-bottom: 1rem;
}
.busca {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 0.6rem;
  padding: 0 1rem;
  background: var(--surface);
  border: 1.5px solid var(--border);
  border-radius: var(--radius-sm);
  color: var(--muted);
  transition: border-color 0.2s, box-shadow 0.2s;
}
.busca:focus-within {
  border-color: var(--accent);
  box-shadow: 0 0 0 4px var(--accent-soft);
}
.busca input {
  flex: 1;
  min-width: 0;
  padding: 0.8rem 0;
  border: 0;
  background: transparent;
  color: var(--text);
  font: 500 1rem var(--font);
}
.busca input:focus {
  outline: none;
}
.ordem {
  padding: 0 1rem;
  background: var(--surface);
  color: var(--text);
  border: 1.5px solid var(--border);
  border-radius: var(--radius-sm);
  font: 600 0.92rem var(--font);
}

.chips {
  display: flex;
  gap: 0.5rem;
  margin-bottom: 1.5rem;
  overflow-x: auto;
  padding-bottom: 0.35rem;
}
.chip {
  flex: none;
  padding: 0.45rem 1.05rem;
  border: 1.5px solid var(--border);
  border-radius: 999px;
  background: var(--surface);
  color: var(--muted);
  font: 600 0.85rem var(--font);
  cursor: pointer;
  transition: all 0.15s;
}
.chip:hover {
  color: var(--text);
  border-color: var(--accent);
}
.chip.ativo {
  background: var(--gradient);
  border-color: transparent;
  color: #fff;
}

.grade {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(210px, 1fr));
  gap: 1.4rem;
  transition: opacity 0.2s;
}
.grade.atualizando {
  opacity: 0.6;
}

@media (max-width: 560px) {
  h1 {
    font-size: 1.6rem;
  }
  .hero {
    padding: 1.1rem;
    gap: 1rem;
  }
  .destaque-poster {
    width: 96px;
  }
  .destaque-sinopse {
    -webkit-line-clamp: 2;
    line-clamp: 2;
  }
  .ferramentas {
    flex-direction: column;
  }
  .ordem {
    padding-block: 0.7rem;
  }
  .grade {
    grid-template-columns: repeat(2, 1fr);
    gap: 0.8rem;
  }
}
</style>
