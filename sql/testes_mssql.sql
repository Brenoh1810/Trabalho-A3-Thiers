-- =============================================================================
-- Projeto: EducaTech - Testes automatizados do banco (SQL Server)
-- Disciplina: Banco de Dados - Trabalho A3 (UNA)
-- SGBD: SQL Server 2016 SP1 ou superior
--
-- Como usar: rode primeiro o educatech_mssql.sql. Se o apresentacao_mssql.sql
-- tambem tiver sido rodado, os testes das views e procedures entram juntos;
-- se nao, eles sao pulados. O resultado final e uma tabela com uma linha por
-- teste (esperado, obtido, OK ou FALHOU) e uma linha de resumo.
--
-- O arquivo nao altera os dados: cada comando que deveria ser recusado roda
-- dentro de uma transacao desfeita com ROLLBACK, e no final os contadores de
-- IDENTITY voltam ao valor original. Pode ser executado quantas vezes quiser.
-- =============================================================================

USE educatech;
GO

SET NOCOUNT ON;

DECLARE @resultado TABLE (
    n        INT IDENTITY(1,1),
    grupo    VARCHAR(20),
    teste    VARCHAR(100),
    esperado VARCHAR(100),
    obtido   VARCHAR(400)
);

-- =============================================================================
-- 1. ESTRUTURA E CARGA DE DADOS
-- =============================================================================

INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT 'Estrutura', 'As 6 tabelas existem', '6', CAST(COUNT(*) AS VARCHAR(10))
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
  AND TABLE_NAME IN ('professor', 'disciplina', 'aluno', 'turma', 'matricula', 'avaliacao');

INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT 'Estrutura', 'Todas as FKs ativas e confiaveis', '0', CAST(COUNT(*) AS VARCHAR(10))
FROM sys.foreign_keys
WHERE is_disabled = 1 OR is_not_trusted = 1;

INSERT INTO @resultado (grupo, teste, esperado, obtido) VALUES
    ('Dados', 'Registros em professor',  '6',  (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM professor)),
    ('Dados', 'Registros em disciplina', '7',  (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM disciplina)),
    ('Dados', 'Registros em aluno',      '8',  (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM aluno)),
    ('Dados', 'Registros em turma',      '8',  (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM turma)),
    ('Dados', 'Registros em matricula',  '10', (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM matricula)),
    ('Dados', 'Registros em avaliacao',  '12', (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM avaliacao)),
    ('Dados', 'Total de registros',      '51',
        CAST((SELECT COUNT(*) FROM professor) + (SELECT COUNT(*) FROM disciplina)
           + (SELECT COUNT(*) FROM aluno) + (SELECT COUNT(*) FROM turma)
           + (SELECT COUNT(*) FROM matricula) + (SELECT COUNT(*) FROM avaliacao) AS VARCHAR(10))),
    ('Dados', 'Nenhuma nota em matricula trancada', '0',
        (SELECT CAST(COUNT(*) AS VARCHAR(10))
         FROM avaliacao av
         INNER JOIN matricula m ON m.id_matricula = av.id_matricula
         WHERE m.status_matricula = 'Trancado'));

-- =============================================================================
-- 2 e 3. COMANDOS QUE DEVEM SER RECUSADOS
-- Cada linha e um comando invalido e o nome da restricao (ou trecho da
-- mensagem) que deve aparecer no erro. O laco roda cada comando dentro de
-- TRY/CATCH e de uma transacao desfeita no final.
-- Cada INSERT difere de uma linha valida apenas no campo testado.
-- =============================================================================

DECLARE @casos TABLE (
    n        INT IDENTITY(1,1),
    grupo    VARCHAR(20),
    teste    VARCHAR(100),
    esperado VARCHAR(100),
    comando  NVARCHAR(1000)
);

