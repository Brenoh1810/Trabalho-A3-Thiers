-- =============================================================================
-- TRABALHO PRATICO A3 - BANCO DE DADOS · EducaTech
-- Objetos extras para a apresentacao: VIEWS e STORED PROCEDURES (SQL Server)
--
-- Rodar DEPOIS de educatech_mssql.sql (usa o banco educatech).
-- Requer SQL Server 2016 SP1 ou superior (CREATE OR ALTER).
--
-- Integrantes:
--   Breno Henrique Barbosa Correia     - RA 32517400
--   Bento Ramalho Botelho              - RA 325119554
--   Carlos Gabriel Claudino de Souza   - RA 325131028
--   Gabriel de Souza Ribeiro           - RA 32514596
--
-- Conteudo:
--   Views:      vw_boletim, vw_carga_professor, vw_ocupacao_turma,
--               vw_disciplinas_sem_alunos
--   Procedures: sp_boletim_aluno, sp_reprovados_semestre,
--               sp_lancar_nota, sp_fechar_semestre
--   Roteiro de demonstracao no final (as procedures que alteram dados
--   rodam dentro de uma transacao desfeita com ROLLBACK).
-- =============================================================================

USE educatech;
GO

-- =============================================================================
-- VIEWS
-- =============================================================================

-- -----------------------------------------------------------------------------
-- vw_boletim: uma linha por matricula, com media, frequencia e situacao.
-- LEFT JOIN em avaliacao para mostrar tambem quem ainda nao tem nota.
-- Ordem da situacao: trancado > frequencia < 75 > sem nota > media < 7 > aprovado.
-- -----------------------------------------------------------------------------
CREATE OR ALTER VIEW vw_boletim AS
SELECT m.id_matricula,
       a.ra,
       a.nome AS aluno,
       d.codigo_disciplina,
       d.nome_disciplina,
       p.nome AS professor,
       t.semestre_letivo,
       m.percentual_frequencia,
       COUNT(av.id_avaliacao) AS qtd_avaliacoes,
       CAST(AVG(av.nota_obtida) AS DECIMAL(4,2)) AS media,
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
GO

-- -----------------------------------------------------------------------------
-- vw_carga_professor: turmas e carga horaria de cada professor por semestre.
-- -----------------------------------------------------------------------------
CREATE OR ALTER VIEW vw_carga_professor AS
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
GO

-- -----------------------------------------------------------------------------
-- vw_ocupacao_turma: alunos matriculados (sem contar trancados) e media por turma.
-- -----------------------------------------------------------------------------
CREATE OR ALTER VIEW vw_ocupacao_turma AS
SELECT t.id_turma,
       d.nome_disciplina,
       p.nome AS professor,
       t.semestre_letivo,
       t.turno,
       t.sala,
       COUNT(DISTINCT CASE WHEN m.status_matricula <> 'Trancado' THEN m.id_matricula END) AS alunos_ativos,
       CAST(AVG(av.nota_obtida) AS DECIMAL(4,2)) AS media_turma
FROM turma t
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
INNER JOIN professor p ON p.id_professor = t.id_professor
LEFT JOIN matricula m ON m.id_turma = t.id_turma
LEFT JOIN avaliacao av ON av.id_matricula = m.id_matricula
GROUP BY t.id_turma, d.nome_disciplina, p.nome, t.semestre_letivo, t.turno, t.sala;
GO

-- -----------------------------------------------------------------------------
-- vw_disciplinas_sem_alunos: disciplinas sem matricula no semestre corrente (2026.2).
-- -----------------------------------------------------------------------------
CREATE OR ALTER VIEW vw_disciplinas_sem_alunos AS
SELECT d.codigo_disciplina,
       d.nome_disciplina,
       CASE WHEN COUNT(t.id_turma) = 0 THEN 'Sem turma aberta'
            ELSE 'Turma aberta sem alunos' END AS motivo
FROM disciplina d
LEFT JOIN turma t ON t.id_disciplina = d.id_disciplina AND t.semestre_letivo = '2026.2'
LEFT JOIN matricula m ON m.id_turma = t.id_turma
GROUP BY d.id_disciplina, d.codigo_disciplina, d.nome_disciplina
HAVING COUNT(m.id_matricula) = 0;
GO

-- =============================================================================
-- STORED PROCEDURES
-- =============================================================================

-- -----------------------------------------------------------------------------
-- sp_boletim_aluno: historico completo de um aluno, buscado pelo RA.
-- Exemplo: EXEC sp_boletim_aluno @ra = '202510002';
-- -----------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE sp_boletim_aluno
    @ra VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM aluno WHERE ra = @ra)
        THROW 50001, 'Aluno nao encontrado para o RA informado.', 1;

    SELECT semestre_letivo, codigo_disciplina, nome_disciplina, professor,
           qtd_avaliacoes, media, percentual_frequencia, situacao
    FROM vw_boletim
    WHERE ra = @ra
    ORDER BY semestre_letivo, nome_disciplina;
END;
GO

