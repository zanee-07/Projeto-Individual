# Descrições para o quadro "Projeto Individual" (Trello)

Cole cada bloco na descrição do cartão indicado. Revise antes: os textos foram escritos com base no projeto (PvP Tracker) e nas descrições que já existem no quadro.

---

## Índice (épicos)

### Infraestrutura e Banco de Dados

### 🎯 Objetivo

Garantir que o banco MySQL do PvP Tracker esteja modelado, criado e disponível na VM Linux, com a aplicação conectando corretamente.

### 📌 Escopo do Épico

- Modelagem das tabelas e relacionamentos (1:1, 1:n e n:n).
- Criação do banco e das tabelas na VM.
- Conexão da aplicação Node.js com o banco.

### ✅ Critério de conclusão

Todas as tabelas existem na VM, as consultas da aplicação funcionam e os cartões ligados ao épico estão em "Concluído".

---

### Desenvolvimento Frontend

### 🎯 Objetivo

Construir as telas do PvP Tracker em HTML e CSS: página inicial, cadastro, login e dashboard.

### 📌 Escopo do Épico

- Página inicial institucional.
- Telas de cadastro e login, com validação dos campos.
- Dashboard com o registro de partidas.

### ✅ Critério de conclusão

As telas funcionam em computador e celular e os cartões ligados ao épico estão em "Concluído".

---

### Backend e Lógicas

### 🎯 Objetivo

Implementar as rotas e regras de negócio do PvP Tracker em Node.js e Express, conectadas ao banco MySQL.

### 📌 Escopo do Épico

- Cadastro de usuário com código de amigo de uso único.
- Login com e-mail e senha.
- Registro de partidas, com resultado, abates e mortes.

### ✅ Critério de conclusão

As rotas respondem corretamente, as validações retornam mensagens claras e as regras de negócio estão no banco e na aplicação.

---

### Dashboard e Indicadores

### 🎯 Objetivo

Mostrar ao usuário os indicadores de PvP: vitórias, derrotas, K/D, taxa de vitória e nível atual.

### 📌 Escopo do Épico

- Cálculo de K/D e taxa de vitória a partir das partidas.
- Gráfico de vitórias por modo (Swords, Axe, UHC e SMP).
- Progresso de nível (Carvão até Netherite).

### ✅ Critério de conclusão

Os indicadores são calculados a partir dos dados do banco, e não de valores fixos.

---

### Entregáveis finais

### 🎯 Objetivo

Reunir tudo o que precisa ser entregue no projeto individual: código, banco, documentação e apresentação.

### 📌 Escopo do Épico

- Código da aplicação no GitHub.
- Script SQL de criação do banco.
- Documentação e slides da apresentação.

### ✅ Critério de conclusão

Todos os itens estão publicados e revisados, e os cartões ligados ao épico estão em "Concluído".

---

## BackLog Geral

### Documentação do Projeto

### 🎯 Objetivo

Documentar o PvP Tracker: problema, solução, tecnologias e instruções de instalação.

### 📌 Escopo da Atividade

- Descrição do problema e da solução.
- Tecnologias utilizadas e arquitetura (HTML, CSS, Node.js, Express e MySQL).
- Instruções de instalação e execução.

### ✅ Critério de conclusão

O documento está revisado e publicado junto ao repositório.

---

### Diagrama Lógico das Tabelas

### 🎯 Objetivo

Representar graficamente as tabelas do banco e seus relacionamentos.

### 📌 Escopo da Atividade

- Tabelas: usuario, login, codigo_amigo, modo, nivel, partida e participacao.
- Relacionamentos: login 1:1 com usuario (fraca), codigo_amigo 1:1 com usuario, partida 1:n com modo, e participacao como n:n entre usuario e partida.
- Chaves primárias e estrangeiras.

### ✅ Critério de conclusão

O diagrama reflete exatamente o script SQL final.

---

### Comandos SQL

### 🎯 Objetivo

Reunir o script de criação do banco e os comandos de dados iniciais.

### 📌 Escopo da Atividade

- CREATE DATABASE e CREATE TABLE, com chaves e restrições.
- INSERT dos modos e dos níveis.
- Consultas de conferência.

### ✅ Critério de conclusão

O script roda do início ao fim em um banco limpo.

---

### Inserção do banco de dados na VM

### 🎯 Objetivo

Criar o banco pvptracker na VM Linux e deixar a aplicação conectada a ele.

### 📌 Escopo da Atividade

- Instalação ou acesso ao MySQL na VM.
- Execução do script SQL na VM.
- Configuração das variáveis de conexão no arquivo de ambiente.

### ✅ Critério de conclusão

A aplicação consegue ler e gravar no banco da VM.

---

### Site - Dashboard

### 🎯 Objetivo

Construir a dashboard do usuário com os indicadores de PvP e o formulário de registro de partida.

### 📌 Escopo da Atividade

- Visão geral com vitórias, derrotas, K/D e taxa de vitória.
- Formulário de registro de partida: modo, resultado, abates e mortes.
- Gráfico de vitórias por modo.

### ✅ Critério de conclusão

A partida registrada aparece no banco e nos indicadores da dashboard.

---

### Roteiro Socioemocional

### 🎯 Objetivo

Preparar o roteiro da parte socioemocional da entrega, relacionando a experiência do projeto com as competências trabalhadas.

### 📌 Escopo da Atividade

- Relato das dificuldades e das decisões tomadas durante o projeto.
- Relação entre o projeto e as competências socioemocionais da disciplina.

### ✅ Critério de conclusão

O roteiro está pronto para ser apresentado.

---

### Slides

### 🎯 Objetivo

Montar a apresentação final do PvP Tracker.

### 📌 Escopo da Atividade

- Problema, solução e público.
- Telas principais e modelo do banco.
- Resultados e próximos passos.

### ✅ Critério de conclusão

A apresentação está revisada e pronta para a data de entrega.

---

## BackLog Sprint

### Site - Cadastro

### 🎯 Objetivo

Construir a tela de cadastro com validação dos campos e uso de código de amigo.

### 📌 Escopo da Atividade

- Campos: nome, e-mail, senha, CPF e código de amigo.
- Validações: e-mail com @ e domínio, senha forte e CPF válido.
- Envio ao servidor e mensagem de erro ou sucesso.

### ✅ Critério de conclusão

Um cadastro válido com código de amigo não usado é gravado no banco, e o código fica marcado como usado.

---

### Site - Login

### 🎯 Objetivo

Construir a tela de login que dá acesso à dashboard.

### 📌 Escopo da Atividade

- Campos de e-mail e senha, com validação do formato do e-mail.
- Consulta ao banco pela tabela login.
- Redirecionamento para a dashboard após o login.

### ✅ Critério de conclusão

Um usuário cadastrado entra na dashboard, e um e-mail ou senha incorretos mostram mensagem de erro.
