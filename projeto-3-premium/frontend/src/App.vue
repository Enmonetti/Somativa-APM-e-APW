<script setup>
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import Navbar from './components/Navbar.vue'
import ToastHost from './components/ToastHost.vue'

const route = useRoute()
const comMenu = computed(() => Boolean(route.meta.requerLogin))
</script>

<template>
  <div v-if="comMenu" class="app">
    <Navbar />
    <div class="area">
      <RouterView />
    </div>
  </div>
  <RouterView v-else />

  <ToastHost />
</template>

<style scoped>
.area {
  margin-left: var(--sidebar);
  padding: 2.25rem 2.75rem 4rem;
  max-width: calc(var(--sidebar) + 1400px);
}

@media (max-width: 860px) {
  .area {
    margin-left: 0;
    padding: 1.25rem 1rem 6.5rem;
  }
}
</style>
