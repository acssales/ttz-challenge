## Banco de dados

Escolhi para este projeto utilizar o MongoDB.

Não foi fornecido junto ao log uma definição rígida dos campos possíveis em cada cenário,
o que me levou a acreditar que utilizar um sgbd tradicional (como o Postgres) não seria adequado.
Em primeiro lugar, seria preciso verificar cada entrada do log para identificar todos os possíveis cenários para traduzí-los em tabelas e relacionamentos. Além disso, caso o jogo sofra alterações,
ou um cenário raro apareça no log futuramente, seria trabalhoso fazer as alterações necessárias para refletir o novo cenário.

Seria possível utilizar um BD tradicional, mas não é o mais indicado ou natural para este cenário específico.

Entre os bancos NoSQL, avaliei três opções: HBase, Cassandra e Mongo.

HBase e Cassandra pareciam ter boa performance para o cenário, mas se mostraram soluções mais complexas. No caso do HBase, ainda encontrei como dificuldade pouco uso junto com o Rails (pouca documentação e tutoriais voltados à combinação dos dois especificamente), e as gems utilizadas para integrar os dois projetos não recebem atualizações há vários anos, indicando possivelmente problemas de compatibilidade nas versões mais novas do rails/hbase. Portanto, um risco para o projeto que eu não gostaria de ter.

O MongoDB se destacou justamente por apresentar uma solução de meio termo entre esses extremos.
Mais flexível do que bancos relacionais, com boa performance e simples de implementar. Além disso,
A integração entre Mongo e Rails já é consolidada há vários anos, sendo uma escolha segura para este caso de uso.

Para evitar conflitos com outros bancos de dados do meu ambiente de desenvolvimento, e também para facilitar operações de criar, deletar, replicar ou desativar temporariamente um banco de dados, tenho preferido utilizar uma imagem docker (via docker compose) para servir o BD. A especificação utilizada está em `compose.yml`, e as credenciais estão no .env (ver .env.example).
