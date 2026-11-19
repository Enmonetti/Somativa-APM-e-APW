<template>
  <div class="esqueleto" aria-hidden="true">
    <div class="capa"></div>
    <div class="linha curta"></div>
    <div class="linha"></div>
    <div class="linha media"></div>
  </div>
</template>

<style scoped>
.esqueleto {
  display: flex;
  flex-direction: column;
  gap: 0.6rem;
  padding-bottom: 1.1rem;
  background: var(--surface);
  border: 1.5px solid var(--border);
  border-radius: var(--radius);
  overflow: hidden;
}
.capa {
  aspect-ratio: 2 / 3;
}
.linha {
  height: 12px;
  margin-inline: 1rem;
  border-radius: 6px;
}
.curta {
  width: 30%;
}
.media {
  width: 65%;
}
.capa,
.linha {
  background: linear-gradient(90deg, var(--surface-2) 25%, var(--border) 50%, var(--surface-2) 75%);
  background-size: 200% 100%;
  animation: brilho 1.4s linear infinite;
}
@keyframes brilho {
  to {
    background-position: -200% 0;
  }
}
</style>
