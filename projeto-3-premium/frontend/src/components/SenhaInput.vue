<script setup>
import { ref } from 'vue'
import Icone from './Icone.vue'

defineProps({
  id: { type: String, required: true },
  autocomplete: { type: String, default: 'off' },
})

const modelo = defineModel({ type: String, default: '' })
const visivel = ref(false)
</script>

<template>
  <div class="senha">
    <input :id="id" v-model="modelo" :type="visivel ? 'text' : 'password'" :autocomplete="autocomplete" />
    <button
      type="button"
      class="olho"
      :aria-label="visivel ? 'Ocultar senha' : 'Mostrar senha'"
      @click="visivel = !visivel"
    >
      <Icone :nome="visivel ? 'olho-fechado' : 'olho'" :tamanho="18" />
    </button>
  </div>
</template>

<style scoped>
.senha {
  position: relative;
}
.senha input {
  padding-right: 3rem;
}
.olho {
  position: absolute;
  top: 50%;
  right: 0.5rem;
  transform: translateY(-50%);
  display: grid;
  place-items: center;
  width: 36px;
  height: 36px;
  border: 0;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  cursor: pointer;
}
.olho:hover {
  color: var(--accent);
  background: var(--accent-soft);
}
</style>
