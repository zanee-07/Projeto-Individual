# PvP Tracker

Site pessoal para acompanhar partidas de PvP no Minecraft. A dona registra cada partida (modo, resultado, abates e mortes) e o site mostra os indicadores: taxa de vitória, K/D, nível atual e a evolução ao longo do tempo.

Projeto individual da disciplina de Tecnologia da Informação (TI), com apoio de Pesquisa e Inovação, da turma 1ADSA.

---

## Funcionalidades

- **Página inicial:** apresentação, modos de jogo (Swords, Axe, UHC e SMP), clipes, níveis (do carvão à netherite), galeria e treino de W-tap.
- **Cadastro e login:** validações de nome, e-mail, senha e CPF, tanto no navegador quanto no servidor. O cadastro exige um código de amigo, que só a dona cria.
- **Dashboard (somente a dona):**
  - taxa de vitória no período (com a meta de 60%);
  - K/D no período (abates divididos por mortes);
  - nível atual e quantas vitórias faltam para o próximo;
  - radar de vitórias por modo, ou gráfico de vitórias e derrotas quando um modo é escolhido;
  - gráfico de K/D geral por período, com a linha de referência em 1,0 (empate).
- **Registro de partida (somente a dona):** modo, resultado, abates e mortes. Quem não é a dona recebe 403 do servidor e não vê o botão.

Os períodos disponíveis são 7 dias, 30 dias, último ano e todo o histórico. Em períodos acima de 60 dias, os gráficos mostram um ponto por mês.

---

## Tecnologias

- **Front-end:** HTML, CSS e JavaScript puro, com Chart.js 4.4.1 (carregado do cdnjs) para os gráficos.
- **Back-end:** Node.js com Express, e a biblioteca mysql2.
- **Banco de dados:** MySQL 8.

---

## Estrutura do projeto

```
app.js                    servidor Express (lê o .env e monta as rotas)
src/
  routes/                 rotas (index, usuarios, partidas, dashboard)
  controllers/            validações e regras de cada rota
  models/                 consultas SQL (sempre com ? para os valores)
  database/
    config.js             conexão com o MySQL
    script-tabelas-v2.sql estrutura do banco (7 tabelas)
    dados-teste-e-consultas.sql  dados de teste e consultas de conferência
    inserts-partidas-variadas.sql  partidas extras de teste (ids 13 a 60)
    migracao-abates-mortes-em-partida.sql  migração para bancos criados antes
public/
  index.html              página inicial
  login.html, cadastro.html
  dashboard/
    dashboard.html        dashboard da dona
    registrar-partida.html  registro de partida (dona)
  treino-wtap-basico.html página de treino
  css/pvp.css             estilo do site
  js/sessao.js            controle de sessão no navegador
  assets/                 imagens, GIFs, ícones, vídeos e modos
```

---

## Banco de dados

O banco tem 7 tabelas:

| Tabela | Para que serve |
|---|---|
| `usuario` | pessoas cadastradas (nome e CPF) |
| `login` | e-mail e senha de quem entra no site (opcional) |
| `codigo_amigo` | códigos para cadastro, cada um usado por uma pessoa |
| `modo` | Swords, Axe, UHC e SMP |
| `nivel` | níveis e quantas vitórias cada um exige |
| `partida` | cada partida da dona, com modo, resultado, abates e mortes |
| `participacao` | quem jogou cada partida, e de que lado (aliado ou inimigo) |

Os abates e as mortes ficam em `partida`, porque são só da dona.

### Como criar o banco

1. No MySQL, rode `src/database/script-tabelas-v2.sql`. Ele cria o banco `pvptracker` e as tabelas, e insere os modos e os níveis.
2. Para ter dados de teste, rode `src/database/dados-teste-e-consultas.sql` (cria usuários, partidas 1 a 12 e participações) e depois `src/database/inserts-partidas-variadas.sql` (partidas 13 a 60).
3. Se você já tinha o banco criado com a versão anterior (com abates e mortes em `participacao`), rode `src/database/migracao-abates-mortes-em-partida.sql` uma única vez, depois de fazer um backup.

---

## Rotas da API

| Método | Rota | Função |
|---|---|---|
| POST | `/usuarios/cadastrar` | cadastra um usuário (exige código de amigo) |
| POST | `/usuarios/autenticar` | faz login e devolve id, nome, e-mail e se é a dona |
| POST | `/partidas` | registra uma partida (somente a dona; outros recebem 403) |
| GET | `/dashboard-dados?dias=30&modo=0` | devolve os indicadores do período e do modo |

`dias` aceita 7, 30, 365 ou 0 (todo o histórico). `modo` aceita 0 (todos), 1 (Swords), 2 (Axe), 3 (UHC) ou 4 (SMP).

---

## Autora

Zanee Lopes Pereira, aluna de Análise e Desenvolvimento de Sistemas (ADS), turma 1ADSA, SPTech.
