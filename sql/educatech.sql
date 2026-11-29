-- =============================================================================
-- TRABALHO PRATICO A3 - BANCO DE DADOS
-- Centro Universitario UNA
-- Professores: Thiers Hofman / Gustavo Fernandes
--
-- Sistema: EducaTech - Gestao Academica (Opcao C)
-- SGBD alvo: SQLite3
-- Data: 29/11/2026
--
-- Integrantes:
--   Breno Henrique Barbosa Correia     - RA 32517400  (modelagem conceitual e logica)
--   Bento Ramalho Botelho              - RA 325119554 (DDL e integracao do script)
--   Carlos Gabriel Claudino de Souza   - RA 325131028 (DML e memorial de normalizacao)
--   Gabriel de Souza Ribeiro           - RA 32514596  (DQL e documentacao)
--
-- Descricao: script unico e autocontido. Apaga as tabelas, se existirem,
-- recria o esquema com todas as constraints, carrega os dados e executa
-- as 6 consultas analiticas exigidas no roteiro.
--
-- Como executar: sqlite3 educatech.db < educatech.sql
--
-- Convencoes: snake_case em tabelas e colunas; semestre letivo corrente = '2026.2'.
--
-- Secoes:
--   0. Preparacao (PRAGMA e DROP TABLE)
--   1. DDL - criacao das tabelas
--   2. DML - carga de dados
--   3. DQL - consultas analiticas
-- =============================================================================

-- =============================================================================
-- 0. PREPARACAO
-- =============================================================================

-- Liga a verificacao de chaves estrangeiras (no SQLite ela vem desligada)
PRAGMA foreign_keys = ON;

-- Apaga as tabelas na ordem inversa das FKs, para o script poder ser
-- executado mais de uma vez no mesmo banco
DROP TABLE IF EXISTS avaliacao;
DROP TABLE IF EXISTS matricula;
DROP TABLE IF EXISTS turma;
DROP TABLE IF EXISTS aluno;
DROP TABLE IF EXISTS disciplina;
DROP TABLE IF EXISTS professor;

-- =============================================================================
-- 1. DDL - CRIACAO DAS TABELAS
-- =============================================================================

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

-- =============================================================================
-- 2. DML - CARGA DE DADOS
-- =============================================================================

-- Ordem de inserção (respeita as FKs):
--   1. professor (6 registros)
--   2. disciplina (7 registros)
--   3. aluno (8 registros)
--   4. turma (8 registros)
--   5. matricula (10 registros)
--   6. avaliacao (12 registros)

-- -------------------------------------------------------------
-- 1. PROFESSOR (titulacao: 'Especialista', 'Mestre', 'Doutor')
-- -------------------------------------------------------------
INSERT INTO professor (matricula_docente, nome, titulacao, email, telefone) VALUES
    ('DOC2021001', 'Carlos Henrique Mendes', 'Doutor', 'carlos.mendes@educatech.edu.br', '31991011001'),
    ('DOC2021002', 'Fernanda Oliveira Costa', 'Mestre', 'fernanda.costa@educatech.edu.br', '31991011002'),
    ('DOC2022003', 'Roberto Almeida Souza', 'Doutor', 'roberto.souza@educatech.edu.br', '31991011003'),
    ('DOC2022004', 'Juliana Pereira Lima', 'Mestre', 'juliana.lima@educatech.edu.br', '31991011004'),
    ('DOC2023005', 'Marcos Vinicius Rocha', 'Especialista', 'marcos.rocha@educatech.edu.br', '31991011005'),
    ('DOC2024006', 'Patricia Gomes Nogueira', 'Especialista', 'patricia.nogueira@educatech.edu.br', NULL);

-- -------------------------------------------------------------
-- 2. DISCIPLINA (carga_horaria > 0)
-- -------------------------------------------------------------
INSERT INTO disciplina (codigo_disciplina, nome_disciplina, carga_horaria, ementa) VALUES
    ('BD101', 'Banco de Dados Relacional', 80, 'Modelagem conceitual, logica, normalizacao e linguagem SQL.'),
    ('POO102', 'Programacao Orientada a Objetos', 60, 'Classes, objetos, heranca, polimorfismo e encapsulamento.'),
    ('ES201', 'Engenharia de Software', 80, 'Ciclo de vida de software, requisitos, UML e metodologias ageis.'),
    ('ED202', 'Estrutura de Dados', 80, 'Listas, pilhas, filas, arvores, grafos e analise de complexidade.'),
    ('RC301', 'Redes de Computadores', 60, 'Arquitetura TCP/IP, roteamento, protocolos e seguranca basica.'),
    ('SEG401', 'Seguranca da Informacao', 40, 'Criptografia, controle de acesso, auditoria e governanca.'),
    ('IA501', 'Inteligencia Artificial Aplicada', 60, 'Aprendizado de maquina supervisionado e redes neurais.');

