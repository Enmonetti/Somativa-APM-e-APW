<script setup>
defineProps({
  titulo: { type: String, required: true },
  texto: { type: String, default: '' },
})
</script>

<template>
  <div class="vazio" role="status">
    <svg class="ilustracao" viewBox="0 0 120 120" aria-hidden="true">
      <defs>
        <linearGradient id="grad-vazio" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stop-color="#7c3aed" />
          <stop offset="1" stop-color="#ec4899" />
        </linearGradient>
      </defs>
      <circle cx="60" cy="60" r="54" fill="url(#grad-vazio)" opacity="0.14" />
      <rect x="28" y="38" width="64" height="48" rx="8" fill="none" stroke="url(#grad-vazio)" stroke-width="5" />
      <path d="M44 38v48M76 38v48M28 54h16M28 70h16M76 54h16M76 70h16" stroke="url(#grad-vazio)" stroke-width="4" stroke-linecap="round" />
    </svg>
    <h2>{{ titulo }}</h2>
    <p v-if="texto">{{ texto }}</p>
    <slot />
  </div>
</template>

<style scoped>
.vazio {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.5rem;
  padding: 3.5rem 1rem;
  text-align: center;
  background: var(--surface);
  border: 2px dashed var(--border);
  border-radius: var(--radius);
}
.ilustracao {
  width: 120px;
  height: 120px;
}
h2 {
  font-size: 1.3rem;
}
p {
  margin: 0 0 0.6rem;
  max-width: 38ch;
  color: var(--muted);
}
</style>
