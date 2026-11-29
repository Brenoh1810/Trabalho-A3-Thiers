-- =============================================================
-- Trabalho A3 - Banco de Dados
-- Centro Universitario UNA
-- Professores: Thiers Hofman / Gustavo Fernandes
-- Aluno: Gabriel de Souza Ribeiro - RA 32515696
-- Sistema: EducaTech (Gestao Academica - Opcao C)
-- SGBD: SQLite3
-- Data: 29/11/2026
-- Descricao: consultas analiticas (DQL) do sistema EducaTech
-- Semestre corrente: '2026.2'
-- =============================================================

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
