-- =============================================================================
-- TRABALHO PRATICO A3 - BANCO DE DADOS · EducaTech
-- Objetos extras para a apresentacao: VIEWS (SQLite3)
--
-- Rodar DEPOIS de educatech.sql, no mesmo banco:
--   sqlite3 educatech.db < educatech.sql
--   sqlite3 educatech.db < apresentacao_sqlite.sql
--
-- O SQLite nao tem stored procedures; elas existem so na versao SQL Server
-- (apresentacao_mssql.sql). As views abaixo sao identicas nas duas versoes.
--
-- Integrantes:
--   Breno Henrique Barbosa Correia     - RA 32517400
--   Bento Ramalho Botelho              - RA 325119554
--   Carlos Gabriel Claudino de Souza   - RA 325131028
--   Gabriel de Souza Ribeiro           - RA 32514596
-- =============================================================================

PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS vw_boletim;
DROP VIEW IF EXISTS vw_carga_professor;
DROP VIEW IF EXISTS vw_ocupacao_turma;
DROP VIEW IF EXISTS vw_disciplinas_sem_alunos;

-- -----------------------------------------------------------------------------
-- vw_boletim: uma linha por matricula, com media, frequencia e situacao.
-- LEFT JOIN em avaliacao para mostrar tambem quem ainda nao tem nota.
-- Ordem da situacao: trancado > frequencia < 75 > sem nota > media < 7 > aprovado.
-- -----------------------------------------------------------------------------
CREATE VIEW vw_boletim AS
SELECT m.id_matricula,
       a.ra,
       a.nome AS aluno,
       d.codigo_disciplina,
       d.nome_disciplina,
       p.nome AS professor,
       t.semestre_letivo,
       m.percentual_frequencia,
       COUNT(av.id_avaliacao) AS qtd_avaliacoes,
       ROUND(AVG(av.nota_obtida), 2) AS media,
       m.status_matricula,
       CASE
           WHEN m.status_matricula = 'Trancado' THEN 'Trancado'
           WHEN m.percentual_frequencia < 75 THEN 'Reprovado por frequencia'
           WHEN COUNT(av.id_avaliacao) = 0 THEN 'Sem notas'
           WHEN AVG(av.nota_obtida) < 7 THEN 'Reprovado por nota'
           ELSE 'Aprovado'
       END AS situacao
FROM matricula m
INNER JOIN aluno a ON a.id_aluno = m.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
INNER JOIN professor p ON p.id_professor = t.id_professor
LEFT JOIN avaliacao av ON av.id_matricula = m.id_matricula
GROUP BY m.id_matricula, a.ra, a.nome, d.codigo_disciplina, d.nome_disciplina,
         p.nome, t.semestre_letivo, m.percentual_frequencia, m.status_matricula;

-- -----------------------------------------------------------------------------
-- vw_carga_professor: turmas e carga horaria de cada professor por semestre.
-- -----------------------------------------------------------------------------
CREATE VIEW vw_carga_professor AS
SELECT p.id_professor,
       p.nome AS professor,
       p.titulacao,
       t.semestre_letivo,
       COUNT(t.id_turma) AS total_turmas,
       SUM(d.carga_horaria) AS carga_horaria_total
FROM professor p
INNER JOIN turma t ON t.id_professor = p.id_professor
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
GROUP BY p.id_professor, p.nome, p.titulacao, t.semestre_letivo;

-- -----------------------------------------------------------------------------
-- vw_ocupacao_turma: alunos matriculados (sem contar trancados) e media por turma.
-- -----------------------------------------------------------------------------
CREATE VIEW vw_ocupacao_turma AS
SELECT t.id_turma,
       d.nome_disciplina,
       p.nome AS professor,
       t.semestre_letivo,
       t.turno,
       t.sala,
       COUNT(DISTINCT CASE WHEN m.status_matricula <> 'Trancado' THEN m.id_matricula END) AS alunos_ativos,
       ROUND(AVG(av.nota_obtida), 2) AS media_turma
FROM turma t
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
INNER JOIN professor p ON p.id_professor = t.id_professor
LEFT JOIN matricula m ON m.id_turma = t.id_turma
LEFT JOIN avaliacao av ON av.id_matricula = m.id_matricula
GROUP BY t.id_turma, d.nome_disciplina, p.nome, t.semestre_letivo, t.turno, t.sala;

-- -----------------------------------------------------------------------------
-- vw_disciplinas_sem_alunos: disciplinas sem matricula no semestre corrente (2026.2).
-- -----------------------------------------------------------------------------
CREATE VIEW vw_disciplinas_sem_alunos AS
SELECT d.codigo_disciplina,
       d.nome_disciplina,
       CASE WHEN COUNT(t.id_turma) = 0 THEN 'Sem turma aberta'
            ELSE 'Turma aberta sem alunos' END AS motivo
FROM disciplina d
LEFT JOIN turma t ON t.id_disciplina = d.id_disciplina AND t.semestre_letivo = '2026.2'
LEFT JOIN matricula m ON m.id_turma = t.id_turma
GROUP BY d.id_disciplina, d.codigo_disciplina, d.nome_disciplina
HAVING COUNT(m.id_matricula) = 0;

-- =============================================================================
-- ROTEIRO DE DEMONSTRACAO
-- =============================================================================

-- 1. Boletim completo do semestre corrente
SELECT aluno, nome_disciplina, media, percentual_frequencia, situacao
FROM vw_boletim
WHERE semestre_letivo = '2026.2'
ORDER BY situacao, aluno;

-- 2. Historico de um aluno (Bruno: reprovado em 2026.1, cursando em 2026.2)
SELECT semestre_letivo, nome_disciplina, media, percentual_frequencia, situacao
FROM vw_boletim
WHERE ra = '202510002'
ORDER BY semestre_letivo;

-- 3. Professor com maior carga horaria em turmas ativas
SELECT professor, titulacao, total_turmas, carga_horaria_total
FROM vw_carga_professor
WHERE semestre_letivo = '2026.2'
ORDER BY carga_horaria_total DESC;

-- 4. Ocupacao das turmas ativas
SELECT nome_disciplina, professor, turno, sala, alunos_ativos, media_turma
FROM vw_ocupacao_turma
WHERE semestre_letivo = '2026.2'
ORDER BY alunos_ativos DESC, nome_disciplina;

-- 5. Disciplinas sem alunos no semestre corrente
SELECT * FROM vw_disciplinas_sem_alunos;
