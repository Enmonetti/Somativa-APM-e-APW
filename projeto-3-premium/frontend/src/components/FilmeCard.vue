<script setup>
import Icone from './Icone.vue'

defineProps({
  filme: { type: Object, required: true },
  ocupado: { type: Boolean, default: false },
})

defineEmits(['alternar-favorito', 'abrir'])
</script>

<template>
  <article class="card" :class="{ favorito: filme.favorito_id }">
    <button type="button" class="poster" :aria-label="`Ver detalhes de ${filme.titulo}`" @click="$emit('abrir', filme)">
      <img v-if="filme.imagem" :src="filme.imagem" :alt="`Pôster de ${filme.titulo}`" loading="lazy" />
      <span v-else class="sem-imagem">{{ filme.titulo.charAt(0) }}</span>
      <span class="ano">{{ filme.ano_lancamento }}</span>
    </button>

    <button
      type="button"
      class="coracao"
      :class="{ ativo: filme.favorito_id }"
      :disabled="ocupado"
      :aria-pressed="Boolean(filme.favorito_id)"
      :aria-label="filme.favorito_id ? `Remover ${filme.titulo} dos favoritos` : `Adicionar ${filme.titulo} aos favoritos`"
      @click="$emit('alternar-favorito', filme)"
    >
      <Icone nome="coracao" :tamanho="18" :preenchido="Boolean(filme.favorito_id)" />
    </button>

    <div class="corpo">
      <span v-if="filme.genero" class="genero">{{ filme.genero }}</span>
      <h3>{{ filme.titulo }}</h3>
      <p v-if="filme.duracao || filme.nota != null" class="meta">
        <span v-if="filme.nota != null" class="nota" :aria-label="`Nota ${filme.nota} de 5`">★ {{ filme.nota }}</span>
        <span v-if="filme.duracao">{{ filme.duracao }}</span>
      </p>
      <p class="sinopse">{{ filme.sinopse }}</p>
    </div>
  </article>
</template>

<style scoped>
.card {
  position: relative;
  display: flex;
  flex-direction: column;
  background: var(--surface);
  border: 1.5px solid var(--border);
  border-radius: var(--radius);
  overflow: hidden;
  box-shadow: var(--shadow);
  transition: transform 0.2s, border-color 0.2s, box-shadow 0.2s;
}
.card:hover {
  transform: translateY(-4px);
  border-color: var(--accent);
  box-shadow: var(--shadow-lg);
}
.card.favorito {
  border-color: var(--accent-2);
}

.poster {
  position: relative;
  display: block;
  width: 100%;
  padding: 0;
  border: 0;
  aspect-ratio: 2 / 3;
  background: var(--surface-2);
  cursor: pointer;
  overflow: hidden;
}
.poster img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
  transition: transform 0.35s;
}
.poster::after {
  content: '';
  position: absolute;
  inset: auto 0 0;
  height: 40%;
  background: linear-gradient(to top, rgba(0, 0, 0, 0.55), transparent);
  pointer-events: none;
}
.card:hover .poster img {
  transform: scale(1.05);
}
.sem-imagem {
  display: grid;
  place-items: center;
  height: 100%;
  font-size: 4rem;
  font-weight: 800;
  color: var(--accent);
}
.ano {
  position: absolute;
  z-index: 1;
  left: 0.6rem;
  bottom: 0.6rem;
  padding: 0.15rem 0.6rem;
  border-radius: 999px;
  background: rgba(0, 0, 0, 0.6);
  backdrop-filter: blur(6px);
  color: #fff;
  font-size: 0.75rem;
  font-weight: 700;
}

.coracao {
  position: absolute;
  top: 0.65rem;
  right: 0.65rem;
  display: grid;
  place-items: center;
  width: 38px;
  height: 38px;
  border: 0;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.92);
  color: #33415c;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
  cursor: pointer;
  transition: transform 0.15s, background 0.15s, color 0.15s;
}
.coracao:hover:not(:disabled) {
  transform: scale(1.1);
  color: var(--accent-2);
}
.coracao.ativo {
  background: var(--gradient);
  color: #fff;
}
.coracao:disabled {
  opacity: 0.7;
  cursor: wait;
}

.corpo {
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
  padding: 0.9rem 1rem 1.1rem;
}
.genero {
  align-self: flex-start;
  padding: 0.1rem 0.6rem;
  border-radius: 999px;
  background: var(--accent-soft);
  color: var(--accent);
  font-size: 0.72rem;
  font-weight: 700;
}
h3 {
  font-size: 1.02rem;
}
.meta {
  display: flex;
  gap: 0.75rem;
  margin: 0;
  color: var(--muted);
  font-size: 0.8rem;
  font-weight: 600;
}
.nota {
  color: #e0a100;
}
.sinopse {
  margin: 0;
  color: var(--muted);
  font-size: 0.85rem;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
</style>
