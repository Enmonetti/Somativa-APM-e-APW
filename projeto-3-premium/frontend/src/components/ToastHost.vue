<script setup>
import { removerToast, toasts } from '../composables/useToast'
</script>

<template>
  <div class="toasts" aria-live="polite">
    <TransitionGroup name="toast">
      <button
        v-for="toast in toasts"
        :key="toast.id"
        type="button"
        class="toast"
        :class="toast.tipo"
        @click="removerToast(toast.id)"
      >
        <span class="icone">{{ toast.tipo === 'erro' ? '!' : '✓' }}</span>
        <span>{{ toast.texto }}</span>
      </button>
    </TransitionGroup>
  </div>
</template>

<style scoped>
.toasts {
  position: fixed;
  top: 1rem;
  right: 1rem;
  z-index: 200;
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 0.6rem;
  max-width: calc(100vw - 2rem);
  pointer-events: none;
}
.toast {
  pointer-events: auto;
  display: flex;
  align-items: center;
  gap: 0.7rem;
  padding: 0.8rem 1.1rem;
  background: var(--surface);
  color: var(--text);
  border: 1px solid var(--border);
  border-radius: var(--radius-sm);
  box-shadow: var(--shadow-lg);
  font: 600 0.9rem var(--font);
  text-align: left;
  cursor: pointer;
}
.icone {
  flex: none;
  display: grid;
  place-items: center;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: var(--success);
  color: #fff;
  font-size: 0.8rem;
  font-weight: 800;
}
.toast.erro .icone {
  background: var(--danger);
}

.toast-enter-active,
.toast-leave-active {
  transition: all 0.28s ease;
}
.toast-enter-from,
.toast-leave-to {
  opacity: 0;
  transform: translateY(-14px) scale(0.96);
}

@media (max-width: 860px) {
  .toasts {
    left: 1rem;
    align-items: center;
  }
}
</style>
