-- =============================================================================
-- TRABALHO PRATICO A3 - BANCO DE DADOS
-- Centro Universitario UNA
-- Professores: Thiers Hofman / Gustavo Fernandes
--
-- Sistema: EducaTech - Gestao Academica (Opcao C)
-- SGBD alvo: Microsoft SQL Server 2016 ou superior
-- Data: 29/11/2026
--
-- Integrantes:
--   Breno Henrique Barbosa Correia     - RA 32517400  (modelagem conceitual e logica)
--   Bento Ramalho Botelho              - RA 325119554 (DDL e integracao do script)
--   Carlos Gabriel Claudino de Souza   - RA 325131028 (DML e memorial de normalizacao)
--   Gabriel de Souza Ribeiro           - RA 32514596  (DQL e documentacao)
--
-- Descricao: versao SQL Server do script unico (equivalente a educatech.sql,
-- feito para SQLite3). Cria o banco se nao existir, apaga as tabelas se
-- existirem, recria o esquema com todas as constraints, carrega os dados e
-- executa as 6 consultas analiticas exigidas no roteiro. Antes de cada
-- consulta, um PRINT mostra a pergunta que ela responde (aba Messages).
-- As secoes 4 e 5 (views, procedures e testes) sao extras para a
-- apresentacao e estao comentadas: o script roda so as secoes 0 a 3.
--
-- Como executar: abrir no SSMS / Azure Data Studio e executar tudo (F5),
-- ou: sqlcmd -S <servidor> -E -i educatech_mssql.sql
--
-- Adaptacoes em relacao ao SQLite (matriz da secao 4 do enunciado):
--   INTEGER PRIMARY KEY AUTOINCREMENT -> INT IDENTITY(1,1)
--   TEXT                              -> VARCHAR(n) / CHAR(n)
--   REAL (nota e frequencia)          -> DECIMAL(4,2) / DECIMAL(5,2)
--   datas em TEXT 'AAAA-MM-DD'        -> DATE
--   ON DELETE RESTRICT                -> ON DELETE NO ACTION (mesmo efeito)
--   ROUND(AVG(...), 2)                -> CAST(AVG(...) AS DECIMAL(4,2))
--   PRAGMA foreign_keys               -> desnecessario (FKs sempre ativas)
--
-- Convencoes: snake_case em tabelas e colunas; semestre letivo corrente = '2026.2'.
--
-- Secoes:
--   0. Preparacao (banco de dados e DROP TABLE)
--   1. DDL - criacao das tabelas
--   2. DML - carga de dados
--   3. DQL - consultas analiticas
--   4. Extras (comentado): views, stored procedures e roteiro de demonstracao
--   5. Extras (comentado): testes automatizados do banco
-- =============================================================================

-- =============================================================================
-- 0. PREPARACAO
-- =============================================================================

IF DB_ID(N'educatech') IS NULL
    CREATE DATABASE educatech;
GO

USE educatech;
GO

-- Apaga as tabelas na ordem inversa das FKs, para o script poder ser
-- executado mais de uma vez no mesmo banco
DROP TABLE IF EXISTS avaliacao;
DROP TABLE IF EXISTS matricula;
DROP TABLE IF EXISTS turma;
DROP TABLE IF EXISTS aluno;
DROP TABLE IF EXISTS disciplina;
DROP TABLE IF EXISTS professor;
GO

-- =============================================================================
-- 1. DDL - CRIACAO DAS TABELAS
-- =============================================================================

-- Ordem de criacao (respeita as FKs):
--   professor, disciplina, aluno, turma, matricula, avaliacao

CREATE TABLE professor (
    id_professor INT IDENTITY(1,1) NOT NULL,
    matricula_docente VARCHAR(20) NOT NULL,
    nome VARCHAR(100) NOT NULL,
    titulacao VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL,
    telefone VARCHAR(20) NULL,
    CONSTRAINT pk_professor PRIMARY KEY (id_professor),
    CONSTRAINT uq_professor_matricula_docente UNIQUE (matricula_docente),
    CONSTRAINT uq_professor_email UNIQUE (email),
    CONSTRAINT ck_professor_titulacao CHECK (titulacao IN ('Especialista', 'Mestre', 'Doutor'))
);

CREATE TABLE disciplina (
    id_disciplina INT IDENTITY(1,1) NOT NULL,
    codigo_disciplina VARCHAR(10) NOT NULL,
    nome_disciplina VARCHAR(100) NOT NULL,
    carga_horaria INT NOT NULL,
    ementa VARCHAR(500) NULL,
    CONSTRAINT pk_disciplina PRIMARY KEY (id_disciplina),
    CONSTRAINT uq_disciplina_codigo_disciplina UNIQUE (codigo_disciplina),
    CONSTRAINT ck_disciplina_carga_horaria CHECK (carga_horaria > 0)
);

CREATE TABLE aluno (
    id_aluno INT IDENTITY(1,1) NOT NULL,
    ra VARCHAR(20) NOT NULL,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL,
    email VARCHAR(120) NOT NULL,
    data_ingresso DATE NOT NULL,
    CONSTRAINT pk_aluno PRIMARY KEY (id_aluno),
    CONSTRAINT uq_aluno_ra UNIQUE (ra),
    CONSTRAINT uq_aluno_cpf UNIQUE (cpf),
    CONSTRAINT uq_aluno_email UNIQUE (email),
    CONSTRAINT ck_aluno_cpf CHECK (LEN(cpf) = 11 AND cpf NOT LIKE '%[^0-9]%')
);

