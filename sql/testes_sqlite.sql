-- =============================================================================
-- Projeto: EducaTech - Testes automatizados do banco (SQLite)
-- Disciplina: Banco de Dados - Trabalho A3 (UNA)
-- SGBD: SQLite 3.16 ou superior
--
-- Como usar: rode primeiro o educatech.sql e depois este arquivo, no mesmo
-- banco. O resultado final e uma tabela com uma linha por teste, mostrando o
-- valor esperado, o valor obtido e OK ou FALHOU, e uma linha de resumo.
--
-- O arquivo nao altera os dados: as linhas recusadas nao entram, as linhas
-- de teste que entram sao apagadas e os contadores de AUTOINCREMENT voltam
-- ao valor original no final. Pode ser executado quantas vezes quiser.
--
-- Como o SQLite nao tem TRY/CATCH, os testes de restricao usam dois truques:
--   * CHECK, UNIQUE e NOT NULL: INSERT OR IGNORE. Se a restricao funcionar,
--     a linha e descartada e changes() retorna 0.
--   * FOREIGN KEY: a verificacao e adiada (defer_foreign_keys) e a linha
--     invalida aparece em pragma_foreign_key_check. Depois ela e apagada.
-- =============================================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS temp.resultado;
CREATE TEMP TABLE resultado (
    n        INTEGER PRIMARY KEY,
    grupo    TEXT,
    teste    TEXT,
    esperado TEXT,
    obtido   TEXT
);

-- =============================================================================
-- 1. ESTRUTURA E CARGA DE DADOS
-- =============================================================================

INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Estrutura', 'As 6 tabelas existem', '6',
       (SELECT COUNT(*) FROM sqlite_master WHERE type = 'table'
          AND name IN ('professor', 'disciplina', 'aluno', 'turma', 'matricula', 'avaliacao'));

INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Estrutura', 'Verificacao de FK ligada (PRAGMA foreign_keys)', '1',
       (SELECT foreign_keys FROM pragma_foreign_keys);

INSERT INTO resultado (grupo, teste, esperado, obtido) VALUES
    ('Dados', 'Registros em professor',  '6',  (SELECT COUNT(*) FROM professor)),
    ('Dados', 'Registros em disciplina', '7',  (SELECT COUNT(*) FROM disciplina)),
    ('Dados', 'Registros em aluno',      '8',  (SELECT COUNT(*) FROM aluno)),
    ('Dados', 'Registros em turma',      '8',  (SELECT COUNT(*) FROM turma)),
    ('Dados', 'Registros em matricula',  '10', (SELECT COUNT(*) FROM matricula)),
    ('Dados', 'Registros em avaliacao',  '12', (SELECT COUNT(*) FROM avaliacao)),
    ('Dados', 'Total de registros',      '51',
        (SELECT (SELECT COUNT(*) FROM professor) + (SELECT COUNT(*) FROM disciplina)
              + (SELECT COUNT(*) FROM aluno) + (SELECT COUNT(*) FROM turma)
              + (SELECT COUNT(*) FROM matricula) + (SELECT COUNT(*) FROM avaliacao))),
    ('Dados', 'Nenhuma FK quebrada nos dados', '0',
        (SELECT COUNT(*) FROM pragma_foreign_key_check)),
    ('Dados', 'Nenhuma nota em matricula trancada', '0',
        (SELECT COUNT(*) FROM avaliacao av
         INNER JOIN matricula m ON m.id_matricula = av.id_matricula
         WHERE m.status_matricula = 'Trancado'));

-- =============================================================================
-- 2. RESTRICOES QUE DEVEM RECUSAR DADOS (esperado: 0 linhas inseridas)
-- Cada INSERT difere de uma linha valida apenas no campo testado.
-- =============================================================================

