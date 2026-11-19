<script setup>
import { reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AuthShell from '../components/AuthShell.vue'
import SenhaInput from '../components/SenhaInput.vue'
import { login } from '../stores/auth'
import { mensagemDeErro } from '../services/erros'

const route = useRoute()
const router = useRouter()

const form = reactive({ identificador: '', senha: '' })
const erros = reactive({ identificador: '', senha: '' })
const erroGeral = ref('')
const carregando = ref(false)

const aviso =
  route.query.cadastro === 'ok'
    ? 'Conta criada com sucesso! Entre com seus dados.'
    : route.query.sessao === 'expirada'
      ? 'Sua sessão expirou. Entre novamente.'
      : ''

function validar() {
  erros.identificador = form.identificador.trim() ? '' : 'Informe seu usuário ou e-mail.'
  erros.senha = form.senha ? '' : 'Informe sua senha.'
  return !erros.identificador && !erros.senha
}

async function entrar() {
  erroGeral.value = ''
  if (!validar()) return

  carregando.value = true
  try {
    await login(form.identificador, form.senha)
    const destino = route.query.redirect
    router.push(typeof destino === 'string' && destino.startsWith('/') ? destino : '/filmes')
  } catch (erro) {
    erroGeral.value = mensagemDeErro(erro, 'Não foi possível entrar.')
  } finally {
    carregando.value = false
  }
}
</script>

<template>
  <AuthShell titulo="Bem-vindo de volta" subtitulo="Entre para ver o catálogo e acessar seus favoritos.">
    <p v-if="aviso" class="alerta alerta-sucesso" role="status">{{ aviso }}</p>
    <p v-if="erroGeral" class="alerta alerta-erro" role="alert">{{ erroGeral }}</p>

    <form novalidate @submit.prevent="entrar">
      <div class="campo" :class="{ 'com-erro': erros.identificador }">
        <label for="identificador">Usuário ou e-mail</label>
        <input id="identificador" v-model="form.identificador" type="text" autocomplete="username" />
        <p v-if="erros.identificador" class="msg-erro">{{ erros.identificador }}</p>
      </div>

      <div class="campo" :class="{ 'com-erro': erros.senha }">
        <label for="senha">Senha</label>
        <SenhaInput id="senha" v-model="form.senha" autocomplete="current-password" />
        <p v-if="erros.senha" class="msg-erro">{{ erros.senha }}</p>
      </div>

      <button class="btn btn-primario btn-bloco" type="submit" :disabled="carregando">
        {{ carregando ? 'Entrando…' : 'Entrar' }}
      </button>
    </form>

    <template #rodape>
      Ainda não tem conta? <RouterLink to="/cadastro">Cadastre-se</RouterLink>
    </template>
  </AuthShell>
</template>
