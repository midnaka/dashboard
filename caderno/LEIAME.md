# Caderno de Especificações (site da equipe)

Este site faz o mesmo que o artefato do Caderno de Especificações, com três mudanças:

- **Um caderno por obra.** A tela inicial lista todas as obras. Nela você cria, abre, duplica e exclui cadernos.
- **A equipe edita junto.** Quem estiver com o mesmo caderno aberto vê as alterações dos outros na hora, e tudo é salvo sozinho.
- **Só entra quem tem e-mail do escritório.** O login é feito com a conta Google.

O botão **Baixar Excel** gera a mesma planilha que o artefato gerava.

## Arquivos

| Arquivo | Para que serve |
|---|---|
| `index.html` | O site em si. Não precisa mexer. |
| `config.js` | **O único arquivo que você edita**: liga o site ao seu Firebase e define o domínio de e-mail. |
| `firestore.rules` | Regras de segurança que você cola no Firebase (passo 4). |

---

## Como colocar no ar (uma vez só, cerca de 20 minutos)

O Firebase é o serviço do Google que guarda os dados e cuida do login. Para uma equipe pequena ele é gratuito.

### 1. Criar o projeto no Firebase
1. Acesse <https://console.firebase.google.com> com uma conta Google do escritório.
2. Clique em **Criar um projeto** (ou "Adicionar projeto"). Dê um nome, por exemplo `caderno-olimpo`.
3. O Google Analytics não é necessário: pode desativar. Conclua.

### 2. Ativar o login com Google
1. No menu da esquerda: **Criação > Authentication > Vamos começar**.
2. Na aba **Método de login**, escolha **Google**, ative a chave, informe um e-mail de suporte e salve.

### 3. Criar o banco de dados
1. No menu: **Criação > Firestore Database > Criar banco de dados**.
2. Local: escolha `southamerica-east1 (São Paulo)`.
3. Escolha **Iniciar no modo de produção** e conclua.

### 4. Colar as regras de segurança
1. Ainda em Firestore Database, abra a aba **Regras**.
2. Apague o que estiver lá e cole todo o conteúdo do arquivo `firestore.rules`.
3. Na linha com `seudominio[.]com[.]br`, troque pelo domínio do escritório. **Mantenha os colchetes em volta de cada ponto.** Exemplo: `olimpo.com.br` vira `olimpo[.]com[.]br`.
4. Clique em **Publicar**.

Essas regras impedem que qualquer pessoa de fora do escritório leia ou altere os dados, mesmo que descubra o endereço do site.

### 5. Pegar a configuração e colar no `config.js`
1. Clique na engrenagem ao lado de "Visão geral do projeto" > **Configurações do projeto**.
2. Em **Seus apps**, clique no ícone **`</>`** (Web). Dê um apelido (ex.: `site`) e registre. Não marque o Firebase Hosting.
3. O Firebase mostra um bloco `const firebaseConfig = { apiKey: "...", authDomain: "...", ... }`.
4. Abra o `config.js` e substitua cada `"COLE_AQUI"` pelo valor correspondente desse bloco.
5. No mesmo arquivo, troque `seudominio.com.br` pelo domínio do escritório (sem o @ e **sem** colchetes).

> Esses valores do Firebase não são senhas: o Google projetou para que fiquem visíveis no site. Quem protege os dados são as regras do passo 4.

### 6. Publicar o site (GitHub Pages)
O repositório `midnaka/dashboard` é público, então o GitHub hospeda o site de graça. Antes, a pasta `caderno` precisa estar na branch `main` (aceite o pull request com estas mudanças).
1. No GitHub, abra o repositório > **Settings > Pages**.
2. Em **Source**, escolha **Deploy from a branch**, a branch `main` e a pasta `/ (root)`. Salve.
3. Depois de 1 ou 2 minutos, o site fica em `https://midnaka.github.io/dashboard/caderno/`.

> Atenção: como o repositório é público, qualquer pessoa pode ver o **código** do site, mas não os **dados** das obras, que ficam no Firebase, protegidos pelo login.

### 7. Autorizar o endereço do site no Firebase
1. No Firebase: **Authentication > Configurações > Domínios autorizados > Adicionar domínio**.
2. Adicione `midnaka.github.io`.

Pronto. Abra o endereço, clique em **Entrar com Google** e crie o primeiro caderno.

---

## Dúvidas comuns

**"A conta ... não é do escritório"**: a pessoa entrou com um Gmail pessoal. Clique em Entrar de novo e escolha a conta do escritório.

**"Sem permissão para salvar"**: as regras do passo 4 estão com o domínio errado, ou o domínio do `config.js` é diferente do das regras.

**O login abre e fecha sem entrar**: falta o passo 7 (domínio autorizado).

**Os dados que estavam no artefato aparecem aqui?** Não. O site começa vazio.

**Quanto custa?** O plano gratuito do Firebase (Spark) aguenta com folga uma equipe de escritório. Se um dia passar do limite, o site para de salvar até o dia seguinte; não há cobrança sem você cadastrar um cartão.