CREATE TABLE turma (
    id_turma INT IDENTITY(1,1) NOT NULL,
    id_disciplina INT NOT NULL,
    id_professor INT NOT NULL,
    semestre_letivo VARCHAR(6) NOT NULL,
    turno VARCHAR(5) NOT NULL,
    sala VARCHAR(20) NOT NULL,
    CONSTRAINT pk_turma PRIMARY KEY (id_turma),
    CONSTRAINT ck_turma_turno CHECK (turno IN ('Manha', 'Tarde', 'Noite')),
    CONSTRAINT fk_turma_disciplina FOREIGN KEY (id_disciplina)
        REFERENCES disciplina (id_disciplina)
        ON DELETE NO ACTION,
    CONSTRAINT fk_turma_professor FOREIGN KEY (id_professor)
        REFERENCES professor (id_professor)
        ON DELETE NO ACTION
);

CREATE TABLE matricula (
    id_matricula INT IDENTITY(1,1) NOT NULL,
    id_aluno INT NOT NULL,
    id_turma INT NOT NULL,
    data_matricula DATE NOT NULL,
    percentual_frequencia DECIMAL(5,2) NOT NULL,
    status_matricula VARCHAR(10) NOT NULL,
    CONSTRAINT pk_matricula PRIMARY KEY (id_matricula),
    CONSTRAINT uq_matricula_aluno_turma UNIQUE (id_aluno, id_turma),
    CONSTRAINT ck_matricula_percentual_frequencia CHECK (percentual_frequencia BETWEEN 0 AND 100),
    CONSTRAINT ck_matricula_status_matricula CHECK (status_matricula IN ('Cursando', 'Aprovado', 'Reprovado', 'Trancado')),
    CONSTRAINT fk_matricula_aluno FOREIGN KEY (id_aluno)
        REFERENCES aluno (id_aluno)
        ON DELETE NO ACTION,
    CONSTRAINT fk_matricula_turma FOREIGN KEY (id_turma)
        REFERENCES turma (id_turma)
        ON DELETE NO ACTION
);

CREATE TABLE avaliacao (
    id_avaliacao INT IDENTITY(1,1) NOT NULL,
    id_matricula INT NOT NULL,
    tipo_avaliacao CHAR(2) NOT NULL,
    nota_obtida DECIMAL(4,2) NOT NULL,
    data_lancamento DATE NOT NULL,
    CONSTRAINT pk_avaliacao PRIMARY KEY (id_avaliacao),
    CONSTRAINT uq_avaliacao_matricula_tipo UNIQUE (id_matricula, tipo_avaliacao),
    CONSTRAINT ck_avaliacao_tipo_avaliacao CHECK (tipo_avaliacao IN ('A1', 'A2', 'A3')),
    CONSTRAINT ck_avaliacao_nota_obtida CHECK (nota_obtida >= 0 AND nota_obtida <= 10),
    CONSTRAINT fk_avaliacao_matricula FOREIGN KEY (id_matricula)
        REFERENCES matricula (id_matricula)
        ON DELETE CASCADE
);
GO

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
GO

-- =============================================================================
-- 3. DQL - CONSULTAS ANALITICAS
-- =============================================================================

-- Consulta 1: matriculas do semestre corrente com frequencia abaixo de 75 ou reprovadas, ordenadas pela frequencia
PRINT 'Consulta 1 - Quais alunos estao em risco em 2026.2 (frequencia abaixo de 75% ou reprovados)?';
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
PRINT 'Consulta 2 - Qual aluno cursa qual disciplina, com qual professor, turno e sala?';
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
PRINT 'Consulta 3 - Quantas turmas e quantas horas cada professor tem em 2026.2?';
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
PRINT 'Consulta 4 - Quais disciplinas de 2026.2 tem media de notas abaixo de 7?';
SELECT d.nome_disciplina,
       CAST(AVG(av.nota_obtida) AS DECIMAL(4,2)) AS media_notas
FROM disciplina d
INNER JOIN turma t ON t.id_disciplina = d.id_disciplina
INNER JOIN matricula m ON m.id_turma = t.id_turma
INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
WHERE t.semestre_letivo = '2026.2'
GROUP BY d.id_disciplina, d.nome_disciplina
HAVING AVG(av.nota_obtida) < 7
ORDER BY media_notas;

-- Consulta 5: disciplinas sem nenhum aluno matriculado no semestre corrente
PRINT 'Consulta 5 - Quais disciplinas nao tem nenhum aluno matriculado em 2026.2?';
SELECT d.codigo_disciplina,
       d.nome_disciplina
FROM disciplina d
LEFT JOIN turma t ON t.id_disciplina = d.id_disciplina AND t.semestre_letivo = '2026.2'
LEFT JOIN matricula m ON m.id_turma = t.id_turma
WHERE m.id_matricula IS NULL
ORDER BY d.nome_disciplina;

-- Consulta 6: situacao de cada aluno no semestre corrente (Aprovado, Reprovado por nota ou Reprovado por frequencia)
-- Se o aluno tiver frequencia abaixo de 75, aparece como reprovado por frequencia mesmo com media baixa
PRINT 'Consulta 6 - Qual a situacao de cada aluno em 2026.2 (aprovado, reprovado por nota ou por frequencia)?';
SELECT a.nome AS aluno,
       d.nome_disciplina,
       CAST(AVG(av.nota_obtida) AS DECIMAL(4,2)) AS media,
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

GO

-- =============================================================================
-- 4. EXTRAS PARA A APRESENTACAO: VIEWS E STORED PROCEDURES (COMENTADO)
-- =============================================================================
-- Views:      vw_boletim, vw_carga_professor, vw_ocupacao_turma,
--             vw_disciplinas_sem_alunos
-- Procedures: sp_boletim_aluno, sp_reprovados_semestre, sp_lancar_nota,
--             sp_fechar_semestre
-- No final ha um roteiro de demonstracao; as procedures que alteram dados
-- rodam dentro de uma transacao desfeita com ROLLBACK.
-- Para usar: selecione do "USE educatech" ate o fim da secao e descomente
-- (no SSMS: Ctrl+K, Ctrl+U; para comentar de volta: Ctrl+K, Ctrl+C).
-- Depois execute so o trecho selecionado (F5) ou o arquivo inteiro.
-- -----------------------------------------------------------------------------

