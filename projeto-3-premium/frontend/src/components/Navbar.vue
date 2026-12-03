<script setup>
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import Icone from './Icone.vue'
import { alternarTema, tema } from '../composables/useTema'
import { logout, sessao } from '../stores/auth'

const router = useRouter()

const nome = computed(() => sessao.usuario?.nome || 'Visitante')
const inicial = computed(() => nome.value.charAt(0).toUpperCase())

function sair() {
  logout()
  router.push({ name: 'login' })
}
</script>

<template>
  <aside class="menu">
    <RouterLink to="/filmes" class="logo" aria-label="MangeFlix — ir para o catálogo">
      <span class="logo-icone">M</span>
      <span class="logo-texto">Mange<b>Flix</b></span>
    </RouterLink>

    <nav class="links" aria-label="Navegação principal">
      <RouterLink to="/filmes" class="item">
        <Icone nome="filmes" />
        <span>Catálogo</span>
      </RouterLink>
      <RouterLink to="/favoritos" class="item">
        <Icone nome="coracao" />
        <span>Meus favoritos</span>
      </RouterLink>
    </nav>

    <div class="rodape">
      <div class="usuario">
        <span class="avatar" aria-hidden="true">{{ inicial }}</span>
        <div class="dados">
          <strong>{{ nome }}</strong>
          <small>{{ sessao.usuario?.email }}</small>
        </div>
      </div>

      <div class="acoes">
        <button
          type="button"
          class="item"
          :aria-label="tema === 'escuro' ? 'Mudar para o tema claro' : 'Mudar para o tema escuro'"
          @click="alternarTema"
        >
          <Icone :nome="tema === 'escuro' ? 'sol' : 'lua'" />
          <span>Tema</span>
        </button>
        <button type="button" class="item sair" @click="sair">
          <Icone nome="sair" />
          <span>Sair</span>
        </button>
      </div>
    </div>
  </aside>
</template>

<style scoped>
.menu {
  position: fixed;
  inset: 0 auto 0 0;
  width: var(--sidebar);
  z-index: 40;
  display: flex;
  flex-direction: column;
  gap: 2rem;
  padding: 1.5rem 1.1rem;
  background: color-mix(in srgb, var(--surface) 72%, transparent);
  backdrop-filter: blur(18px);
  border-right: 1px solid var(--border);
}

.logo {
  display: flex;
  align-items: center;
  gap: 0.7rem;
  padding-inline: 0.5rem;
  color: var(--text);
  font-size: 1.35rem;
  font-weight: 600;
}
.logo:hover {
  text-decoration: none;
}
.logo b {
  font-weight: 800;
  background: var(--gradient);
  -webkit-background-clip: text;
  background-clip: text;
  color: transparent;
}
.logo-icone {
  display: grid;
  place-items: center;
  width: 38px;
  height: 38px;
  border-radius: 12px;
  background: var(--gradient);
  color: #fff;
  font-weight: 800;
  box-shadow: 0 8px 18px rgba(29, 78, 216, 0.35);
}

.links {
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
}

.item {
  display: flex;
  align-items: center;
  gap: 0.85rem;
  width: 100%;
  padding: 0.75rem 0.9rem;
  border: 0;
  border-radius: var(--radius-sm);
  background: transparent;
  color: var(--muted);
  font: 600 0.95rem var(--font);
  cursor: pointer;
  text-align: left;
  transition: background 0.15s, color 0.15s;
}
.item:hover {
  background: var(--surface-2);
  color: var(--text);
  text-decoration: none;
}
.item.router-link-active {
  background: var(--accent-soft);
  color: var(--accent);
}
.sair:hover {
  color: var(--danger);
}

.rodape {
  margin-top: auto;
  display: flex;
  flex-direction: column;
  gap: 0.8rem;
}
.usuario {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.75rem;
  border-radius: var(--radius-sm);
  background: var(--surface-2);
  min-width: 0;
}
.avatar {
  flex: none;
  display: grid;
  place-items: center;
  width: 38px;
  height: 38px;
  border-radius: 50%;
  background: var(--gradient);
  color: #fff;
  font-weight: 800;
}
.dados {
  display: flex;
  flex-direction: column;
  min-width: 0;
}
.dados strong,
.dados small {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.dados small {
  color: var(--muted);
}
.acoes {
  display: flex;
  flex-direction: column;
  gap: 0.2rem;
}

/* Celular: o menu lateral vira uma barra de abas na parte de baixo da tela */
@media (max-width: 860px) {
  .menu {
    inset: auto 0 0 0;
    width: 100%;
    flex-direction: row;
    justify-content: space-around;
    gap: 0;
    padding: 0.4rem 0.5rem calc(0.4rem + env(safe-area-inset-bottom));
    border-right: 0;
    border-top: 1px solid var(--border);
    box-shadow: 0 -8px 24px rgba(0, 0, 0, 0.08);
  }
  .logo,
  .usuario {
    display: none;
  }
  .links,
  .rodape {
    flex: 1;
    flex-direction: row;
    gap: 0;
    margin-top: 0;
  }
  .acoes {
    flex: 1;
    flex-direction: row;
    gap: 0;
  }
  .item {
    flex: 1;
    flex-direction: column;
    justify-content: center;
    gap: 0.15rem;
    width: auto;
    padding: 0.5rem 0.25rem;
    font-size: 0.72rem;
    text-align: center;
  }
}
</style>
