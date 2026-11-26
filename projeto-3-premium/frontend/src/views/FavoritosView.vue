<script setup>
import { onMounted, ref } from 'vue'
import EstadoVazio from '../components/EstadoVazio.vue'
import Icone from '../components/Icone.vue'
import { mostrarToast } from '../composables/useToast'
import { listarFavoritos, removerFavorito } from '../services/filmesService'
import { mensagemDeErro } from '../services/erros'

const favoritos = ref([])
const carregando = ref(true)
const erro = ref('')
const ocupados = ref(new Set())

function formatarData(iso) {
  return new Date(iso).toLocaleDateString('pt-BR')
}

async function carregar() {
  carregando.value = true
  erro.value = ''
  try {
    favoritos.value = await listarFavoritos()
  } catch (e) {
    erro.value = mensagemDeErro(e, 'Não foi possível carregar seus favoritos.')
  } finally {
    carregando.value = false
  }
}

async function remover(item) {
  if (ocupados.value.has(item.id)) return
  ocupados.value.add(item.id)
  try {
    await removerFavorito(item.id)
    favoritos.value = favoritos.value.filter((favorito) => favorito.id !== item.id)
    mostrarToast(`"${item.filme.titulo}" foi removido dos favoritos.`)
  } catch (e) {
    mostrarToast(mensagemDeErro(e), 'erro')
  } finally {
    ocupados.value.delete(item.id)
  }
}

onMounted(carregar)
</script>

<template>
  <main>
    <header class="topo">
      <h1>Meus favoritos</h1>
      <p class="sub">
        <template v-if="carregando">Carregando…</template>
        <template v-else-if="!erro">
          {{ favoritos.length }} {{ favoritos.length === 1 ? 'filme salvo' : 'filmes salvos' }} na sua conta
        </template>
      </p>
    </header>

    <div v-if="erro" class="alerta alerta-erro" role="alert">
      {{ erro }} <a href="#" @click.prevent="carregar">Tentar de novo</a>
    </div>

    <div v-else-if="carregando" class="lista" aria-busy="true">
      <div v-for="n in 3" :key="n" class="linha-esqueleto"></div>
    </div>

    <EstadoVazio
      v-else-if="!favoritos.length"
      titulo="Você ainda não tem favoritos"
      texto="Explore o catálogo e toque no coração dos filmes que você mais gosta."
    >
      <RouterLink to="/filmes" class="btn btn-primario">Explorar catálogo</RouterLink>
    </EstadoVazio>

    <TransitionGroup v-else name="lista" tag="ul" class="lista">
      <li v-for="item in favoritos" :key="item.id" class="item">
        <div class="miniatura">
          <img v-if="item.filme.imagem" :src="item.filme.imagem" :alt="`Pôster de ${item.filme.titulo}`" loading="lazy" />
          <span v-else>{{ item.filme.titulo.charAt(0) }}</span>
        </div>

        <div class="info">
          <h2>{{ item.filme.titulo }}</h2>
          <p class="chips">
            <span v-if="item.filme.genero" class="chip">{{ item.filme.genero }}</span>
            <span class="chip neutro">{{ item.filme.ano_lancamento }}</span>
          </p>
          <p class="sinopse">{{ item.filme.sinopse }}</p>
          <small class="data">Adicionado em {{ formatarData(item.data_favoritado) }}</small>
        </div>

        <button
          type="button"
          class="btn btn-perigo remover"
          :disabled="ocupados.has(item.id)"
          :aria-label="`Remover ${item.filme.titulo} dos favoritos`"
          @click="remover(item)"
        >
          <Icone nome="fechar" :tamanho="16" />
          <span>Remover</span>
        </button>
      </li>
    </TransitionGroup>
  </main>
</template>

<style scoped>
.topo {
  margin-bottom: 1.75rem;
}
h1 {
  font-size: 2rem;
}
.sub {
  margin: 0.2rem 0 0;
  color: var(--muted);
}

.lista {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 0.9rem;
}
.item {
  display: flex;
  align-items: center;
  gap: 1.1rem;
  padding: 0.9rem;
  background: var(--surface);
  border: 1.5px solid var(--border);
  border-radius: var(--radius);
  box-shadow: var(--shadow);
}
.miniatura {
  flex: none;
  width: 84px;
  aspect-ratio: 2 / 3;
  border-radius: 10px;
  overflow: hidden;
  background: var(--surface-2);
  display: grid;
  place-items: center;
  font-size: 2rem;
  font-weight: 800;
  color: var(--accent);
}
.miniatura img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}
.info {
  flex: 1;
  min-width: 0;
}
.info h2 {
  font-size: 1.15rem;
}
.chips {
  display: flex;
  gap: 0.4rem;
  margin: 0.4rem 0;
}
.chip {
  padding: 0.1rem 0.65rem;
  border-radius: 999px;
  background: var(--accent-soft);
  color: var(--accent);
  font-size: 0.75rem;
  font-weight: 700;
}
.chip.neutro {
  background: var(--surface-2);
  color: var(--muted);
}
.sinopse {
  margin: 0 0 0.35rem;
  color: var(--muted);
  font-size: 0.88rem;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.data {
  color: var(--muted);
  font-size: 0.78rem;
}
.remover {
  flex: none;
}

.linha-esqueleto {
  height: 138px;
  border-radius: var(--radius);
  background: linear-gradient(90deg, var(--surface-2) 25%, var(--border) 50%, var(--surface-2) 75%);
  background-size: 200% 100%;
  animation: brilho 1.4s linear infinite;
}
@keyframes brilho {
  to {
    background-position: -200% 0;
  }
}

.lista-enter-active,
.lista-leave-active {
  transition: all 0.3s ease;
}
.lista-enter-from,
.lista-leave-to {
  opacity: 0;
  transform: translateX(30px);
}

@media (max-width: 560px) {
  h1 {
    font-size: 1.6rem;
  }
  .item {
    flex-wrap: wrap;
  }
  .info {
    flex-basis: calc(100% - 100px);
  }
  .remover {
    width: 100%;
  }
}
</style>