--USE educatech;
--GO
--
---- =============================================================================
---- VIEWS
---- =============================================================================
--
---- -----------------------------------------------------------------------------
---- vw_boletim: uma linha por matricula, com media, frequencia e situacao.
---- LEFT JOIN em avaliacao para mostrar tambem quem ainda nao tem nota.
---- Ordem da situacao: trancado > frequencia < 75 > sem nota > media < 7 > aprovado.
---- -----------------------------------------------------------------------------
--CREATE OR ALTER VIEW vw_boletim AS
--SELECT m.id_matricula,
--       a.ra,
--       a.nome AS aluno,
--       d.codigo_disciplina,
--       d.nome_disciplina,
--       p.nome AS professor,
--       t.semestre_letivo,
--       m.percentual_frequencia,
--       COUNT(av.id_avaliacao) AS qtd_avaliacoes,
--       CAST(AVG(av.nota_obtida) AS DECIMAL(4,2)) AS media,
--       m.status_matricula,
--       CASE
--           WHEN m.status_matricula = 'Trancado' THEN 'Trancado'
--           WHEN m.percentual_frequencia < 75 THEN 'Reprovado por frequencia'
--           WHEN COUNT(av.id_avaliacao) = 0 THEN 'Sem notas'
--           WHEN AVG(av.nota_obtida) < 7 THEN 'Reprovado por nota'
--           ELSE 'Aprovado'
--       END AS situacao
--FROM matricula m
--INNER JOIN aluno a ON a.id_aluno = m.id_aluno
--INNER JOIN turma t ON t.id_turma = m.id_turma
--INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
--INNER JOIN professor p ON p.id_professor = t.id_professor
--LEFT JOIN avaliacao av ON av.id_matricula = m.id_matricula
--GROUP BY m.id_matricula, a.ra, a.nome, d.codigo_disciplina, d.nome_disciplina,
--         p.nome, t.semestre_letivo, m.percentual_frequencia, m.status_matricula;
--GO
--
---- -----------------------------------------------------------------------------
---- vw_carga_professor: turmas e carga horaria de cada professor por semestre.
---- -----------------------------------------------------------------------------
--CREATE OR ALTER VIEW vw_carga_professor AS
--SELECT p.id_professor,
--       p.nome AS professor,
--       p.titulacao,
--       t.semestre_letivo,
--       COUNT(t.id_turma) AS total_turmas,
--       SUM(d.carga_horaria) AS carga_horaria_total
--FROM professor p
--INNER JOIN turma t ON t.id_professor = p.id_professor
--INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
--GROUP BY p.id_professor, p.nome, p.titulacao, t.semestre_letivo;
--GO
--
---- -----------------------------------------------------------------------------
---- vw_ocupacao_turma: alunos matriculados (sem contar trancados) e media por turma.
---- -----------------------------------------------------------------------------
--CREATE OR ALTER VIEW vw_ocupacao_turma AS
--SELECT t.id_turma,
--       d.nome_disciplina,
--       p.nome AS professor,
--       t.semestre_letivo,
--       t.turno,
--       t.sala,
--       COUNT(DISTINCT CASE WHEN m.status_matricula <> 'Trancado' THEN m.id_matricula END) AS alunos_ativos,
--       CAST(AVG(av.nota_obtida) AS DECIMAL(4,2)) AS media_turma
--FROM turma t
--INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
--INNER JOIN professor p ON p.id_professor = t.id_professor
--LEFT JOIN matricula m ON m.id_turma = t.id_turma
--LEFT JOIN avaliacao av ON av.id_matricula = m.id_matricula
--GROUP BY t.id_turma, d.nome_disciplina, p.nome, t.semestre_letivo, t.turno, t.sala;
--GO
--
---- -----------------------------------------------------------------------------
---- vw_disciplinas_sem_alunos: disciplinas sem matricula no semestre corrente (2026.2).
---- -----------------------------------------------------------------------------
--CREATE OR ALTER VIEW vw_disciplinas_sem_alunos AS
--SELECT d.codigo_disciplina,
--       d.nome_disciplina,
--       CASE WHEN COUNT(t.id_turma) = 0 THEN 'Sem turma aberta'
--            ELSE 'Turma aberta sem alunos' END AS motivo
--FROM disciplina d
--LEFT JOIN turma t ON t.id_disciplina = d.id_disciplina AND t.semestre_letivo = '2026.2'
--LEFT JOIN matricula m ON m.id_turma = t.id_turma
--GROUP BY d.id_disciplina, d.codigo_disciplina, d.nome_disciplina
--HAVING COUNT(m.id_matricula) = 0;
--GO
--
---- =============================================================================
---- STORED PROCEDURES
---- =============================================================================
--
---- -----------------------------------------------------------------------------
---- sp_boletim_aluno: historico completo de um aluno, buscado pelo RA.
---- Exemplo: EXEC sp_boletim_aluno @ra = '202510002';
---- -----------------------------------------------------------------------------
--CREATE OR ALTER PROCEDURE sp_boletim_aluno
--    @ra VARCHAR(20)
--AS
--BEGIN
--    SET NOCOUNT ON;
--
--    IF NOT EXISTS (SELECT 1 FROM aluno WHERE ra = @ra)
--        THROW 50001, 'Aluno nao encontrado para o RA informado.', 1;
--
--    SELECT semestre_letivo, codigo_disciplina, nome_disciplina, professor,
--           qtd_avaliacoes, media, percentual_frequencia, situacao
--    FROM vw_boletim
--    WHERE ra = @ra
--    ORDER BY semestre_letivo, nome_disciplina;
--END;
--GO
--
---- -----------------------------------------------------------------------------
---- sp_reprovados_semestre: alunos reprovados (por nota ou frequencia) em um
---- semestre. Sem parametro, usa o semestre corrente.
---- Exemplo: EXEC sp_reprovados_semestre;  EXEC sp_reprovados_semestre '2026.1';
---- -----------------------------------------------------------------------------
--CREATE OR ALTER PROCEDURE sp_reprovados_semestre
--    @semestre_letivo VARCHAR(6) = '2026.2'
--AS
--BEGIN
--    SET NOCOUNT ON;
--
--    SELECT ra, aluno, nome_disciplina, media, percentual_frequencia, situacao
--    FROM vw_boletim
--    WHERE semestre_letivo = @semestre_letivo
--      AND situacao IN ('Reprovado por nota', 'Reprovado por frequencia')
--    ORDER BY situacao, aluno;
--END;
--GO
--
---- -----------------------------------------------------------------------------
---- sp_lancar_nota: lanca (ou corrige) a nota de uma avaliacao.
---- Regras: a matricula precisa existir e nao pode estar trancada; se ja existir
---- nota daquele tipo, ela e atualizada; a faixa de 0 a 10 e garantida pelo CHECK.
---- Exemplo: EXEC sp_lancar_nota @id_matricula = 4, @tipo_avaliacao = 'A2', @nota_obtida = 8.5;
---- -----------------------------------------------------------------------------
--CREATE OR ALTER PROCEDURE sp_lancar_nota
--    @id_matricula INT,
--    @tipo_avaliacao CHAR(2),
--    @nota_obtida DECIMAL(4,2),
--    @data_lancamento DATE = NULL
--AS
--BEGIN
--    SET NOCOUNT ON;
--
--    IF NOT EXISTS (SELECT 1 FROM matricula WHERE id_matricula = @id_matricula)
--        THROW 50002, 'Matricula nao encontrada.', 1;
--
--    IF EXISTS (SELECT 1 FROM matricula
--               WHERE id_matricula = @id_matricula
--                 AND status_matricula = 'Trancado')
--        THROW 50003, 'Nao e possivel lancar nota em matricula trancada.', 1;
--
--    SET @data_lancamento = COALESCE(@data_lancamento, CAST(GETDATE() AS DATE));
--
--    IF EXISTS (SELECT 1 FROM avaliacao
--               WHERE id_matricula = @id_matricula
--                 AND tipo_avaliacao = @tipo_avaliacao)
--        UPDATE avaliacao
--        SET nota_obtida = @nota_obtida,
--            data_lancamento = @data_lancamento
--        WHERE id_matricula = @id_matricula
--          AND tipo_avaliacao = @tipo_avaliacao;
--    ELSE
--        INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento)
--        VALUES (@id_matricula, @tipo_avaliacao, @nota_obtida, @data_lancamento);
--
--    SELECT tipo_avaliacao, nota_obtida, data_lancamento
--    FROM avaliacao
--    WHERE id_matricula = @id_matricula
--    ORDER BY tipo_avaliacao;
--END;
--GO
--
---- -----------------------------------------------------------------------------
---- sp_fechar_semestre: encerra um semestre, trocando o status das matriculas
---- 'Cursando' para 'Aprovado' ou 'Reprovado' conforme media (>= 7) e
---- frequencia (>= 75). Matriculas sem nota continuam 'Cursando'.
---- Exemplo: EXEC sp_fechar_semestre @semestre_letivo = '2026.2';
---- -----------------------------------------------------------------------------
--CREATE OR ALTER PROCEDURE sp_fechar_semestre
--    @semestre_letivo VARCHAR(6)
--AS
--BEGIN
--    SET NOCOUNT ON;
--
--    UPDATE m
--    SET status_matricula = CASE
--            WHEN m.percentual_frequencia < 75 OR n.media < 7 THEN 'Reprovado'
--            ELSE 'Aprovado'
--        END
--    FROM matricula m
--    INNER JOIN turma t ON t.id_turma = m.id_turma
--    INNER JOIN (SELECT id_matricula, AVG(nota_obtida) AS media
--                FROM avaliacao
--                GROUP BY id_matricula) n ON n.id_matricula = m.id_matricula
--    WHERE t.semestre_letivo = @semestre_letivo
--      AND m.status_matricula = 'Cursando';
--
--    SELECT aluno, nome_disciplina, media, percentual_frequencia, status_matricula
--    FROM vw_boletim
--    WHERE semestre_letivo = @semestre_letivo
--    ORDER BY status_matricula, aluno;
--END;
--GO
--
---- =============================================================================
---- ROTEIRO DE DEMONSTRACAO
---- =============================================================================
--
---- 1. Boletim completo do semestre corrente
--SELECT aluno, nome_disciplina, media, percentual_frequencia, situacao
--FROM vw_boletim
--WHERE semestre_letivo = '2026.2'
--ORDER BY situacao, aluno;
--
---- 2. Historico de um aluno (Bruno: reprovado em 2026.1, cursando em 2026.2)
--SELECT semestre_letivo, nome_disciplina, media, percentual_frequencia, situacao
--FROM vw_boletim
--WHERE ra = '202510002'
--ORDER BY semestre_letivo;
--
---- 3. Professor com maior carga horaria em turmas ativas
--SELECT professor, titulacao, total_turmas, carga_horaria_total
--FROM vw_carga_professor
--WHERE semestre_letivo = '2026.2'
--ORDER BY carga_horaria_total DESC;
--
---- 4. Ocupacao das turmas ativas
--SELECT nome_disciplina, professor, turno, sala, alunos_ativos, media_turma
--FROM vw_ocupacao_turma
--WHERE semestre_letivo = '2026.2'
--ORDER BY alunos_ativos DESC, nome_disciplina;
--
---- 5. Disciplinas sem alunos no semestre corrente
--SELECT * FROM vw_disciplinas_sem_alunos;
--GO
--
---- 6. Procedure de consulta: historico do Bruno pelo RA
--EXEC sp_boletim_aluno @ra = '202510002';
--
---- 7. Procedure de consulta: reprovados no semestre corrente e no anterior
--EXEC sp_reprovados_semestre;
--EXEC sp_reprovados_semestre @semestre_letivo = '2026.1';
--
---- 8. Regra de negocio: tentar lancar nota em matricula trancada
----    (a matricula 10, da Camila, esta trancada; deve mostrar o erro 50003)
--BEGIN TRY
--    EXEC sp_lancar_nota @id_matricula = 10, @tipo_avaliacao = 'A1', @nota_obtida = 7.0;
--END TRY
--BEGIN CATCH
--    SELECT ERROR_NUMBER() AS erro, ERROR_MESSAGE() AS mensagem;
--END CATCH;
--
---- 9. Procedures que alteram dados, dentro de uma transacao desfeita no final:
----    lanca a A2 do Bruno (media sobe de 5.5 para 7.25) e fecha o semestre 2026.2
--BEGIN TRANSACTION;
--    EXEC sp_lancar_nota @id_matricula = 5, @tipo_avaliacao = 'A2', @nota_obtida = 9.0;
--    EXEC sp_fechar_semestre @semestre_letivo = '2026.2';
--ROLLBACK TRANSACTION;
--
---- Depois do ROLLBACK os dados voltam ao original
--SELECT aluno, nome_disciplina, media, status_matricula
--FROM vw_boletim
--WHERE id_matricula = 5;