INSERT OR IGNORE INTO professor (matricula_docente, nome, titulacao, email)
VALUES ('DOC9999999', 'Teste', 'Graduado', 'teste.prof@educatech.edu.br');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_professor_titulacao recusa ''Graduado''', '0', changes();

INSERT OR IGNORE INTO professor (matricula_docente, nome, titulacao, email)
VALUES ('DOC9999999', 'Teste', 'Mestre', 'carlos.mendes@educatech.edu.br');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'uq_professor_email recusa e-mail repetido', '0', changes();

INSERT OR IGNORE INTO disciplina (codigo_disciplina, nome_disciplina, carga_horaria)
VALUES ('TST999', 'Teste', 0);
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_disciplina_carga_horaria recusa carga 0', '0', changes();

INSERT OR IGNORE INTO disciplina (codigo_disciplina, nome_disciplina, carga_horaria)
VALUES ('BD101', 'Teste', 40);
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'uq_disciplina_codigo_disciplina recusa codigo repetido', '0', changes();

INSERT OR IGNORE INTO aluno (ra, nome, cpf, email, data_ingresso)
VALUES ('999999999', 'Teste', '123', 'teste.aluno@educatech.edu.br', '2026-01-01');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_aluno_cpf recusa CPF com 3 digitos', '0', changes();

INSERT OR IGNORE INTO aluno (ra, nome, cpf, email, data_ingresso)
VALUES ('202510001', 'Teste', '99999999999', 'teste.aluno@educatech.edu.br', '2026-01-01');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'uq_aluno_ra recusa RA repetido', '0', changes();

INSERT OR IGNORE INTO aluno (ra, nome, cpf, email, data_ingresso)
VALUES ('999999999', 'Teste', '10120230301', 'teste.aluno@educatech.edu.br', '2026-01-01');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'uq_aluno_cpf recusa CPF repetido', '0', changes();

INSERT OR IGNORE INTO aluno (ra, nome, cpf, email, data_ingresso)
VALUES ('999999999', 'Teste', '99999999999', NULL, '2026-01-01');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'NOT NULL recusa aluno sem e-mail', '0', changes();

INSERT OR IGNORE INTO turma (id_disciplina, id_professor, semestre_letivo, turno, sala)
VALUES (7, 6, '2026.2', 'Dia', 'Sala 999');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_turma_turno recusa ''Dia''', '0', changes();

INSERT OR IGNORE INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula)
VALUES (8, 5, '2026-08-10', 120, 'Cursando');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_matricula_percentual_frequencia recusa 120%', '0', changes();

INSERT OR IGNORE INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula)
VALUES (8, 5, '2026-08-10', 90, 'Formado');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_matricula_status_matricula recusa ''Formado''', '0', changes();

INSERT OR IGNORE INTO matricula (id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula)
VALUES (1, 3, '2026-08-10', 90, 'Cursando');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'uq_matricula_aluno_turma recusa aluno duas vezes na turma', '0', changes();

INSERT OR IGNORE INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento)
VALUES (4, 'A2', 11, '2026-11-20');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_avaliacao_nota_obtida recusa nota 11', '0', changes();

INSERT OR IGNORE INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento)
VALUES (4, 'A2', -1, '2026-11-20');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_avaliacao_nota_obtida recusa nota -1', '0', changes();

INSERT OR IGNORE INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento)
VALUES (4, 'A4', 8, '2026-11-20');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'ck_avaliacao_tipo_avaliacao recusa ''A4''', '0', changes();

INSERT OR IGNORE INTO avaliacao (id_matricula, tipo_avaliacao, nota_obtida, data_lancamento)
VALUES (1, 'A1', 8, '2026-11-20');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Restricao', 'uq_avaliacao_matricula_tipo recusa A1 repetida', '0', changes();

-- =============================================================================
-- 3. CHAVES ESTRANGEIRAS
-- =============================================================================

-- 3.1 Referencia para registro inexistente (esperado: 1 violacao detectada)
SAVEPOINT teste_fk;
PRAGMA defer_foreign_keys = ON;

INSERT INTO turma (id_turma, id_disciplina, id_professor, semestre_letivo, turno, sala)
VALUES (9001, 7, 999, '2026.2', 'Noite', 'Sala 999');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'FK', 'fk_turma_professor detecta professor inexistente', '1',
       (SELECT COUNT(*) FROM pragma_foreign_key_check('turma'));
DELETE FROM turma WHERE id_turma = 9001;

