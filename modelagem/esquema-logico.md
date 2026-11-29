# Esquema lógico — EducaTech

Esquema relacional das 6 tabelas, já com os tipos do **SQLite3** (matriz de portabilidade da seção 4 do [enunciado](../docs/enunciado-a3.pdf)). É a fonte para o DDL (Bento), o DML (Carlos) e as consultas (Gabriel): use exatamente estes nomes.

Nos quadros por tabela: <u>sublinhado</u> = PK, *itálico* = FK.

```
professor  (id_professor, matricula_docente, nome, titulacao, email, telefone)
disciplina (id_disciplina, codigo_disciplina, nome_disciplina, carga_horaria, ementa)
turma      (id_turma, id_disciplina → disciplina, id_professor → professor, semestre_letivo, turno, sala)
aluno      (id_aluno, ra, nome, cpf, email, data_ingresso)
matricula  (id_matricula, id_aluno → aluno, id_turma → turma, data_matricula, percentual_frequencia, status_matricula)
avaliacao  (id_avaliacao, id_matricula → matricula, tipo_avaliacao, nota_obtida, data_lancamento)
```

Ordem de criação e de carga (respeita as FKs): `professor`, `disciplina`, `aluno`, `turma`, `matricula`, `avaliacao`.

Convenções do SQLite usadas em todas as tabelas:
- PK: `INTEGER PRIMARY KEY AUTOINCREMENT`.
- Datas: `TEXT` no formato `AAAA-MM-DD` (ex.: `'2026-08-03'`), que ordena e compara certo.
- O script começa com `PRAGMA foreign_keys = ON;`.

---

## professor

| Coluna | Tipo | Restrições |
|---|---|---|
| <u>id_professor</u> | INTEGER | PK, AUTOINCREMENT |
| matricula_docente | TEXT | NOT NULL, UNIQUE |
| nome | TEXT | NOT NULL |
| titulacao | TEXT | NOT NULL, CHECK IN (`'Especialista'`, `'Mestre'`, `'Doutor'`) |
| email | TEXT | NOT NULL, UNIQUE |
| telefone | TEXT | — (opcional) |

## disciplina

| Coluna | Tipo | Restrições |
|---|---|---|
| <u>id_disciplina</u> | INTEGER | PK, AUTOINCREMENT |
| codigo_disciplina | TEXT | NOT NULL, UNIQUE |
| nome_disciplina | TEXT | NOT NULL |
| carga_horaria | INTEGER | NOT NULL, CHECK (`carga_horaria > 0`) — em horas |
| ementa | TEXT | — (opcional) |

## turma

| Coluna | Tipo | Restrições |
|---|---|---|
| <u>id_turma</u> | INTEGER | PK, AUTOINCREMENT |
| *id_disciplina* | INTEGER | NOT NULL, FK → `disciplina(id_disciplina)` ON DELETE RESTRICT |
| *id_professor* | INTEGER | NOT NULL, FK → `professor(id_professor)` ON DELETE RESTRICT |
| semestre_letivo | TEXT | NOT NULL, formato `AAAA.S` (ex.: `'2026.2'`) |
| turno | TEXT | NOT NULL, CHECK IN (`'Manha'`, `'Tarde'`, `'Noite'`) |
| sala | TEXT | NOT NULL |

## aluno

| Coluna | Tipo | Restrições |
|---|---|---|
| <u>id_aluno</u> | INTEGER | PK, AUTOINCREMENT |
| ra | TEXT | NOT NULL, UNIQUE |
| nome | TEXT | NOT NULL |
| cpf | TEXT | NOT NULL, UNIQUE, CHECK (`length(cpf) = 11`) — só dígitos |
| email | TEXT | NOT NULL, UNIQUE |
| data_ingresso | TEXT | NOT NULL (data) |

## matricula (associativa aluno ↔ turma)

