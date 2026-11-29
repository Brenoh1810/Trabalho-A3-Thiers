-- =============================================================
-- EducaTech · DDL (CREATE TABLE)
-- Responsável: Bento
-- Depende de: esquema lógico (modelagem/, Breno)
-- Padrões: docs/decisoes-iniciais.md
-- =============================================================

PRAGMA foreign_keys = ON;

-- Ordem de criação (respeita as FKs):
--   professor, disciplina, aluno, turma, matricula, avaliacao

CREATE TABLE IF NOT EXISTS professor (
    id_professor INTEGER PRIMARY KEY AUTOINCREMENT,
    matricula_docente TEXT NOT NULL,
    nome TEXT NOT NULL,
    titulacao TEXT NOT NULL,
    email TEXT NOT NULL,
    telefone TEXT,
    CONSTRAINT uq_professor_matricula_docente UNIQUE (matricula_docente),
    CONSTRAINT uq_professor_email UNIQUE (email),
    CONSTRAINT ck_professor_titulacao CHECK (titulacao IN ('Especialista', 'Mestre', 'Doutor'))
);

CREATE TABLE IF NOT EXISTS disciplina (
    id_disciplina INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo_disciplina TEXT NOT NULL,
    nome_disciplina TEXT NOT NULL,
    carga_horaria INTEGER NOT NULL,
    ementa TEXT,
    CONSTRAINT uq_disciplina_codigo_disciplina UNIQUE (codigo_disciplina),
    CONSTRAINT ck_disciplina_carga_horaria CHECK (carga_horaria > 0)
);

CREATE TABLE IF NOT EXISTS aluno (
    id_aluno INTEGER PRIMARY KEY AUTOINCREMENT,
    ra TEXT NOT NULL,
    nome TEXT NOT NULL,
    cpf TEXT NOT NULL,
    email TEXT NOT NULL,
    data_ingresso TEXT NOT NULL,
    CONSTRAINT uq_aluno_ra UNIQUE (ra),
    CONSTRAINT uq_aluno_cpf UNIQUE (cpf),
    CONSTRAINT uq_aluno_email UNIQUE (email),
    CONSTRAINT ck_aluno_cpf CHECK (length(cpf) = 11)
);

CREATE TABLE IF NOT EXISTS turma (
    id_turma INTEGER PRIMARY KEY AUTOINCREMENT,
    id_disciplina INTEGER NOT NULL,
    id_professor INTEGER NOT NULL,
    semestre_letivo TEXT NOT NULL,
    turno TEXT NOT NULL,
    sala TEXT NOT NULL,
    CONSTRAINT ck_turma_turno CHECK (turno IN ('Manha', 'Tarde', 'Noite')),
    CONSTRAINT fk_turma_disciplina FOREIGN KEY (id_disciplina)
        REFERENCES disciplina (id_disciplina)
        ON DELETE RESTRICT,
    CONSTRAINT fk_turma_professor FOREIGN KEY (id_professor)
        REFERENCES professor (id_professor)
        ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS matricula (
    id_matricula INTEGER PRIMARY KEY AUTOINCREMENT,
    id_aluno INTEGER NOT NULL,
    id_turma INTEGER NOT NULL,
    data_matricula TEXT NOT NULL,
    percentual_frequencia REAL NOT NULL,
    status_matricula TEXT NOT NULL,
    CONSTRAINT uq_matricula_aluno_turma UNIQUE (id_aluno, id_turma),
    CONSTRAINT ck_matricula_percentual_frequencia CHECK (percentual_frequencia BETWEEN 0 AND 100),
    CONSTRAINT ck_matricula_status_matricula CHECK (status_matricula IN ('Cursando', 'Aprovado', 'Reprovado', 'Trancado')),
    CONSTRAINT fk_matricula_aluno FOREIGN KEY (id_aluno)
        REFERENCES aluno (id_aluno)
        ON DELETE RESTRICT,
    CONSTRAINT fk_matricula_turma FOREIGN KEY (id_turma)
        REFERENCES turma (id_turma)
        ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS avaliacao (
    id_avaliacao INTEGER PRIMARY KEY AUTOINCREMENT,
    id_matricula INTEGER NOT NULL,
    tipo_avaliacao TEXT NOT NULL,
    nota_obtida REAL NOT NULL,
    data_lancamento TEXT NOT NULL,
    CONSTRAINT uq_avaliacao_matricula_tipo UNIQUE (id_matricula, tipo_avaliacao),
    CONSTRAINT ck_avaliacao_tipo_avaliacao CHECK (tipo_avaliacao IN ('A1', 'A2', 'A3')),
    CONSTRAINT ck_avaliacao_nota_obtida CHECK (nota_obtida >= 0 AND nota_obtida <= 10),
    CONSTRAINT fk_avaliacao_matricula FOREIGN KEY (id_matricula)
        REFERENCES matricula (id_matricula)
        ON DELETE CASCADE
);