INSERT INTO matricula (id_matricula, id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula)
VALUES (9001, 999, 5, '2026-08-10', 90, 'Cursando');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'FK', 'fk_matricula_aluno detecta aluno inexistente', '1',
       (SELECT COUNT(*) FROM pragma_foreign_key_check('matricula'));
DELETE FROM matricula WHERE id_matricula = 9001;

INSERT INTO avaliacao (id_avaliacao, id_matricula, tipo_avaliacao, nota_obtida, data_lancamento)
VALUES (9001, 999, 'A1', 8, '2026-11-20');
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'FK', 'fk_avaliacao_matricula detecta matricula inexistente', '1',
       (SELECT COUNT(*) FROM pragma_foreign_key_check('avaliacao'));
DELETE FROM avaliacao WHERE id_avaliacao = 9001;

RELEASE teste_fk;

-- 3.2 Regras de exclusao declaradas no esquema
--     (o RESTRICT do SQLite gera erro imediato, que nao da para capturar
--      sem TRY/CATCH; por isso aqui se confere a regra declarada)
INSERT INTO resultado (grupo, teste, esperado, obtido) VALUES
    ('FK', 'turma -> professor e ON DELETE RESTRICT', 'RESTRICT',
        (SELECT on_delete FROM pragma_foreign_key_list('turma') WHERE "table" = 'professor')),
    ('FK', 'matricula -> aluno e ON DELETE RESTRICT', 'RESTRICT',
        (SELECT on_delete FROM pragma_foreign_key_list('matricula') WHERE "table" = 'aluno')),
    ('FK', 'avaliacao -> matricula e ON DELETE CASCADE', 'CASCADE',
        (SELECT on_delete FROM pragma_foreign_key_list('avaliacao') WHERE "table" = 'matricula'));

-- 3.3 CASCADE na pratica: matricula de teste com uma nota; ao apagar a
--     matricula, a nota deve sumir junto (esperado: 0 notas restantes)
INSERT INTO matricula (id_matricula, id_aluno, id_turma, data_matricula, percentual_frequencia, status_matricula)
VALUES (9002, 8, 5, '2026-08-10', 90, 'Cursando');
INSERT INTO avaliacao (id_avaliacao, id_matricula, tipo_avaliacao, nota_obtida, data_lancamento)
VALUES (9002, 9002, 'A1', 8, '2026-11-20');
DELETE FROM matricula WHERE id_matricula = 9002;
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'FK', 'CASCADE apaga as notas da matricula excluida', '0',
       (SELECT COUNT(*) FROM avaliacao WHERE id_matricula = 9002);

-- =============================================================================
-- 4. RESULTADOS DAS CONSULTAS DA SECAO 3 (DQL)
-- =============================================================================

-- Consulta 1: matriculas de 2026.2 com frequencia < 75 ou reprovadas
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 1', 'Alunos em risco em 2026.2', '3', COUNT(*)
FROM matricula m
INNER JOIN turma t ON t.id_turma = m.id_turma
WHERE t.semestre_letivo = '2026.2'
  AND (m.percentual_frequencia < 75 OR m.status_matricula = 'Reprovado');

INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 1', 'Menor frequencia e da Camila', 'Camila Rocha Santos - 40.0',
       a.nome || ' - ' || printf('%.1f', m.percentual_frequencia)
FROM matricula m
INNER JOIN aluno a ON a.id_aluno = m.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
WHERE t.semestre_letivo = '2026.2'
ORDER BY m.percentual_frequencia
LIMIT 1;

-- Consulta 2: todas as matriculas aparecem na visao unificada
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 2', 'Linhas da visao aluno/disciplina/professor', '10', COUNT(*)
FROM aluno a
INNER JOIN matricula m ON m.id_aluno = a.id_aluno
INNER JOIN turma t ON t.id_turma = m.id_turma
INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
INNER JOIN professor p ON p.id_professor = t.id_professor;

-- Consulta 3: professor com maior carga em 2026.2
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 3', 'Maior carga horaria em 2026.2', 'Carlos Henrique Mendes - 2 turmas - 160h',
       nome || ' - ' || total_turmas || ' turmas - ' || carga || 'h'