| Coluna | Tipo | Restrições |
|---|---|---|
| <u>id_matricula</u> | INTEGER | PK, AUTOINCREMENT |
| *id_aluno* | INTEGER | NOT NULL, FK → `aluno(id_aluno)` ON DELETE RESTRICT |
| *id_turma* | INTEGER | NOT NULL, FK → `turma(id_turma)` ON DELETE RESTRICT |
| data_matricula | TEXT | NOT NULL (data) |
| percentual_frequencia | REAL | NOT NULL, CHECK (`percentual_frequencia BETWEEN 0 AND 100`) |
| status_matricula | TEXT | NOT NULL, CHECK IN (`'Cursando'`, `'Aprovado'`, `'Reprovado'`, `'Trancado'`) |

Restrição de tabela: UNIQUE (`id_aluno`, `id_turma`) — o mesmo aluno não se matricula duas vezes na mesma turma.

## avaliacao

| Coluna | Tipo | Restrições |
|---|---|---|
| <u>id_avaliacao</u> | INTEGER | PK, AUTOINCREMENT |
| *id_matricula* | INTEGER | NOT NULL, FK → `matricula(id_matricula)` ON DELETE CASCADE |
| tipo_avaliacao | TEXT | NOT NULL, CHECK IN (`'A1'`, `'A2'`, `'A3'`) |
| nota_obtida | REAL | NOT NULL, CHECK (`nota_obtida >= 0 AND nota_obtida <= 10`) |
| data_lancamento | TEXT | NOT NULL (data) |

Restrição de tabela: UNIQUE (`id_matricula`, `tipo_avaliacao`) — uma nota de cada tipo por matrícula.

---

## Regras de integridade referencial

| FK | Ao apagar o pai | Motivo |
|---|---|---|
| `turma` → `disciplina`, `professor` | RESTRICT | Não se apaga disciplina ou professor que ainda tem turma. |
| `matricula` → `aluno`, `turma` | RESTRICT | Não se perde histórico acadêmico apagando aluno ou turma. |
| `avaliacao` → `matricula` | CASCADE | Nota não existe sem matrícula: cancelar a matrícula leva as notas junto. |

## Constraints exigidas pelo enunciado (Opção C) e onde estão

| Exigência | Onde |
|---|---|
| `ra`, `matricula_docente` e `cpf` UNIQUE | `aluno.ra`, `professor.matricula_docente`, `aluno.cpf` |
| Nota entre 0 e 10 | `avaliacao.nota_obtida` |
| Frequência entre 0 e 100 | `matricula.percentual_frequencia` |
| FK turma → disciplina/professor | `turma.id_disciplina`, `turma.id_professor` |
| FK matricula → aluno/turma | `matricula.id_aluno`, `matricula.id_turma` |

Além do pedido: `email` UNIQUE, FK `avaliacao` → `matricula`, domínios de `titulacao`, `turno`, `status_matricula` e `tipo_avaliacao`, e as duas UNIQUE compostas.

## Atributos compostos e multivalorados

Nenhum atributo foi mantido composto ou multivalorado: `nome` é guardado inteiro (não há uso de partes do nome nas consultas), cada pessoa tem um `email` e um `telefone`, e as várias notas de um aluno numa turma viraram linhas da tabela `avaliacao` em vez de colunas repetidas.

## Nomes do enunciado → nomes no script

| Enunciado | Script |
|---|---|
| IdProfessor, MatriculaDocente, Nome, Titulacao, Email, Telefone | id_professor, matricula_docente, nome, titulacao, email, telefone |
| IdDisciplina, CodigoDisciplina, NomeDisciplina, CargaHoraria, Ementa | id_disciplina, codigo_disciplina, nome_disciplina, carga_horaria, ementa |
| IdTurma, IdDisciplina, IdProfessor, SemestreLetivo, Turno, Sala | id_turma, id_disciplina, id_professor, semestre_letivo, turno, sala |
| IdAluno, RA, Nome, CPF, Email, DataIngresso | id_aluno, ra, nome, cpf, email, data_ingresso |
| IdMatricula, IdAluno, IdTurma, DataMatricula, PercentualFrequencia, StatusMatricula | id_matricula, id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula |
| IdAvaliacao, IdMatricula, TipoAvaliacao, NotaObtida, DataLancamento | id_avaliacao, id_matricula, tipo_avaliacao, nota_obtida, data_lancamento |
