<script setup>
import Icone from './Icone.vue'
import { alternarTema, tema } from '../composables/useTema'

defineProps({
  titulo: { type: String, required: true },
  subtitulo: { type: String, default: '' },
})
</script>

<template>
  <main class="shell">
    <div class="blob b1" aria-hidden="true"></div>
    <div class="blob b2" aria-hidden="true"></div>
    <div class="blob b3" aria-hidden="true"></div>

    <button
      type="button"
      class="tema"
      :aria-label="tema === 'escuro' ? 'Mudar para o tema claro' : 'Mudar para o tema escuro'"
      @click="alternarTema"
    >
      <Icone :nome="tema === 'escuro' ? 'sol' : 'lua'" />
    </button>

    <section class="cartao">
      <div class="marca">
        <span class="marca-icone">M</span>
        <span class="marca-texto">Mange<b>Flix</b></span>
      </div>
      <h1>{{ titulo }}</h1>
      <p v-if="subtitulo" class="sub">{{ subtitulo }}</p>
      <slot />
      <div class="rodape"><slot name="rodape" /></div>
    </section>
  </main>
</template>

<style scoped>
.shell {
  position: relative;
  min-height: 100vh;
  display: grid;
  place-items: center;
  padding: 1.5rem;
  overflow: hidden;
}
.blob {
  position: absolute;
  border-radius: 50%;
  filter: blur(70px);
  opacity: 0.45;
  animation: flutuar 14s ease-in-out infinite alternate;
}
.b1 {
  width: 460px;
  height: 460px;
  background: #7c3aed;
  top: -140px;
  left: -120px;
}
.b2 {
  width: 400px;
  height: 400px;
  background: #ec4899;
  bottom: -140px;
  right: -100px;
  animation-delay: -5s;
}
.b3 {
  width: 280px;
  height: 280px;
  background: #38bdf8;
  top: 40%;
  left: 55%;
  animation-delay: -9s;
  opacity: 0.3;
}
@keyframes flutuar {
  to {
    transform: translate(40px, 30px) scale(1.12);
  }
}

.tema {
  position: absolute;
  top: 1rem;
  right: 1rem;
  z-index: 2;
  display: grid;
  place-items: center;
  width: 42px;
  height: 42px;
  border: 1px solid var(--border);
  border-radius: 50%;
  background: var(--surface);
  color: var(--text);
  cursor: pointer;
}

.cartao {
  position: relative;
  z-index: 1;
  width: min(440px, 100%);
  padding: 2.25rem 2rem;
  background: color-mix(in srgb, var(--surface) 86%, transparent);
  backdrop-filter: blur(18px);
  border: 1px solid var(--border);
  border-radius: 24px;
  box-shadow: var(--shadow-lg);
}
.marca {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  margin-bottom: 1.5rem;
  font-size: 1.25rem;
  font-weight: 600;
}
.marca b {
  font-weight: 800;
  background: var(--gradient);
  -webkit-background-clip: text;
  background-clip: text;
  color: transparent;
}
.marca-icone {
  display: grid;
  place-items: center;
  width: 36px;
  height: 36px;
  border-radius: 11px;
  background: var(--gradient);
  color: #fff;
  font-weight: 800;
}
h1 {
  font-size: 1.8rem;
}
.sub {
  margin: 0.3rem 0 1.5rem;
  color: var(--muted);
}
.rodape {
  margin-top: 1.4rem;
  text-align: center;
  color: var(--muted);
}
</style>
