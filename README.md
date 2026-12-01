# Trabalho A3 — Banco de Dados · EducaTech

UNA · Prof. Thiérs Hofman / Gustavo Fernandes

Enunciado original: [docs/enunciado-a3.pdf](docs/enunciado-a3.pdf) · Divisão de tarefas: [docs/divisao-de-tarefas.pdf](docs/divisao-de-tarefas.pdf)

Sistema de Gestão Acadêmica **EducaTech** (Opção C), com 6 tabelas:
`professor`, `disciplina`, `turma`, `aluno`, `matricula` e `avaliacao`.

## Entregáveis

| Entregável | Conteúdo | Rubrica (peso) |
|---|---|---|
| PDF de modelagem | DER, esquema lógico, memorial de normalização (1FN, 2FN, 3FN) | Modelagem conceitual e lógica (25%) |
| Script `.sql` | DDL com PK, FK, NOT NULL, UNIQUE e CHECK | Integridade de esquema (25%) |
| Script `.sql` | DML com 5 a 10 registros por entidade | Carga de dados (15%) |
| Script `.sql` | 6 consultas analíticas comentadas | Consultas analíticas (25%) |
| Script `.sql` | Cabeçalho formal, comentários, snake_case | Organização e documentação (10%) |

## Decisões iniciais

Fechadas em [docs/decisoes-iniciais.md](docs/decisoes-iniciais.md). **Leia antes de começar a sua parte**: todo o resto depende delas.

## Estrutura do repositório

```
modelagem/        DER, esquema lógico e PDF final            (Breno)
docs/             enunciado, divisão de tarefas, decisões iniciais, normalização
sql/01_ddl.sql    CREATE TABLE das 6 tabelas                 (Bento)
sql/02_dml.sql    INSERTs de 5 a 10 registros por tabela     (Carlos)
sql/03_dql.sql    6 consultas analíticas comentadas          (Gabriel)
sql/educatech.sql script único final (DDL + DML + DQL), SQLite3  (Bento, na integração)
sql/educatech_mssql.sql  ARQUIVO DE ENTREGA: mesma coisa para SQL Server 2016+, com PRINT
                         da pergunta de cada consulta e, comentados no final, views,
                         procedures, roteiro e testes (descomentar na apresentacao)
sql/apresentacao_sqlite.sql  extras para apresentar: 4 views (rodar depois do script)
sql/apresentacao_mssql.sql   extras para apresentar: 4 views e 4 procedures (SQL Server)
sql/testes_sqlite.sql        testes automatizados (41): estrutura, dados, restricoes, FKs e consultas
sql/testes_mssql.sql         testes automatizados (46): os mesmos + views e procedures (SQL Server)
```

## Divisão e ordem de trabalho

| Pessoa | Responsabilidade | Depende de |
|---|---|---|
| Breno | DER, esquema relacional (PK/FK), montagem do PDF final | Decisões iniciais |
| Bento | DDL e junção final do `.sql` | Esquema lógico (Breno) |
| Carlos | DML e memorial de normalização | Esquema lógico e DDL |
| Gabriel | 6 consultas (DQL), cabeçalho formal, revisão de snake_case | Esquema lógico; testes dependem de DDL e DML |

Breno entrega primeiro, porque o esquema lógico alimenta o DDL, o DML e as consultas.

## Como contribuir

1. `git pull` antes de começar.
2. Mexa só nos arquivos da sua parte, para evitar conflito.
3. Commits pequenos, com mensagem dizendo o que mudou (ex.: `ddl: cria tabela turma`).
4. `git push` ao terminar cada pedaço.

## Checklist de integração final

- [x] Bento junta DDL, DML e DQL em `sql/educatech.sql`
- [x] Rodar o script do zero em banco vazio, sem nenhum erro (SQLite e SQL Server 2022, incluindo views e procedures)
- [ ] Nomes de tabelas e colunas do PDF iguais aos do script
- [x] As 6 consultas retornam resultados coerentes com os dados inseridos (conferido pelos arquivos de testes)
- [ ] Cabeçalho formal, comentários nas consultas e snake_case em tudo
- [ ] Breno fecha o PDF (DER, esquema lógico, normalização)
- [ ] Todos revisam os dois arquivos antes de entregar