-- -------------------------------------------------------------
-- 3. ALUNO (cpf com exatamente 11 digitos numericos)
-- -------------------------------------------------------------
INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES
    ('202510001', 'Ana Beatriz Silva', '10120230301', 'ana.silva@aluno.educatech.edu.br', '2025-02-10'),
    ('202510002', 'Bruno Alves Ferreira', '10120230302', 'bruno.ferreira@aluno.educatech.edu.br', '2025-02-10'),
    ('202510003', 'Camila Rocha Santos', '10120230303', 'camila.santos@aluno.educatech.edu.br', '2025-02-11'),
    ('202520004', 'Diego Martins Ribeiro', '10120230304', 'diego.ribeiro@aluno.educatech.edu.br', '2025-08-04'),
    ('202520005', 'Eduarda Faria Campos', '10120230305', 'eduarda.campos@aluno.educatech.edu.br', '2025-08-04'),
    ('202610006', 'Felipe Azevedo Pinto', '10120230306', 'felipe.pinto@aluno.educatech.edu.br', '2026-02-09'),
    ('202610007', 'Gabriela Moreira Duarte', '10120230307', 'gabriela.duarte@aluno.educatech.edu.br', '2026-02-09'),
    ('202620008', 'Henrique Castro Barbosa', '10120230308', 'henrique.barbosa@aluno.educatech.edu.br', '2026-08-03');

-- -------------------------------------------------------------
-- 4. TURMA (turno: 'Manha', 'Tarde', 'Noite' | corrente: '2026.2')
-- -------------------------------------------------------------
INSERT INTO turma (id_disciplina, id_professor, semestre_letivo, turno, sala) VALUES
    (1, 5, '2026.1', 'Noite', 'Lab 01'),  -- id_turma = 1 (semestre anterior)
    (2, 2, '2026.1', 'Manha', 'Sala 204'), -- id_turma = 2 (semestre anterior)
    (1, 1, '2026.2', 'Noite', 'Lab 02'),  -- id_turma = 3 (ativa - Prof 1: 80h)
    (2, 2, '2026.2', 'Manha', 'Sala 105'), -- id_turma = 4 (ativa - Prof 2: 60h)
    (3, 3, '2026.2', 'Noite', 'Sala 301'), -- id_turma = 5 (ativa - Prof 3: 80h)
    (4, 1, '2026.2', 'Tarde', 'Lab 03'),  -- id_turma = 6 (ativa - Prof 1: +80h = 160h total)
    (5, 4, '2026.2', 'Noite', 'Lab 04'),  -- id_turma = 7 (ativa - Prof 4: 60h)
    (6, 2, '2026.2', 'Tarde', 'Sala 202'); -- id_turma = 8 (ativa sem alunos matriculados)

-- -------------------------------------------------------------
-- 5. MATRICULA (status: 'Cursando', 'Aprovado', 'Reprovado', 'Trancado')
-- -------------------------------------------------------------
INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES
    (1, 1, '2026-02-05', 92.5, 'Aprovado'),  -- id_matricula = 1 (aprovada em 2026.1)
    (2, 1, '2026-02-05', 80.0, 'Reprovado'), -- id_matricula = 2 (reprovado por nota em 2026.1)
    (3, 2, '2026-02-06', 60.0, 'Reprovado'), -- id_matricula = 3 (reprovada por frequencia em 2026.1)
    (1, 3, '2026-08-01', 95.0, 'Cursando'),  -- id_matricula = 4 (regular em 2026.2)
    (2, 3, '2026-08-01', 85.0, 'Cursando'),  -- id_matricula = 5 (media < 7.0 em 2026.2)
    (4, 4, '2026-08-02', 68.0, 'Cursando'),  -- id_matricula = 6 (frequencia < 75% em 2026.2)
    (5, 5, '2026-08-02', 55.0, 'Reprovado'), -- id_matricula = 7 (reprovada por nota e frequencia)
    (6, 6, '2026-08-03', 90.0, 'Cursando'),  -- id_matricula = 8 (regular em 2026.2)
    (7, 7, '2026-08-03', 88.0, 'Cursando'),  -- id_matricula = 9 (regular em 2026.2)
    (3, 4, '2026-08-04', 40.0, 'Trancado');  -- id_matricula = 10 (matricula trancada)