-- =============================================================================
-- 5. EXTRAS PARA A APRESENTACAO: TESTES AUTOMATIZADOS (COMENTADO)
-- =============================================================================
-- Confere estrutura, quantidade de registros, restricoes (CHECK, UNIQUE,
-- NOT NULL), chaves estrangeiras, CASCADE e o resultado das 6 consultas.
-- Se a secao 4 tiver sido executada, testa tambem as views e procedures.
-- Mostra uma tabela com OK / FALHOU por teste e um resumo no final.
-- Nao altera os dados (tudo e desfeito com ROLLBACK) e pode rodar varias vezes.
-- Para usar: selecione do "USE educatech" ate o fim da secao e descomente
-- (no SSMS: Ctrl+K, Ctrl+U; para comentar de volta: Ctrl+K, Ctrl+C).
-- Depois execute so o trecho selecionado (F5) ou o arquivo inteiro.
-- -----------------------------------------------------------------------------

--USE educatech;
--GO
--
--SET NOCOUNT ON;
--
--DECLARE @resultado TABLE (
--    n        INT IDENTITY(1,1),
--    grupo    VARCHAR(20),
--    teste    VARCHAR(100),
--    esperado VARCHAR(100),
--    obtido   VARCHAR(400)
--);
--
---- =============================================================================
---- 1. ESTRUTURA E CARGA DE DADOS
---- =============================================================================
--
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT 'Estrutura', 'As 6 tabelas existem', '6', CAST(COUNT(*) AS VARCHAR(10))
--FROM INFORMATION_SCHEMA.TABLES
--WHERE TABLE_TYPE = 'BASE TABLE'
--  AND TABLE_NAME IN ('professor', 'disciplina', 'aluno', 'turma', 'matricula', 'avaliacao');
--
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT 'Estrutura', 'Todas as FKs ativas e confiaveis', '0', CAST(COUNT(*) AS VARCHAR(10))
--FROM sys.foreign_keys
--WHERE is_disabled = 1 OR is_not_trusted = 1;
--
--INSERT INTO @resultado (grupo, teste, esperado, obtido) VALUES
--    ('Dados', 'Registros em professor',  '6',  (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM professor)),
--    ('Dados', 'Registros em disciplina', '7',  (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM disciplina)),
--    ('Dados', 'Registros em aluno',      '8',  (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM aluno)),
--    ('Dados', 'Registros em turma',      '8',  (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM turma)),
--    ('Dados', 'Registros em matricula',  '10', (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM matricula)),
--    ('Dados', 'Registros em avaliacao',  '12', (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM avaliacao)),
--    ('Dados', 'Total de registros',      '51',
--        CAST((SELECT COUNT(*) FROM professor) + (SELECT COUNT(*) FROM disciplina)
--           + (SELECT COUNT(*) FROM aluno) + (SELECT COUNT(*) FROM turma)
--           + (SELECT COUNT(*) FROM matricula) + (SELECT COUNT(*) FROM avaliacao) AS VARCHAR(10))),
--    ('Dados', 'Nenhuma nota em matricula trancada', '0',
--        (SELECT CAST(COUNT(*) AS VARCHAR(10))
--         FROM avaliacao av
--         INNER JOIN matricula m ON m.id_matricula = av.id_matricula
--         WHERE m.status_matricula = 'Trancado'));
--
---- =============================================================================
---- 2 e 3. COMANDOS QUE DEVEM SER RECUSADOS
---- Cada linha e um comando invalido e o nome da restricao (ou trecho da
---- mensagem) que deve aparecer no erro. O laco roda cada comando dentro de
---- TRY/CATCH e de uma transacao desfeita no final.
---- Cada INSERT difere de uma linha valida apenas no campo testado.
---- =============================================================================
--
--DECLARE @casos TABLE (
--    n        INT IDENTITY(1,1),
--    grupo    VARCHAR(20),
--    teste    VARCHAR(100),
--    esperado VARCHAR(100),
--    comando  NVARCHAR(1000)
--);
--
--INSERT INTO @casos (grupo, teste, esperado, comando) VALUES
--    -- CHECK, UNIQUE e NOT NULL
--    ('Restricao', 'Titulacao ''Graduado'' e recusada', 'ck_professor_titulacao',
--     N'INSERT INTO professor (matricula_docente, nome, titulacao, email) VALUES (''DOC9999999'', ''Teste'', ''Graduado'', ''teste.prof@educatech.edu.br'')'),
--    ('Restricao', 'E-mail de professor repetido e recusado', 'uq_professor_email',
--     N'INSERT INTO professor (matricula_docente, nome, titulacao, email) VALUES (''DOC9999999'', ''Teste'', ''Mestre'', ''carlos.mendes@educatech.edu.br'')'),
--    ('Restricao', 'Carga horaria 0 e recusada', 'ck_disciplina_carga_horaria',
--     N'INSERT INTO disciplina (codigo_disciplina, nome_disciplina, carga_horaria) VALUES (''TST999'', ''Teste'', 0)'),
--    ('Restricao', 'Codigo de disciplina repetido e recusado', 'uq_disciplina_codigo_disciplina',
--     N'INSERT INTO disciplina (codigo_disciplina, nome_disciplina, carga_horaria) VALUES (''BD101'', ''Teste'', 40)'),
--    ('Restricao', 'CPF com 3 digitos e recusado', 'ck_aluno_cpf',
--     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''999999999'', ''Teste'', ''123'', ''teste.aluno@educatech.edu.br'', ''2026-01-01'')'),
--    ('Restricao', 'CPF com letras e recusado', 'ck_aluno_cpf',
--     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''999999999'', ''Teste'', ''1234567890A'', ''teste.aluno@educatech.edu.br'', ''2026-01-01'')'),
--    ('Restricao', 'RA repetido e recusado', 'uq_aluno_ra',
--     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''202510001'', ''Teste'', ''99999999999'', ''teste.aluno@educatech.edu.br'', ''2026-01-01'')'),
--    ('Restricao', 'CPF repetido e recusado', 'uq_aluno_cpf',
--     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''999999999'', ''Teste'', ''10120230301'', ''teste.aluno@educatech.edu.br'', ''2026-01-01'')'),
--    ('Restricao', 'Aluno sem e-mail e recusado (NOT NULL)', 'email',
--     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''999999999'', ''Teste'', ''99999999999'', NULL, ''2026-01-01'')'),
--    ('Restricao', 'Turno ''Dia'' e recusado', 'ck_turma_turno',
--     N'INSERT INTO turma (id_disciplina, id_professor, semestre_letivo, turno, sala) VALUES (7, 6, ''2026.2'', ''Dia'', ''Sala 999'')'),
--    ('Restricao', 'Frequencia de 120% e recusada', 'ck_matricula_percentual_frequencia',
--     N'INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES (8, 5, ''2026-08-10'', 120, ''Cursando'')'),
--    ('Restricao', 'Status ''Formado'' e recusado', 'ck_matricula_status_matricula',
--     N'INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES (8, 5, ''2026-08-10'', 90, ''Formado'')'),
--    ('Restricao', 'Aluno duas vezes na mesma turma e recusado', 'uq_matricula_aluno_turma',
--     N'INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES (1, 3, ''2026-08-10'', 90, ''Cursando'')'),
--    ('Restricao', 'Nota 11 e recusada', 'ck_avaliacao_nota_obtida',
--     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (4, ''A2'', 11, ''2026-11-20'')'),
--    ('Restricao', 'Nota -1 e recusada', 'ck_avaliacao_nota_obtida',
--     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (4, ''A2'', -1, ''2026-11-20'')'),
--    ('Restricao', 'Avaliacao ''A4'' e recusada', 'ck_avaliacao_tipo_avaliacao',
--     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (4, ''A4'', 8, ''2026-11-20'')'),
--    ('Restricao', 'A1 repetida na mesma matricula e recusada', 'uq_avaliacao_matricula_tipo',
--     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (1, ''A1'', 8, ''2026-11-20'')'),
--    -- Chaves estrangeiras: referencia para registro inexistente
--    ('FK', 'Turma com professor inexistente e recusada', 'fk_turma_professor',
--     N'INSERT INTO turma (id_disciplina, id_professor, semestre_letivo, turno, sala) VALUES (7, 999, ''2026.2'', ''Noite'', ''Sala 999'')'),
--    ('FK', 'Matricula com aluno inexistente e recusada', 'fk_matricula_aluno',
--     N'INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES (999, 5, ''2026-08-10'', 90, ''Cursando'')'),
--    ('FK', 'Nota em matricula inexistente e recusada', 'fk_avaliacao_matricula',
--     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (999, ''A1'', 8, ''2026-11-20'')'),
--    -- Chaves estrangeiras: exclusao bloqueada (ON DELETE NO ACTION)
--    ('FK', 'Excluir professor com turmas e bloqueado', 'fk_turma_professor',
--     N'DELETE FROM professor WHERE id_professor = 1'),
--    ('FK', 'Excluir aluno com matriculas e bloqueado', 'fk_matricula_aluno',
--     N'DELETE FROM aluno WHERE id_aluno = 1'),
--    ('FK', 'Excluir disciplina com turmas e bloqueado', 'fk_turma_disciplina',
--     N'DELETE FROM disciplina WHERE id_disciplina = 1');
--
---- Regras das procedures (so se o apresentacao_mssql.sql ja tiver sido rodado)
--IF OBJECT_ID(N'sp_lancar_nota', N'P') IS NOT NULL
--    INSERT INTO @casos (grupo, teste, esperado, comando) VALUES
--        ('Procedure', 'sp_lancar_nota recusa matricula trancada', 'trancada',
--         N'EXEC sp_lancar_nota @id_matricula = 10, @tipo_avaliacao = ''A1'', @nota_obtida = 7.0'),
--        ('Procedure', 'sp_lancar_nota recusa matricula inexistente', 'nao encontrada',
--         N'EXEC sp_lancar_nota @id_matricula = 999, @tipo_avaliacao = ''A1'', @nota_obtida = 7.0');
--
--IF OBJECT_ID(N'sp_boletim_aluno', N'P') IS NOT NULL
--    INSERT INTO @casos (grupo, teste, esperado, comando) VALUES
--        ('Procedure', 'sp_boletim_aluno recusa RA inexistente', 'nao encontrado',
--         N'EXEC sp_boletim_aluno @ra = ''000000000''');
--
--DECLARE @i INT = 1,
--        @total INT = (SELECT COUNT(*) FROM @casos),
--        @grupo VARCHAR(20),
--        @teste VARCHAR(100),
--        @esperado VARCHAR(100),
--        @comando NVARCHAR(1000),
--        @obtido VARCHAR(400);
--
--WHILE @i <= @total
--BEGIN
--    SELECT @grupo = grupo, @teste = teste, @esperado = esperado, @comando = comando
--    FROM @casos
--    WHERE n = @i;
--
--    BEGIN TRY
--        BEGIN TRANSACTION;
--        EXEC sp_executesql @comando;
--        -- se chegou aqui, o banco aceitou o comando invalido
--        SET @obtido = 'Comando aceito (deveria ser recusado)';
--        ROLLBACK TRANSACTION;
--    END TRY
--    BEGIN CATCH
--        IF @@TRANCOUNT > 0
--            ROLLBACK TRANSACTION;
--        SET @obtido = CASE
--                          WHEN ERROR_MESSAGE() LIKE '%' + @esperado + '%' THEN @esperado
--                          ELSE LEFT(ERROR_MESSAGE(), 400)
--                      END;
--    END CATCH;
--
--    INSERT INTO @resultado (grupo, teste, esperado, obtido)
--    VALUES (@grupo, @teste, @esperado, @obtido);
--
--    SET @i = @i + 1;
--END;
--
---- CASCADE na pratica: ao apagar a matricula 1 (que tem 3 notas), as notas
---- devem sumir junto. Roda dentro de uma transacao desfeita no final.
--BEGIN TRANSACTION;
--    DELETE FROM matricula WHERE id_matricula = 1;
--    SET @obtido = (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM avaliacao WHERE id_matricula = 1);
--ROLLBACK TRANSACTION;
--
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--VALUES ('FK', 'CASCADE apaga as notas da matricula excluida', '0', @obtido);
--
---- =============================================================================
---- 4. RESULTADOS DAS CONSULTAS DA SECAO 3 (DQL)
---- =============================================================================
--
---- Consulta 1: matriculas de 2026.2 com frequencia < 75 ou reprovadas
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT 'Consulta 1', 'Alunos em risco em 2026.2', '3', CAST(COUNT(*) AS VARCHAR(10))
--FROM matricula m
--INNER JOIN turma t ON t.id_turma = m.id_turma
--WHERE t.semestre_letivo = '2026.2'
--  AND (m.percentual_frequencia < 75 OR m.status_matricula = 'Reprovado');
--
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT TOP 1 'Consulta 1', 'Menor frequencia e da Camila', 'Camila Rocha Santos - 40.00',
--       a.nome + ' - ' + CAST(m.percentual_frequencia AS VARCHAR(10))
--FROM matricula m
--INNER JOIN aluno a ON a.id_aluno = m.id_aluno
--INNER JOIN turma t ON t.id_turma = m.id_turma
--WHERE t.semestre_letivo = '2026.2'
--ORDER BY m.percentual_frequencia;
--
---- Consulta 2: todas as matriculas aparecem na visao unificada
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT 'Consulta 2', 'Linhas da visao aluno/disciplina/professor', '10', CAST(COUNT(*) AS VARCHAR(10))
--FROM aluno a
--INNER JOIN matricula m ON m.id_aluno = a.id_aluno
--INNER JOIN turma t ON t.id_turma = m.id_turma
--INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
--INNER JOIN professor p ON p.id_professor = t.id_professor;
--
---- Consulta 3: professor com maior carga em 2026.2
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT TOP 1 'Consulta 3', 'Maior carga horaria em 2026.2', 'Carlos Henrique Mendes - 2 turmas - 160h',
--       p.nome + ' - ' + CAST(COUNT(t.id_turma) AS VARCHAR(10)) + ' turmas - '
--       + CAST(SUM(d.carga_horaria) AS VARCHAR(10)) + 'h'
--FROM professor p
--INNER JOIN turma t ON t.id_professor = p.id_professor
--INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
--WHERE t.semestre_letivo = '2026.2'
--GROUP BY p.id_professor, p.nome
--ORDER BY SUM(d.carga_horaria) DESC;
--
---- Consulta 4: disciplinas de 2026.2 com media abaixo de 7
----   (a lista e montada com FOR XML PATH, porque o STRING_AGG so existe
----    a partir do SQL Server 2017)
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT 'Consulta 4', 'Disciplinas com media < 7',
--       'Engenharia de Software 4.50; Redes de Computadores 6.00',
--       STUFF((SELECT '; ' + d.nome_disciplina + ' '
--                     + CAST(CAST(AVG(av.nota_obtida) AS DECIMAL(4,2)) AS VARCHAR(10))
--              FROM disciplina d
--              INNER JOIN turma t ON t.id_disciplina = d.id_disciplina
--              INNER JOIN matricula m ON m.id_turma = t.id_turma
--              INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
--              WHERE t.semestre_letivo = '2026.2'
--              GROUP BY d.id_disciplina, d.nome_disciplina
--              HAVING AVG(av.nota_obtida) < 7
--              ORDER BY AVG(av.nota_obtida)
--              FOR XML PATH('')), 1, 2, '');
--
---- Consulta 5: disciplinas sem aluno em 2026.2
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT 'Consulta 5', 'Disciplinas sem aluno em 2026.2', 'IA501; SEG401',
--       STUFF((SELECT '; ' + d.codigo_disciplina
--              FROM disciplina d
--              LEFT JOIN turma t ON t.id_disciplina = d.id_disciplina AND t.semestre_letivo = '2026.2'
--              LEFT JOIN matricula m ON m.id_turma = t.id_turma
--              WHERE m.id_matricula IS NULL
--              ORDER BY d.codigo_disciplina
--              FOR XML PATH('')), 1, 2, '');
--
---- Consulta 6: situacao no semestre (2 aprovados, 2 por nota, 2 por frequencia)
--INSERT INTO @resultado (grupo, teste, esperado, obtido)
--SELECT 'Consulta 6', 'Situacao em 2026.2 (aprovado / nota / frequencia)', '2 / 2 / 2',
--       CAST(SUM(CASE WHEN situacao = 'Aprovado' THEN 1 ELSE 0 END) AS VARCHAR(10)) + ' / '
--       + CAST(SUM(CASE WHEN situacao = 'Reprovado por nota' THEN 1 ELSE 0 END) AS VARCHAR(10)) + ' / '
--       + CAST(SUM(CASE WHEN situacao = 'Reprovado por frequencia' THEN 1 ELSE 0 END) AS VARCHAR(10))
--FROM (SELECT CASE
--                 WHEN m.percentual_frequencia < 75 THEN 'Reprovado por frequencia'
--                 WHEN AVG(av.nota_obtida) < 7 THEN 'Reprovado por nota'
--                 ELSE 'Aprovado'
--             END AS situacao
--      FROM matricula m
--      INNER JOIN turma t ON t.id_turma = m.id_turma
--      INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
--      WHERE t.semestre_letivo = '2026.2'
--      GROUP BY m.id_matricula, m.percentual_frequencia) x;
--
---- =============================================================================
---- 5. VIEWS (so se o apresentacao_mssql.sql ja tiver sido rodado)
---- Os SELECTs ficam em EXEC para o arquivo compilar mesmo sem as views.
---- =============================================================================
--
--IF OBJECT_ID(N'vw_boletim', N'V') IS NOT NULL
--BEGIN
--    DECLARE @valor VARCHAR(100);
--
--    EXEC sp_executesql
--        N'SELECT @v = situacao FROM vw_boletim WHERE id_matricula = 10',
--        N'@v VARCHAR(100) OUTPUT', @v = @valor OUTPUT;
--    INSERT INTO @resultado (grupo, teste, esperado, obtido)
--    VALUES ('View', 'vw_boletim mostra a Camila como Trancado', 'Trancado', @valor);
--
--    EXEC sp_executesql
--        N'SELECT @v = CAST(COUNT(*) AS VARCHAR(10)) FROM vw_disciplinas_sem_alunos',
--        N'@v VARCHAR(100) OUTPUT', @v = @valor OUTPUT;
--    INSERT INTO @resultado (grupo, teste, esperado, obtido)
--    VALUES ('View', 'vw_disciplinas_sem_alunos lista 2 disciplinas', '2', @valor);
--END;
--
---- =============================================================================
---- 6. LIMPEZA: devolve os contadores de IDENTITY ao valor original
---- (no SQL Server, um INSERT recusado ou desfeito ainda consome o numero)
---- =============================================================================
--
--DECLARE @maximo INT;
--
--SELECT @maximo = MAX(id_professor) FROM professor;
--DBCC CHECKIDENT ('professor', RESEED, @maximo) WITH NO_INFOMSGS;
--SELECT @maximo = MAX(id_disciplina) FROM disciplina;
--DBCC CHECKIDENT ('disciplina', RESEED, @maximo) WITH NO_INFOMSGS;
--SELECT @maximo = MAX(id_aluno) FROM aluno;
--DBCC CHECKIDENT ('aluno', RESEED, @maximo) WITH NO_INFOMSGS;
--SELECT @maximo = MAX(id_turma) FROM turma;
--DBCC CHECKIDENT ('turma', RESEED, @maximo) WITH NO_INFOMSGS;
--SELECT @maximo = MAX(id_matricula) FROM matricula;
--DBCC CHECKIDENT ('matricula', RESEED, @maximo) WITH NO_INFOMSGS;
--SELECT @maximo = MAX(id_avaliacao) FROM avaliacao;
--DBCC CHECKIDENT ('avaliacao', RESEED, @maximo) WITH NO_INFOMSGS;
--
---- =============================================================================
---- 7. RELATORIO
---- =============================================================================
--
--SELECT n, grupo, teste, esperado, obtido,
--       CASE WHEN esperado = obtido THEN 'OK' ELSE 'FALHOU' END AS resultado
--FROM @resultado
--ORDER BY n;
--
--SELECT COUNT(*) AS total_testes,
--       SUM(CASE WHEN esperado = obtido THEN 1 ELSE 0 END) AS ok,
--       SUM(CASE WHEN esperado = obtido THEN 0 ELSE 1 END) AS falhou
--FROM @resultado;
--GO
