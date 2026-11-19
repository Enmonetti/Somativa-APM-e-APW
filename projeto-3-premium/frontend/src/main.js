import { createApp } from 'vue'
import App from './App.vue'
import router from './router'
import { definirAoExpirarSessao, definirAoRenovarToken } from './services/api'
import { atualizarToken, logout } from './stores/auth'
import { iniciarTema } from './composables/useTema'
import './style.css'

iniciarTema()
definirAoRenovarToken(atualizarToken)
definirAoExpirarSessao(() => {
  logout()
  router.push({ name: 'login', query: { sessao: 'expirada' } })
})

createApp(App).use(router).mount('#app')
