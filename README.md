# Teste Técnico para Desenvolvedor Backend na TTZ.

## Criar o banco de dados

Para maior simplicidade e facilidade de reprodução, utilizei uma imagem docker ao invés de uma instalação local.

Para subir o banco, vá ao diretório raiz e execute

`docker compose up -d`

Em poucos segundos a instância estará disponível.
Para saber mais sobre o banco de dados, veja 
- [Banco de dados](docs/banco-de-dados.md)

## Importar o log via terminal

O banco de dados criado estará inicialmente vazio. Para carregar o log,
coloque o arquivo de log em ./tmp, e execute

`bin/rails "logs:import[./tmp/game_log_large.txt]"`

`bin/rails db:mongoid:create_indexes`


## Como utilizar testes automatizados

Para executar todos os testes, simplesmente use

`bin/rails test`

Os testes utilizaram o Minitest, padrão das versões mais modernas do Rails, e não o RSpec, mais utilizado anteriormente.

## Detalhes do projeto

| Tech  | versão |
|-------|--------|
| Ruby  | 3.4.8  |
| Rails | 8.1.2  |
| Mongo | 8.2.5  |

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

- [x] Endpoint `/dashboard` com: [^1]
  - [x] Total de jogadores ativos no intervalo.
  - [x] Pontuação total acumulada.
  - [x] Itens mais coletados.
  - [x] Jogadores com mais mortes.
  - [x] Chefes derrotados.
- [ ] Atualização contínua: permitir adicionar novos logs sem duplicar dados.
- [ ] Autenticação simples (token via header).
- [ ] Documentação (Swagger ou README).
- [x] Testes automatizados
- [x] Uso do ambiente .env

[^1] Para o /dashboard, pode ser passada uma data como no exemplo:
http://localhost:3000/dashboard?start_date=2025-08-04&end_date=2025-08-31
Por padrão ele exibe dados das últimas 24h (que não tem eventos relevantes nesse log...)