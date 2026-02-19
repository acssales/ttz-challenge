# README

## Importar o log via terminal

Coloque o arquivo de log em ./tmp, e execute

`bin/rails "logs:import[./tmp/game_log_large.txt]"`

## Detalhes do projeto

* Ruby version - 3.4.8

* Rails version - 8.1.2

* System dependencies

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

---

## **Tarefas obrigatórias**

1. **Processamento e persistência**

- [x] Ler o arquivo de log e extrair campos relevantes.
- [x] Normalizar dados (datas, números, strings).
- [x] Armazenar em banco relacional ou NoSQL.

2. **API mínima**

- [x] `GET /players` → lista de jogadores com dados básicos.
- [x] `GET /players/:id/stats` → estatísticas de um jogador (pontuação, mortes, itens coletados, quests concluídas).
- [x] `GET /leaderboard` → ranking de jogadores por pontuação.
- [x] `GET /events?limit=50` → últimos eventos.
- [x] `GET /items/top` → itens mais coletados.

---

### **Desafio extra (opcional)**

[x] Endpoint `/dashboard` com:
  [x] Total de jogadores ativos no intervalo.
  [x] Pontuação total acumulada.
  [x] Itens mais coletados.
  [x] Jogadores com mais mortes.
  [x] Chefes derrotados.
[] Atualização contínua: permitir adicionar novos logs sem duplicar dados.
[] Autenticação simples (token via header).
[] Documentação (Swagger ou README).
[x] Testes automatizados

[x] Uso do ambiente .env