-- -----------------------------------------------------------------------------
-- sp_reprovados_semestre: alunos reprovados (por nota ou frequencia) em um
-- semestre. Sem parametro, usa o semestre corrente.
-- Exemplo: EXEC sp_reprovados_semestre;  EXEC sp_reprovados_semestre '2026.1';
-- -----------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE sp_reprovados_semestre
    @semestre_letivo VARCHAR(6) = '2026.2'
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ra, aluno, nome_disciplina, media, percentual_frequencia, situacao
    FROM vw_boletim
    WHERE semestre_letivo = @semestre_letivo
      AND situacao IN ('Reprovado por nota', 'Reprovado por frequencia')
    ORDER BY situacao, aluno;
END;
GO

-- -----------------------------------------------------------------------------
-- sp_lancar_nota: lanca (ou corrige) a nota de uma avaliacao.
-- Regras: a matricula precisa existir e nao pode estar trancada; se ja existir
-- nota daquele tipo, ela e atualizada; a faixa de 0 a 10 e garantida pelo CHECK.
-- Exemplo: EXEC sp_lancar_nota @id_matricula = 4, @tipo_avaliacao = 'A2', @nota_obtida = 8.5;
-- -----------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE sp_lancar_nota
    @id_matricula INT,
    @tipo_avaliacao CHAR(2),
    @nota_obtida DECIMAL(4,2),
    @data_lancamento DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM matricula WHERE id_matricula = @id_matricula)
        THROW 50002, 'Matricula nao encontrada.', 1;

    IF EXISTS (SELECT 1 FROM matricula
               WHERE id_matricula = @id_matricula
                 AND status_matricula = 'Trancado')
        THROW 50003, 'Nao e possivel lancar nota em matricula trancada.', 1;

    SET @data_lancamento = COALESCE(@data_lancamento, CAST(GETDATE() AS DATE));

    IF EXISTS (SELECT 1 FROM avaliacao
               WHERE id_matricula = @id_matricula
                 AND tipo_avaliacao = @tipo_avaliacao)
        UPDATE avaliacao
        SET nota_obtida = @nota_obtida,
            data_lancamento = @data_lancamento
        WHERE id_matricula = @id_matricula
          AND tipo_avaliacao = @tipo_avaliacao;
    ELSE
        INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento)
        VALUES (@id_matricula, @tipo_avaliacao, @nota_obtida, @data_lancamento);

    SELECT tipo_avaliacao, nota_obtida, data_lancamento
    FROM avaliacao
    WHERE id_matricula = @id_matricula
    ORDER BY tipo_avaliacao;
END;
GO

-- -----------------------------------------------------------------------------
-- sp_fechar_semestre: encerra um semestre, trocando o status das matriculas
-- 'Cursando' para 'Aprovado' ou 'Reprovado' conforme media (>= 7) e
-- frequencia (>= 75). Matriculas sem nota continuam 'Cursando'.
-- Exemplo: EXEC sp_fechar_semestre @semestre_letivo = '2026.2';
-- -----------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE sp_fechar_semestre
    @semestre_letivo VARCHAR(6)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE m
    SET status_matricula = CASE
            WHEN m.percentual_frequencia < 75 OR n.media < 7 THEN 'Reprovado'
            ELSE 'Aprovado'
        END
    FROM matricula m
    INNER JOIN turma t ON t.id_turma = m.id_turma
    INNER JOIN (SELECT id_matricula, AVG(nota_obtida) AS media
                FROM avaliacao
                GROUP BY id_matricula) n ON n.id_matricula = m.id_matricula
    WHERE t.semestre_letivo = @semestre_letivo
      AND m.status_matricula = 'Cursando';

    SELECT aluno, nome_disciplina, media, percentual_frequencia, status_matricula
    FROM vw_boletim
    WHERE semestre_letivo = @semestre_letivo
    ORDER BY status_matricula, aluno;
END;
GO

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
GO

-- 6. Procedure de consulta: historico do Bruno pelo RA
EXEC sp_boletim_aluno @ra = '202510002';

-- 7. Procedure de consulta: reprovados no semestre corrente e no anterior
EXEC sp_reprovados_semestre;
EXEC sp_reprovados_semestre @semestre_letivo = '2026.1';

-- 8. Regra de negocio: tentar lancar nota em matricula trancada
--    (a matricula 10, da Camila, esta trancada; deve mostrar o erro 50003)
BEGIN TRY
    EXEC sp_lancar_nota @id_matricula = 10, @tipo_avaliacao = 'A1', @nota_obtida = 7.0;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS erro, ERROR_MESSAGE() AS mensagem;
END CATCH;

-- 9. Procedures que alteram dados, dentro de uma transacao desfeita no final:
--    lanca a A2 do Bruno (media sobe de 5.5 para 7.25) e fecha o semestre 2026.2
BEGIN TRANSACTION;
    EXEC sp_lancar_nota @id_matricula = 5, @tipo_avaliacao = 'A2', @nota_obtida = 9.0;
    EXEC sp_fechar_semestre @semestre_letivo = '2026.2';
ROLLBACK TRANSACTION;

-- Depois do ROLLBACK os dados voltam ao original
SELECT aluno, nome_disciplina, media, status_matricula
FROM vw_boletim
WHERE id_matricula = 5;
