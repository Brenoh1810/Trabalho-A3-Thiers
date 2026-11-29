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

Cardinalidades previstas (confirmadas no DER):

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
- Colunas = os atributos do enunciado ([enunciado-a3.pdf](enunciado-a3.pdf), Opção C) convertidos de PascalCase para snake_case: `IdProfessor` → `id_professor`, `MatriculaDocente` → `matricula_docente`, `PercentualFrequencia` → `percentual_frequencia`, `SemestreLetivo` → `semestre_letivo` etc. A lista completa está em [modelagem/esquema-logico.md](../modelagem/esquema-logico.md).
- FK com o **mesmo nome** da PK referenciada (ex.: `turma.id_professor` → `professor.id_professor`).
- Constraints nomeadas: `pk_<tabela>`, `fk_<tabela>_<referenciada>`, `uq_<tabela>_<coluna>`, `ck_<tabela>_<coluna>`.

## 4. Semestre corrente

**`2026.2`**, guardado como texto (`'2026.2'`) na coluna `turma.semestre_letivo`.

- "Semestre letivo corrente" e "turmas ativas" = turmas com `semestre_letivo = '2026.2'`.
- O DML deve ter turmas de `2026.2` e pelo menos um semestre anterior (ex.: `2026.1`), para as consultas terem o que filtrar.

## Regras de negócio que todos usam

| Regra | Valor |
|---|---|
| `nota_obtida` | entre 0 e 10 |
| `percentual_frequencia` | entre 0 e 100 |
| Média do aluno na turma | `AVG(nota_obtida)` das avaliações daquela matrícula |
| Aprovado | média ≥ 7,0 **e** frequência ≥ 75 |
| Reprovado por nota | média < 7,0 |
| Reprovado por frequência | frequência < 75 |

Os domínios fechados (`status_matricula`, `turno`, `titulacao`, `tipo_avaliacao`) estão no esquema lógico.

## Próximo passo

O esquema lógico está pronto em [modelagem/esquema-logico.md](../modelagem/esquema-logico.md). Bento já pode começar o DDL.
