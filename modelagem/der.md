# DER — EducaTech

Modelo conceitual das 6 entidades da Opção C do [enunciado](../docs/enunciado-a3.pdf). O GitHub desenha o diagrama abaixo automaticamente.

```mermaid
erDiagram
    PROFESSOR ||--o{ TURMA : "leciona"
    DISCIPLINA ||--o{ TURMA : "é ofertada em"
    ALUNO ||--o{ MATRICULA : "faz"
    TURMA ||--o{ MATRICULA : "recebe"
    MATRICULA ||--o{ AVALIACAO : "tem"

    PROFESSOR {
        int id_professor PK
        text matricula_docente UK
        text nome
        text titulacao
        text email UK
        text telefone
    }
    DISCIPLINA {
        int id_disciplina PK
        text codigo_disciplina UK
        text nome_disciplina
        int carga_horaria
        text ementa
    }
    TURMA {
        int id_turma PK
        int id_disciplina FK
        int id_professor FK
        text semestre_letivo
        text turno
        text sala
    }
    ALUNO {
        int id_aluno PK
        text ra UK
        text nome
        text cpf UK
        text email UK
        date data_ingresso
    }
    MATRICULA {
        int id_matricula PK
        int id_aluno FK
        int id_turma FK
        date data_matricula
        real percentual_frequencia
        text status_matricula
    }
    AVALIACAO {
        int id_avaliacao PK
        int id_matricula FK
        text tipo_avaliacao
        real nota_obtida
        date data_lancamento
    }
```

## Relacionamentos e cardinalidades

| Relacionamento | Cardinalidade | Leitura |
|---|---|---|
| `professor` → `turma` | 1:N | Um professor leciona várias turmas; cada turma tem exatamente um professor. |
| `disciplina` → `turma` | 1:N | Uma disciplina é ofertada em várias turmas (semestres, turnos); cada turma é de uma disciplina. |
| `aluno` ↔ `turma` | N:N | Um aluno cursa várias turmas e uma turma tem vários alunos. Resolvido pela tabela associativa `matricula`. |
| `aluno` → `matricula` | 1:N | Lado do aluno na associação. |
| `turma` → `matricula` | 1:N | Lado da turma na associação. |
| `matricula` → `avaliacao` | 1:N | Cada matrícula recebe várias avaliações (A1, A2, A3); cada avaliação pertence a uma matrícula. |

Participação: uma turma pode existir sem alunos (por isso `o{`, zero ou mais), e é esse caso que a consulta 5 procura. Toda `turma`, `matricula` e `avaliacao` depende obrigatoriamente do seu "pai" (FK `NOT NULL`).

## Por que a frequência fica em `matricula` e a nota em `avaliacao`

- **Frequência** é uma por aluno por turma, então é atributo da associação `matricula`.
- **Nota** é uma por avaliação; um aluno tem várias notas na mesma turma. Guardar as notas em colunas `nota1`, `nota2`, `nota3` dentro de `matricula` seria um grupo repetitivo (viola a 1FN), por isso viram linhas de `avaliacao`.