FROM (SELECT p.nome, COUNT(t.id_turma) AS total_turmas, SUM(d.carga_horaria) AS carga
      FROM professor p
      INNER JOIN turma t ON t.id_professor = p.id_professor
      INNER JOIN disciplina d ON d.id_disciplina = t.id_disciplina
      WHERE t.semestre_letivo = '2026.2'
      GROUP BY p.id_professor, p.nome
      ORDER BY carga DESC
      LIMIT 1);

-- Consulta 4: disciplinas de 2026.2 com media abaixo de 7
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 4', 'Disciplinas com media < 7', 'Engenharia de Software 4.5; Redes de Computadores 6.0',
       group_concat(nome_disciplina || ' ' || printf('%.1f', media), '; ')
FROM (SELECT d.nome_disciplina, AVG(av.nota_obtida) AS media
      FROM disciplina d
      INNER JOIN turma t ON t.id_disciplina = d.id_disciplina
      INNER JOIN matricula m ON m.id_turma = t.id_turma
      INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
      WHERE t.semestre_letivo = '2026.2'
      GROUP BY d.id_disciplina, d.nome_disciplina
      HAVING AVG(av.nota_obtida) < 7
      ORDER BY media);

-- Consulta 5: disciplinas sem aluno em 2026.2
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 5', 'Disciplinas sem aluno em 2026.2', 'IA501; SEG401',
       group_concat(codigo_disciplina, '; ')
FROM (SELECT d.codigo_disciplina
      FROM disciplina d
      LEFT JOIN turma t ON t.id_disciplina = d.id_disciplina AND t.semestre_letivo = '2026.2'
      LEFT JOIN matricula m ON m.id_turma = t.id_turma
      WHERE m.id_matricula IS NULL
      ORDER BY d.codigo_disciplina);

-- Consulta 6: situacao no semestre (2 aprovados, 2 por nota, 2 por frequencia)
INSERT INTO resultado (grupo, teste, esperado, obtido)
SELECT 'Consulta 6', 'Situacao em 2026.2 (aprovado / nota / frequencia)', '2 / 2 / 2',
       SUM(situacao = 'Aprovado') || ' / ' || SUM(situacao = 'Reprovado por nota')
       || ' / ' || SUM(situacao = 'Reprovado por frequencia')
FROM (SELECT CASE
                 WHEN m.percentual_frequencia < 75 THEN 'Reprovado por frequencia'
                 WHEN AVG(av.nota_obtida) < 7 THEN 'Reprovado por nota'
                 ELSE 'Aprovado'
             END AS situacao
      FROM matricula m
      INNER JOIN turma t ON t.id_turma = m.id_turma
      INNER JOIN avaliacao av ON av.id_matricula = m.id_matricula
      WHERE t.semestre_letivo = '2026.2'
      GROUP BY m.id_matricula, m.percentual_frequencia);

-- =============================================================================
-- 5. LIMPEZA: devolve os contadores de AUTOINCREMENT ao valor original
-- =============================================================================

UPDATE sqlite_sequence
SET seq = CASE name
              WHEN 'professor'  THEN (SELECT MAX(id_professor)  FROM professor)
              WHEN 'disciplina' THEN (SELECT MAX(id_disciplina) FROM disciplina)
              WHEN 'aluno'      THEN (SELECT MAX(id_aluno)      FROM aluno)
              WHEN 'turma'      THEN (SELECT MAX(id_turma)      FROM turma)
              WHEN 'matricula'  THEN (SELECT MAX(id_matricula)  FROM matricula)
              WHEN 'avaliacao'  THEN (SELECT MAX(id_avaliacao)  FROM avaliacao)
              ELSE seq
          END;

-- =============================================================================
-- 6. RELATORIO
-- =============================================================================

SELECT n, grupo, teste, esperado, obtido,
       CASE WHEN esperado = obtido THEN 'OK' ELSE 'FALHOU' END AS resultado
FROM resultado
ORDER BY n;

SELECT COUNT(*) AS total_testes,
       SUM(esperado = obtido) AS ok,
       SUM(esperado <> obtido OR obtido IS NULL) AS falhou
FROM resultado;
