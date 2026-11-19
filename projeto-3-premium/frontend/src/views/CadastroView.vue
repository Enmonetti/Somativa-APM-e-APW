<script setup>
import { computed, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import AuthShell from '../components/AuthShell.vue'
import SenhaInput from '../components/SenhaInput.vue'
import { cadastrar } from '../stores/auth'
import { errosPorCampo, mensagemDeErro } from '../services/erros'

const router = useRouter()

const form = reactive({ nome: '', email: '', senha: '', confirmar_senha: '' })
const erros = reactive({ nome: '', email: '', senha: '', confirmar_senha: '' })
const erroGeral = ref('')
const sucesso = ref('')
const carregando = ref(false)

// Medidor de força da senha: 0 (vazia) a 4 (forte).
const forca = computed(() => {
  const s = form.senha
  if (!s) return 0
  let pontos = 0
  if (s.length >= 8) pontos++
  if (s.length >= 12) pontos++
  if (/[a-z]/.test(s) && /[A-Z]/.test(s)) pontos++
  if (/\d/.test(s) && /[^A-Za-z0-9]/.test(s)) pontos++
  return Math.max(pontos, 1)
})
const rotuloForca = computed(() => ['', 'Fraca', 'Razoável', 'Boa', 'Forte'][forca.value])

function validar() {
  erros.nome = form.nome.trim().length >= 2 ? '' : 'Informe seu nome.'
  erros.email = /^\S+@\S+\.\S+$/.test(form.email.trim()) ? '' : 'Informe um e-mail válido.'
  erros.senha = form.senha.length >= 8 ? '' : 'A senha deve ter pelo menos 8 caracteres.'
  erros.confirmar_senha = form.confirmar_senha === form.senha ? '' : 'As senhas não conferem.'
  return !erros.nome && !erros.email && !erros.senha && !erros.confirmar_senha
}

async function criarConta() {
  erroGeral.value = ''
  sucesso.value = ''
  if (!validar()) return

  carregando.value = true
  try {
    await cadastrar({ ...form })
    sucesso.value = 'Conta criada com sucesso! Redirecionando para o login…'
    setTimeout(() => router.push({ name: 'login', query: { cadastro: 'ok' } }), 1200)
  } catch (erro) {
    Object.assign(erros, errosPorCampo(erro))
    erroGeral.value = mensagemDeErro(erro, 'Não foi possível criar a conta.')
  } finally {
    carregando.value = false
  }
}
</script>

<template>
  <AuthShell titulo="Crie sua conta" subtitulo="Monte sua lista de filmes favoritos em segundos.">
    <p v-if="sucesso" class="alerta alerta-sucesso" role="status">{{ sucesso }}</p>
    <p v-if="erroGeral" class="alerta alerta-erro" role="alert">{{ erroGeral }}</p>

    <form novalidate @submit.prevent="criarConta">
      <div class="campo" :class="{ 'com-erro': erros.nome }">
        <label for="nome">Nome</label>
        <input id="nome" v-model="form.nome" type="text" autocomplete="name" />
        <p v-if="erros.nome" class="msg-erro">{{ erros.nome }}</p>
      </div>

      <div class="campo" :class="{ 'com-erro': erros.email }">
        <label for="email">E-mail</label>
        <input id="email" v-model="form.email" type="email" autocomplete="email" />
        <p v-if="erros.email" class="msg-erro">{{ erros.email }}</p>
      </div>

      <div class="campo" :class="{ 'com-erro': erros.senha }">
        <label for="senha">Senha</label>
        <SenhaInput id="senha" v-model="form.senha" autocomplete="new-password" />
        <div v-if="forca" class="forca" :data-nivel="forca">
          <span v-for="n in 4" :key="n" :class="{ cheio: n <= forca }"></span>
          <small>{{ rotuloForca }}</small>
        </div>
        <p v-if="erros.senha" class="msg-erro">{{ erros.senha }}</p>
      </div>

      <div class="campo" :class="{ 'com-erro': erros.confirmar_senha }">
        <label for="confirmar">Confirmar senha</label>
        <SenhaInput id="confirmar" v-model="form.confirmar_senha" autocomplete="new-password" />
        <p v-if="erros.confirmar_senha" class="msg-erro">{{ erros.confirmar_senha }}</p>
      </div>

      <button class="btn btn-primario btn-bloco" type="submit" :disabled="carregando || Boolean(sucesso)">
        {{ carregando ? 'Criando conta…' : 'Cadastrar' }}
      </button>
    </form>

    <template #rodape>
      Já tem conta? <RouterLink to="/login">Entrar</RouterLink>
    </template>
  </AuthShell>
</template>

<style scoped>
.forca {
  display: flex;
  align-items: center;
  gap: 0.3rem;
  margin-top: 0.5rem;
}
.forca span {
  flex: 1;
  height: 5px;
  border-radius: 3px;
  background: var(--border);
  transition: background 0.2s;
}
.forca span.cheio {
  background: var(--danger);
}
.forca[data-nivel='2'] span.cheio {
  background: #f59e0b;
}
.forca[data-nivel='3'] span.cheio {
  background: #84cc16;
}
.forca[data-nivel='4'] span.cheio {
  background: var(--success);
}
.forca small {
  min-width: 4.5rem;
  text-align: right;
  color: var(--muted);
  font-weight: 600;
}
</style>
