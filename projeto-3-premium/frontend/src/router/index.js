import { createRouter, createWebHistory } from 'vue-router'
import { logado } from '../stores/auth'
import LoginView from '../views/LoginView.vue'
import CadastroView from '../views/CadastroView.vue'
import FilmesView from '../views/FilmesView.vue'
import FavoritosView from '../views/FavoritosView.vue'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', redirect: '/filmes' },
    { path: '/login', name: 'login', component: LoginView, meta: { somenteVisitante: true } },
    { path: '/cadastro', name: 'cadastro', component: CadastroView, meta: { somenteVisitante: true } },
    { path: '/filmes', name: 'filmes', component: FilmesView, meta: { requerLogin: true } },
    { path: '/favoritos', name: 'favoritos', component: FavoritosView, meta: { requerLogin: true } },
    { path: '/:pathMatch(.*)*', redirect: '/' },
  ],
})

router.beforeEach((to) => {
  if (to.meta.requerLogin && !logado.value) {
    return { name: 'login', query: { redirect: to.fullPath } }
  }
  if (to.meta.somenteVisitante && logado.value) {
    return { name: 'filmes' }
  }
})

export default router