-- -------------------------------------------------------------
-- 6. AVALIACAO (tipo_avaliacao: 'A1', 'A2', 'A3' | nota: 0 a 10)
-- -------------------------------------------------------------
INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES
    (1, 'A1', 8.0, '2026-04-15'), -- Matricula 1: media 8.5 (>= 7.0 -> Aprovado)
    (1, 'A2', 8.5, '2026-05-20'),
    (1, 'A3', 9.0, '2026-06-20'),
    (2, 'A1', 5.0, '2026-04-15'), -- Matricula 2: media 5.5 (< 7.0 -> Reprovado por nota)
    (2, 'A2', 6.0, '2026-06-20'),
    (3, 'A1', 8.5, '2026-04-16'), -- Matricula 3: media 8.5, mas freq 60% -> Reprovado por frequencia
    (4, 'A1', 9.2, '2026-09-25'), -- Matricula 4: media 9.2
    (5, 'A1', 5.5, '2026-09-25'), -- Matricula 5: media 5.5 (< 7.0 -> Reprovado por nota)
    (6, 'A1', 7.8, '2026-09-26'), -- Matricula 6: media 7.8, mas freq 68% -> Reprovado por frequencia
    (7, 'A1', 4.5, '2026-11-10'), -- Matricula 7: media 4.5 e freq 55% -> Reprovado em ambos
    (8, 'A1', 8.0, '2026-09-26'), -- Matricula 8: media 8.0 e freq 90% -> Aprovado
    (9, 'A1', 6.0, '2026-09-26'); -- Matricula 9: media 6.0 e freq 88% -> Reprovado por nota

-- =============================================================================
-- 3. DQL - CONSULTAS ANALITICAS
-- =============================================================================

-- Consulta 1: matriculas do semestre corrente com frequencia abaixo de 75 ou reprovadas, ordenadas pela frequencia
SELECT a.nome AS aluno,
       d.nome_disciplina,
       m.percentual_frequencia,
       m.status_matricula
FROM matricula m
INNER JOIN aluno a ON a.id_aluno = m.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
WHERE t.semestre_letivo = '2026.2'
  AND (m.percentual_frequencia < 75 OR m.status_matricula = 'Reprovado')
ORDER BY m.percentual_frequencia ASC;

-- Consulta 2: visao unificada de qual aluno cursa qual disciplina e com qual professor
SELECT a.ra,
       a.nome AS aluno,
       d.nome_disciplina,
       p.nome AS professor,
       t.semestre_letivo,
       t.turno,
       t.sala,
       m.status_matricula
FROM aluno a
INNER JOIN matricula m ON m.id_aluno = a.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
INNER JOIN professor p ON p.id_professor = t.id_professor
ORDER BY a.nome, t.semestre_letivo;

-- Consulta 3: quantidade de turmas e carga horaria total de cada professor nas turmas ativas (2026.2)
SELECT p.nome AS professor,
       COUNT(t.id_turma) AS total_turmas,
       SUM(d.carga_horaria) AS carga_horaria_total
FROM professor p
INNER JOIN turma t ON t.id_professor = p.id_professor
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
WHERE t.semestre_letivo = '2026.2'
GROUP BY p.id_professor, p.nome
ORDER BY carga_horaria_total DESC;

-- Consulta 4: disciplinas do semestre corrente com media de notas abaixo de 7
SELECT d.nome_disciplina,
       ROUND(AVG(av.nota_obtida), 2) AS media_notas
FROM disciplina d
INNER JOIN turma t ON t.id_disciplina = d.id_disciplina
INNER JOIN matricula m ON m.id_turma = t.id_turma
INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
WHERE t.semestre_letivo = '2026.2'
GROUP BY d.id_disciplina, d.nome_disciplina
HAVING AVG(av.nota_obtida) < 7
ORDER BY media_notas;

-- Consulta 5: disciplinas sem nenhum aluno matriculado no semestre corrente
SELECT d.codigo_disciplina,
       d.nome_disciplina
FROM disciplina d
LEFT JOIN turma t ON t.id_disciplina = d.id_disciplina AND t.semestre_letivo = '2026.2'
LEFT JOIN matricula m ON m.id_turma = t.id_turma
WHERE m.id_matricula IS NULL
ORDER BY d.nome_disciplina;

-- Consulta 6: situacao de cada aluno no semestre corrente (Aprovado, Reprovado por nota ou Reprovado por frequencia)
-- Se o aluno tiver frequencia abaixo de 75, aparece como reprovado por frequencia mesmo com media baixa
SELECT a.nome AS aluno,
       d.nome_disciplina,
       ROUND(AVG(av.nota_obtida), 2) AS media,
       m.percentual_frequencia,
       CASE
           WHEN m.percentual_frequencia < 75 THEN 'Reprovado por frequencia'
           WHEN AVG(av.nota_obtida) < 7 THEN 'Reprovado por nota'
           ELSE 'Aprovado'
       END AS situacao
FROM aluno a
INNER JOIN matricula m ON m.id_aluno = a.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
WHERE t.semestre_letivo = '2026.2'
GROUP BY m.id_matricula, a.nome, d.nome_disciplina, m.percentual_frequencia
ORDER BY situacao, a.nome;
