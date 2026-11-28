# Decisões iniciais

Estes quatro pontos valem para o PDF e para o script. Se algum mudar, atualize este arquivo e avise o grupo.

## 1. Tema

**Opção C: Sistema de Gestão Acadêmica "EducaTech"**, com 6 tabelas:

| Tabela | O que guarda |
|---|---|
| `professor` | Docentes da instituição |
| `disciplina` | Disciplinas do currículo (com carga horária) |
| `turma` | Oferta de uma disciplina, por um professor, em um semestre |
| `aluno` | Estudantes |
| `matricula` | Associação aluno ↔ turma (resolve o N:N), com frequência e status |
| `avaliacao` | Notas de cada matrícula |

Cardinalidades previstas (Carlos confirma no DER):

- `disciplina` 1:N `turma`
- `professor` 1:N `turma`
- `aluno` N:N `turma`, resolvido pela tabela associativa `matricula`
- `matricula` 1:N `avaliacao`

## 2. SGBD alvo

**SQLite3** (proposta, pendente de confirmação com o professor).

Motivo: roda sem servidor e sem instalação pesada, então qualquer um do grupo testa o script do zero em segundos (`sqlite3 educatech.db < sql/educatech.sql`). Ele suporta PK, FK, NOT NULL, UNIQUE e CHECK, que é tudo o que a rubrica pede.

Cuidados no SQLite:

- O script deve começar com `PRAGMA foreign_keys = ON;`, senão as FKs não são verificadas.
- Tipos usados: `INTEGER`, `TEXT`, `REAL` (para nota e frequência) e `TEXT` no formato `AAAA-MM-DD` para datas.
- PK numérica: `INTEGER PRIMARY KEY` (auto-incremento implícito).

> Pergunta para o professor: basta entregar em um motor, ou precisa ser em MSSQL, Oracle **e** SQLite3? Se ele exigir outro motor, só o DDL (tipos) muda; DML e DQL ficam quase iguais.

## 3. Padrão de nomes

**snake_case, minúsculo, sem acento**, igual no script e no PDF.

- Tabelas no singular: `professor`, `disciplina`, `turma`, `aluno`, `matricula`, `avaliacao`.
- PK: `id_<tabela>` (ex.: `id_professor`, `id_turma`).
- FK com o **mesmo nome** da PK referenciada (ex.: `turma.id_professor` → `professor.id_professor`).
- Colunas citadas no enunciado/divisão que devem existir com este nome exato: `ra` (aluno), `matricula_docente` (professor), `cpf`, `nota_obtida` (avaliacao), `frequencia` (matricula), `carga_horaria` (disciplina), `semestre` (turma), `status` (matricula).
- Constraints nomeadas: `pk_<tabela>`, `fk_<tabela>_<referenciada>`, `uq_<tabela>_<coluna>`, `ck_<tabela>_<coluna>`.

## 4. Semestre corrente

**`2026.2`**, guardado como texto (`'2026.2'`) na coluna `turma.semestre`.

- "Semestre letivo corrente" e "turmas ativas" = turmas com `semestre = '2026.2'`.
- O DML deve ter turmas de `2026.2` e pelo menos um semestre anterior (ex.: `2026.1`), para as consultas terem o que filtrar.

## Regras de negócio que todos usam

| Regra | Valor |
|---|---|
| Nota | entre 0 e 10 |
| Frequência | entre 0 e 100 (%) |
| Aprovado | média ≥ 7,0 **e** frequência ≥ 75 |
| Reprovado por nota | média < 7,0 |
| Reprovado por frequência | frequência < 75 |
| Valores de `matricula.status` | `'cursando'`, `'aprovado'`, `'reprovado'`, `'trancado'` |

## Próximo passo

Carlos: DER e esquema lógico em `modelagem/`, usando os nomes acima. Assim que o esquema estiver no repositório, Bento começa o DDL.
