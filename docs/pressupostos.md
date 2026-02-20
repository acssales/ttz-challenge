## Pressupostos

1- Toda linha do log inicia com o padrao data, hora, origem
2- "origem" é um subsistema do jogo que gerou o log (ex: CHAT, COMBAT, etc.)
3- Cada subsistema tem um ou mais eventos que podem desencadear o log (MESSAGE, QUEST_START, etc)
4- Dependendo do subsistema e evento exato, um conjunto de dados adicionais aparece em formato chave-valor
5- Não há linhas defeituosas nem repetidas no log