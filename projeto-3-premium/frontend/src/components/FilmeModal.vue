<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import Icone from './Icone.vue'
import { obterFilme } from '../services/filmesService'

const props = defineProps({
  filme: { type: Object, required: true },
  ocupado: { type: Boolean, default: false },
})

const emit = defineEmits(['fechar', 'alternar-favorito'])

const atualizando = ref(true)
const botaoFechar = ref(null)

function aoPressionarTecla(evento) {
  if (evento.key === 'Escape') emit('fechar')
}

onMounted(async () => {
  document.addEventListener('keydown', aoPressionarTecla)
  document.body.style.overflow = 'hidden'
  botaoFechar.value?.focus()

  // Busca os dados mais recentes do filme (GET /api/filmes/{id}/).
  try {
    const detalhes = await obterFilme(props.filme.id)
    Object.assign(props.filme, detalhes)
  } catch {
    // Se falhar, seguimos mostrando os dados que já estavam no card.
  } finally {
    atualizando.value = false
  }
})

onBeforeUnmount(() => {
  document.removeEventListener('keydown', aoPressionarTecla)
  document.body.style.overflow = ''
})
</script>

<template>
  <Teleport to="body">
    <div class="fundo" @click.self="emit('fechar')">
      <div class="modal" role="dialog" aria-modal="true" aria-labelledby="modal-titulo">
        <button ref="botaoFechar" type="button" class="fechar" aria-label="Fechar detalhes" @click="emit('fechar')">
          <Icone nome="fechar" />
        </button>

        <div class="capa">
          <img v-if="filme.imagem" :src="filme.imagem" :alt="`Pôster de ${filme.titulo}`" />
          <span v-else class="sem-imagem">{{ filme.titulo.charAt(0) }}</span>
        </div>

        <div class="conteudo">
          <div class="chips">
            <span v-if="filme.genero" class="chip">{{ filme.genero }}</span>
            <span class="chip neutro">{{ filme.ano_lancamento }}</span>
            <span v-if="filme.duracao" class="chip neutro">{{ filme.duracao }}</span>
            <span v-if="filme.nota != null" class="chip neutro">★ {{ filme.nota }} / 5</span>
          </div>
          <h2 id="modal-titulo">{{ filme.titulo }}</h2>
          <p class="sinopse" :class="{ atualizando }">{{ filme.sinopse }}</p>

          <button
            type="button"
            class="btn btn-bloco"
            :class="filme.favorito_id ? 'btn-suave' : 'btn-primario'"
            :disabled="ocupado"
            @click="emit('alternar-favorito', filme)"
          >
            <Icone nome="coracao" :tamanho="18" :preenchido="Boolean(filme.favorito_id)" />
            {{ filme.favorito_id ? 'Remover dos favoritos' : 'Adicionar aos favoritos' }}
          </button>
        </div>
      </div>
    </div>
  </Teleport>
</template>

<style scoped>
.fundo {
  position: fixed;
  inset: 0;
  z-index: 100;
  display: grid;
  place-items: center;
  padding: 1rem;
  background: rgba(10, 8, 24, 0.65);
  backdrop-filter: blur(6px);
  animation: aparecer 0.2s ease;
}
.modal {
  position: relative;
  display: grid;
  grid-template-columns: 280px 1fr;
  width: min(820px, 100%);
  max-height: calc(100vh - 2rem);
  overflow: auto;
  background: var(--surface);
  color: var(--text);
  border-radius: 24px;
  box-shadow: var(--shadow-lg);
  animation: subir 0.28s cubic-bezier(0.2, 0.8, 0.2, 1);
}
.capa {
  background: var(--surface-2);
  min-height: 100%;
}
.capa img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}
.sem-imagem {
  display: grid;
  place-items: center;
  height: 100%;
  min-height: 240px;
  font-size: 5rem;
  font-weight: 800;
  color: var(--accent);
}
.conteudo {
  display: flex;
  flex-direction: column;
  gap: 0.9rem;
  padding: 2.25rem 2rem 2rem;
}
.chips {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}
.chip {
  padding: 0.2rem 0.75rem;
  border-radius: 999px;
  background: var(--accent-soft);
  color: var(--accent);
  font-size: 0.8rem;
  font-weight: 700;
}
.chip.neutro {
  background: var(--surface-2);
  color: var(--muted);
}
h2 {
  font-size: 1.9rem;
}
.sinopse {
  margin: 0 0 0.6rem;
  color: var(--muted);
  font-size: 1rem;
  flex: 1;
  transition: opacity 0.2s;
}
.sinopse.atualizando {
  opacity: 0.7;
}
.fechar {
  position: absolute;
  top: 0.8rem;
  right: 0.8rem;
  z-index: 1;
  display: grid;
  place-items: center;
  width: 38px;
  height: 38px;
  border: 0;
  border-radius: 50%;
  background: var(--surface);
  color: var(--text);
  box-shadow: var(--shadow);
  cursor: pointer;
}

@keyframes aparecer {
  from {
    opacity: 0;
  }
}
@keyframes subir {
  from {
    opacity: 0;
    transform: translateY(24px) scale(0.97);
  }
}

@media (max-width: 680px) {
  .modal {
    grid-template-columns: 1fr;
  }
  .capa {
    max-height: 260px;
  }
  .capa img {
    object-position: center 25%;
  }
  .conteudo {
    padding: 1.5rem 1.25rem 1.5rem;
  }
}
</style>