INSERT INTO @casos (grupo, teste, esperado, comando) VALUES
    -- CHECK, UNIQUE e NOT NULL
    ('Restricao', 'Titulacao ''Graduado'' e recusada', 'ck_professor_titulacao',
     N'INSERT INTO professor (matricula_docente, nome, titulacao, email) VALUES (''DOC9999999'', ''Teste'', ''Graduado'', ''teste.prof@educatech.edu.br'')'),
    ('Restricao', 'E-mail de professor repetido e recusado', 'uq_professor_email',
     N'INSERT INTO professor (matricula_docente, nome, titulacao, email) VALUES (''DOC9999999'', ''Teste'', ''Mestre'', ''carlos.mendes@educatech.edu.br'')'),
    ('Restricao', 'Carga horaria 0 e recusada', 'ck_disciplina_carga_horaria',
     N'INSERT INTO disciplina (codigo_disciplina, nome_disciplina, carga_horaria) VALUES (''TST999'', ''Teste'', 0)'),
    ('Restricao', 'Codigo de disciplina repetido e recusado', 'uq_disciplina_codigo_disciplina',
     N'INSERT INTO disciplina (codigo_disciplina, nome_disciplina, carga_horaria) VALUES (''BD101'', ''Teste'', 40)'),
    ('Restricao', 'CPF com 3 digitos e recusado', 'ck_aluno_cpf',
     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''999999999'', ''Teste'', ''123'', ''teste.aluno@educatech.edu.br'', ''2026-01-01'')'),
    ('Restricao', 'CPF com letras e recusado', 'ck_aluno_cpf',
     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''999999999'', ''Teste'', ''1234567890A'', ''teste.aluno@educatech.edu.br'', ''2026-01-01'')'),
    ('Restricao', 'RA repetido e recusado', 'uq_aluno_ra',
     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''202510001'', ''Teste'', ''99999999999'', ''teste.aluno@educatech.edu.br'', ''2026-01-01'')'),
    ('Restricao', 'CPF repetido e recusado', 'uq_aluno_cpf',
     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''999999999'', ''Teste'', ''10120230301'', ''teste.aluno@educatech.edu.br'', ''2026-01-01'')'),
    ('Restricao', 'Aluno sem e-mail e recusado (NOT NULL)', 'email',
     N'INSERT INTO aluno (ra, nome, cpf, email, data_ingresso) VALUES (''999999999'', ''Teste'', ''99999999999'', NULL, ''2026-01-01'')'),
    ('Restricao', 'Turno ''Dia'' e recusado', 'ck_turma_turno',
     N'INSERT INTO turma (id_disciplina, id_professor, semestre_letivo, turno, sala) VALUES (7, 6, ''2026.2'', ''Dia'', ''Sala 999'')'),
    ('Restricao', 'Frequencia de 120% e recusada', 'ck_matricula_percentual_frequencia',
     N'INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES (8, 5, ''2026-08-10'', 120, ''Cursando'')'),
    ('Restricao', 'Status ''Formado'' e recusado', 'ck_matricula_status_matricula',
     N'INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES (8, 5, ''2026-08-10'', 90, ''Formado'')'),
    ('Restricao', 'Aluno duas vezes na mesma turma e recusado', 'uq_matricula_aluno_turma',
     N'INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES (1, 3, ''2026-08-10'', 90, ''Cursando'')'),
    ('Restricao', 'Nota 11 e recusada', 'ck_avaliacao_nota_obtida',
     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (4, ''A2'', 11, ''2026-11-20'')'),
    ('Restricao', 'Nota -1 e recusada', 'ck_avaliacao_nota_obtida',
     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (4, ''A2'', -1, ''2026-11-20'')'),
    ('Restricao', 'Avaliacao ''A4'' e recusada', 'ck_avaliacao_tipo_avaliacao',
     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (4, ''A4'', 8, ''2026-11-20'')'),
    ('Restricao', 'A1 repetida na mesma matricula e recusada', 'uq_avaliacao_matricula_tipo',
     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (1, ''A1'', 8, ''2026-11-20'')'),
    -- Chaves estrangeiras: referencia para registro inexistente
    ('FK', 'Turma com professor inexistente e recusada', 'fk_turma_professor',
     N'INSERT INTO turma (id_disciplina, id_professor, semestre_letivo, turno, sala) VALUES (7, 999, ''2026.2'', ''Noite'', ''Sala 999'')'),
    ('FK', 'Matricula com aluno inexistente e recusada', 'fk_matricula_aluno',
     N'INSERT INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula) VALUES (999, 5, ''2026-08-10'', 90, ''Cursando'')'),
    ('FK', 'Nota em matricula inexistente e recusada', 'fk_avaliacao_matricula',
     N'INSERT INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento) VALUES (999, ''A1'', 8, ''2026-11-20'')'),
    -- Chaves estrangeiras: exclusao bloqueada (ON DELETE NO ACTION)
    ('FK', 'Excluir professor com turmas e bloqueado', 'fk_turma_professor',
     N'DELETE FROM professor WHERE id_professor = 1'),
    ('FK', 'Excluir aluno com matriculas e bloqueado', 'fk_matricula_aluno',
     N'DELETE FROM aluno WHERE id_aluno = 1'),
    ('FK', 'Excluir disciplina com turmas e bloqueado', 'fk_turma_disciplina',
     N'DELETE FROM disciplina WHERE id_disciplina = 1');

-- Regras das procedures (so se o apresentacao_mssql.sql ja tiver sido rodado)
IF OBJECT_ID(N'sp_lancar_nota', N'P') IS NOT NULL
    INSERT INTO @casos (grupo, teste, esperado, comando) VALUES
        ('Procedure', 'sp_lancar_nota recusa matricula trancada', 'trancada',
         N'EXEC sp_lancar_nota @id_matricula = 10, @tipo_avaliacao = ''A1'', @nota_obtida = 7.0'),
        ('Procedure', 'sp_lancar_nota recusa matricula inexistente', 'nao encontrada',
         N'EXEC sp_lancar_nota @id_matricula = 999, @tipo_avaliacao = ''A1'', @nota_obtida = 7.0');

IF OBJECT_ID(N'sp_boletim_aluno', N'P') IS NOT NULL
    INSERT INTO @casos (grupo, teste, esperado, comando) VALUES
        ('Procedure', 'sp_boletim_aluno recusa RA inexistente', 'nao encontrado',
         N'EXEC sp_boletim_aluno @ra = ''000000000''');

DECLARE @i INT = 1,
        @total INT = (SELECT COUNT(*) FROM @casos),
        @grupo VARCHAR(20),
        @teste VARCHAR(100),
        @esperado VARCHAR(100),
        @comando NVARCHAR(1000),
        @obtido VARCHAR(400);

WHILE @i <= @total
BEGIN
    SELECT @grupo = grupo, @teste = teste, @esperado = esperado, @comando = comando
    FROM @casos
    WHERE n = @i;

    BEGIN TRY
        BEGIN TRANSACTION;
        EXEC sp_executesql @comando;
        -- se chegou aqui, o banco aceitou o comando invalido
        SET @obtido = 'Comando aceito (deveria ser recusado)';
        ROLLBACK TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @obtido = CASE
                          WHEN ERROR_MESSAGE() LIKE '%' + @esperado + '%' THEN @esperado
                          ELSE LEFT(ERROR_MESSAGE(), 400)
                      END;
    END CATCH;

    INSERT INTO @resultado (grupo, teste, esperado, obtido)
    VALUES (@grupo, @teste, @esperado, @obtido);

    SET @i = @i + 1;
END;

-- CASCADE na pratica: ao apagar a matricula 1 (que tem 3 notas), as notas
-- devem sumir junto. Roda dentro de uma transacao desfeita no final.
BEGIN TRANSACTION;
    DELETE FROM matricula WHERE id_matricula = 1;
    SET @obtido = (SELECT CAST(COUNT(*) AS VARCHAR(10)) FROM avaliacao WHERE id_matricula = 1);
ROLLBACK TRANSACTION;

INSERT INTO @resultado (grupo, teste, esperado, obtido)
VALUES ('FK', 'CASCADE apaga as notas da matricula excluida', '0', @obtido);

-- =============================================================================
-- 4. RESULTADOS DAS CONSULTAS DA SECAO 3 (DQL)
-- =============================================================================

-- Consulta 1: matriculas de 2026.2 com frequencia < 75 ou reprovadas
INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 1', 'Alunos em risco em 2026.2', '3', CAST(COUNT(*) AS VARCHAR(10))
FROM matricula m
INNER JOIN turma t ON t.id_turma = m.id_turma
WHERE t.semestre_letivo = '2026.2'
  AND (m.percentual_frequencia < 75 OR m.status_matricula = 'Reprovado');

INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT TOP 1 'Consulta 1', 'Menor frequencia e da Camila', 'Camila Rocha Santos - 40.00',
       a.nome + ' - ' + CAST(m.percentual_frequencia AS VARCHAR(10))
FROM matricula m
INNER JOIN aluno a ON a.id_aluno = m.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
WHERE t.semestre_letivo = '2026.2'
ORDER BY m.percentual_frequencia;

-- Consulta 2: todas as matriculas aparecem na visao unificada
INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 2', 'Linhas da visao aluno/disciplina/professor', '10', CAST(COUNT(*) AS VARCHAR(10))
FROM aluno a
INNER JOIN matricula m ON m.id_aluno = a.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
INNER JOIN professor p ON p.id_professor = t.id_professor;

-- Consulta 3: professor com maior carga em 2026.2
INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT TOP 1 'Consulta 3', 'Maior carga horaria em 2026.2', 'Carlos Henrique Mendes - 2 turmas - 160h',
       p.nome + ' - ' + CAST(COUNT(t.id_turma) AS VARCHAR(10)) + ' turmas - '
       + CAST(SUM(d.carga_horaria) AS VARCHAR(10)) + 'h'
FROM professor p
INNER JOIN turma t ON t.id_professor = p.id_professor
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
WHERE t.semestre_letivo = '2026.2'
GROUP BY p.id_professor, p.nome
ORDER BY SUM(d.carga_horaria) DESC;

-- Consulta 4: disciplinas de 2026.2 com media abaixo de 7
--   (a lista e montada com FOR XML PATH, porque o STRING_AGG so existe
--    a partir do SQL Server 2017)
INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 4', 'Disciplinas com media < 7',
       'Engenharia de Software 4.50; Redes de Computadores 6.00',
       STUFF((SELECT '; ' + d.nome_disciplina + ' '
                     + CAST(CAST(AVG(av.nota_obtida) AS DECIMAL(4,2)) AS VARCHAR(10))
              FROM disciplina d
              INNER JOIN turma t ON t.id_disciplina = d.id_disciplina
              INNER JOIN matricula m ON m.id_turma = t.id_turma
              INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
              WHERE t.semestre_letivo = '2026.2'
              GROUP BY d.id_disciplina, d.nome_disciplina
              HAVING AVG(av.nota_obtida) < 7
              ORDER BY AVG(av.nota_obtida)
              FOR XML PATH('')), 1, 2, '');

-- Consulta 5: disciplinas sem aluno em 2026.2
INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 5', 'Disciplinas sem aluno em 2026.2', 'IA501; SEG401',
       STUFF((SELECT '; ' + d.codigo_disciplina
              FROM disciplina d
              LEFT JOIN turma t ON t.id_disciplina = d.id_disciplina AND t.semestre_letivo = '2026.2'
              LEFT JOIN matricula m ON m.id_turma = t.id_turma
              WHERE m.id_matricula IS NULL
              ORDER BY d.codigo_disciplina
              FOR XML PATH('')), 1, 2, '');

-- Consulta 6: situacao no semestre (2 aprovados, 2 por nota, 2 por frequencia)
INSERT INTO @resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 6', 'Situacao em 2026.2 (aprovado / nota / frequencia)', '2 / 2 / 2',
       CAST(SUM(CASE WHEN situacao = 'Aprovado' THEN 1 ELSE 0 END) AS VARCHAR(10)) + ' / '
       + CAST(SUM(CASE WHEN situacao = 'Reprovado por nota' THEN 1 ELSE 0 END) AS VARCHAR(10)) + ' / '
       + CAST(SUM(CASE WHEN situacao = 'Reprovado por frequencia' THEN 1 ELSE 0 END) AS VARCHAR(10))
FROM (SELECT CASE
                 WHEN m.percentual_frequencia < 75 THEN 'Reprovado por frequencia'
                 WHEN AVG(av.nota_obtida) < 7 THEN 'Reprovado por nota'
                 ELSE 'Aprovado'
             END AS situacao
      FROM matricula m
      INNER JOIN turma t ON t.id_turma = m.id_turma
      INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
      WHERE t.semestre_letivo = '2026.2'
      GROUP BY m.id_matricula, m.percentual_frequencia) x;

-- =============================================================================
-- 5. VIEWS (so se o apresentacao_mssql.sql ja tiver sido rodado)
-- Os SELECTs ficam em EXEC para o arquivo compilar mesmo sem as views.
-- =============================================================================

IF OBJECT_ID(N'vw_boletim', N'V') IS NOT NULL
BEGIN
    DECLARE @valor VARCHAR(100);

    EXEC sp_executesql
        N'SELECT @v = situacao FROM vw_boletim WHERE id_matricula = 10',
        N'@v VARCHAR(100) OUTPUT', @v = @valor OUTPUT;
    INSERT INTO @resultado (grupo, teste, esperado, obtido)
    VALUES ('View', 'vw_boletim mostra a Camila como Trancado', 'Trancado', @valor);

    EXEC sp_executesql
        N'SELECT @v = CAST(COUNT(*) AS VARCHAR(10)) FROM vw_disciplinas_sem_alunos',
        N'@v VARCHAR(100) OUTPUT', @v = @valor OUTPUT;
    INSERT INTO @resultado (grupo, teste, esperado, obtido)
    VALUES ('View', 'vw_disciplinas_sem_alunos lista 2 disciplinas', '2', @valor);
END;

-- =============================================================================
-- 6. LIMPEZA: devolve os contadores de IDENTITY ao valor original
-- (no SQL Server, um INSERT recusado ou desfeito ainda consome o numero)
-- =============================================================================

DECLARE @maximo INT;

SELECT @maximo = MAX(id_professor) FROM professor;
DBCC CHECKIDENT ('professor', RESEED, @maximo) WITH NO_INFOMSGS;
SELECT @maximo = MAX(id_disciplina) FROM disciplina;
DBCC CHECKIDENT ('disciplina', RESEED, @maximo) WITH NO_INFOMSGS;
SELECT @maximo = MAX(id_aluno) FROM aluno;
DBCC CHECKIDENT ('aluno', RESEED, @maximo) WITH NO_INFOMSGS;
SELECT @maximo = MAX(id_turma) FROM turma;
DBCC CHECKIDENT ('turma', RESEED, @maximo) WITH NO_INFOMSGS;
SELECT @maximo = MAX(id_matricula) FROM matricula;
DBCC CHECKIDENT ('matricula', RESEED, @maximo) WITH NO_INFOMSGS;
SELECT @maximo = MAX(id_avaliacao) FROM avaliacao;
DBCC CHECKIDENT ('avaliacao', RESEED, @maximo) WITH NO_INFOMSGS;

-- =============================================================================
-- 7. RELATORIO
-- =============================================================================

SELECT n, grupo, teste, esperado, obtido,
       CASE WHEN esperado = obtido THEN 'OK' ELSE 'FALHOU' END AS resultado
FROM @resultado
ORDER BY n;

SELECT COUNT(*) AS total_testes,
       SUM(CASE WHEN esperado = obtido THEN 1 ELSE 0 END) AS ok,
       SUM(CASE WHEN esperado = obtido THEN 0 ELSE 1 END) AS falhou
FROM @resultado;
GO
