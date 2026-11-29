-- =============================================================
-- EducaTech · DML (INSERT)
-- Responsável: Carlos
-- Depende de: sql/01_ddl.sql (Bento) e esquema lógico (Breno)
-- Padrões: docs/decisoes-iniciais.md
-- =============================================================

PRAGMA foreign_keys = ON;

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
