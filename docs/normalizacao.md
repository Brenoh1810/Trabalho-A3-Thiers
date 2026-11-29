# Memorial de Normalização — EducaTech

**Projeto Integrador A3 · Banco de Dados**  
**Cenário:** Opção C — Sistema de Gestão Acadêmica "EducaTech"  
**Responsável:** Carlos

---

## Visão Geral do Esquema Relacional Analisado

O modelo lógico do sistema **EducaTech** é composto por seis relações normalizadas até a Terceira Forma Normal (3FN):

* `professor` (**id_professor**, matricula_docente, nome, titulacao, email, telefone)
* `disciplina` (**id_disciplina**, codigo_disciplina, nome_disciplina, carga_horaria, ementa)
* `turma` (**id_turma**, *id_disciplina*, *id_professor*, semestre_letivo, turno, sala)
* `aluno` (**id_aluno**, ra, nome, cpf, email, data_ingresso)
* `matricula` (**id_matricula**, *id_aluno*, *id_turma*, data_matricula, percentual_frequencia, status_matricula)
* `avaliacao` (**id_avaliacao**, *id_matricula*, tipo_avaliacao, nota_obtida, data_lancamento)

*(Legenda: **negrito** = Chave Primária; *itálico* = Chave Estrangeira).*

---

## 1. Primeira Forma Normal (1FN)

> **Critério técnico:** Uma relação está na 1FN se, e somente se, todos os seus atributos contêm apenas valores atômicos (indivisíveis) e escalares, inexistindo grupos repetitivos, vetores ou atributos multivalorados aninhados em uma mesma tupla.

### Aplicação e Justificativa no Modelo EducaTech

1. **Eliminação de grupos repetitivos de avaliações (`avaliacao`):**  
   Em um modelo não normalizado (0FN), as notas de um estudante em uma turma poderiam ser armazenadas como colunas repetitivas na própria tabela `matricula` (`nota_a1`, `nota_a2`, `nota_a3`) ou em um campo multivalorado de texto (`"8.0; 8.5; 9.0"`). Esse desenho violaria a 1FN ao criar um vetor de tamanho fixo/variável dentro da linha e dificultaria agregações como `AVG(nota_obtida)`.  
   **Solução aplicada:** Extração das avaliações para a entidade própria `avaliacao` (relacionamento `1:N` com `matricula`), em que cada tupla armazena atomicamente um único lançamento (`tipo_avaliacao`, `nota_obtida`, `data_lancamento`).

2. **Atomicidade escalar dos atributos cadastrais (`professor`, `aluno`, `disciplina`, `turma`):**
   * **Identificadores e documentos:** `cpf`, `ra`, `matricula_docente` e `codigo_disciplina` armazenam valores únicos e indivisíveis.
   * **Contatos:** Cada docente e estudante possui um único atributo escalar `email` e `telefone`, evitando listas separadas por vírgula.
   * **Nomes e datas:** Os campos `nome` e `nome_disciplina` são mantidos inteiros como cadeias escalares de texto, pois os requisitos funcionais do sistema não demandam filtragem isolada por prenome ou sobrenome. Datas (`data_ingresso`, `data_matricula`, `data_lancamento`) seguem o padrão atômico ISO `AAAA-MM-DD`, e `semestre_letivo` identifica atomicamente o período (`'2026.2'`).

---

## 2. Segunda Forma Normal (2FN)

> **Critério técnico:** Uma relação está na 2FN se está na 1FN e todo atributo não-chave é total e funcionalmente dependente de toda a chave primária (e de toda chave candidata composta), eliminando dependências parciais.

### Aplicação e Justificativa no Modelo EducaTech

1. **Análise das entidades com chave simples (`professor`, `disciplina`, `aluno`, `turma`):**  
   Todas possuem chave primária simples (`id_professor`, `id_disciplina`, `id_aluno`, `id_turma`). Como não há chave composta, não existe possibilidade estrutural de dependência parcial, garantindo conformidade imediata com a 2FN.

2. **Análise da entidade associativa `matricula`:**  
   Além da chave substituta `id_matricula`, a tabela possui a chave candidata composta `(id_aluno, id_turma)` garantida pela restrição `UNIQUE (id_aluno, id_turma)`, que resolve o relacionamento `N:N` entre `aluno` e `turma`.
   * **Atributos dependentes da chave completa:** `data_matricula`, `percentual_frequencia` e `status_matricula` dependem simultaneamente do par `(id_aluno, id_turma)`, pois representam o vínculo específico de um determinado aluno em uma determinada oferta de turma.
   * **Remoção de dependências parciais:** Nenhum atributo exclusivo do aluno (`nome`, `ra`, `cpf`) ou exclusivo da turma (`semestre_letivo`, `turno`, `sala`) foi replicado em `matricula`, evitando dependência parcial sobre apenas `id_aluno` ou apenas `id_turma`.

3. **Análise da entidade `avaliacao`:**  
   Possui a chave primária `id_avaliacao` e a chave candidata composta `(id_matricula, tipo_avaliacao)` imposta por `UNIQUE (id_matricula, tipo_avaliacao)`.
   * Os atributos não-chave `nota_obtida` e `data_lancamento` dependem integralmente da combinação da matrícula com o tipo específico da prova (`'A1'`, `'A2'` ou `'A3'`), e não apenas de `id_matricula` isoladamente.

---

## 3. Terceira Forma Normal (3FN)

> **Critério técnico:** Uma relação está na 3FN se está na 2FN e nenhum atributo não-chave depende transitivamente de uma chave primária ou candidata (ou seja, não há dependências funcionais do tipo $X \rightarrow Y \rightarrow Z$, onde $Y$ e $Z$ são atributos não-chave).

### Aplicação e Justificativa no Modelo EducaTech

1. **Separação entre `turma`, `disciplina` e `professor`:**  
   Caso os dados da disciplina ou do docente fossem armazenados dentro de `turma`, haveria dependências transitivas:
   * `id_turma` $\rightarrow$ `id_disciplina` $\rightarrow$ `{codigo_disciplina, nome_disciplina, carga_horaria, ementa}`
   * `id_turma` $\rightarrow$ `id_professor` $\rightarrow$ `{matricula_docente, nome, titulacao, email, telefone}`  
   **Solução aplicada:** `turma` mantém apenas as chaves estrangeiras `id_disciplina` e `id_professor` acompanhadas dos atributos próprios da oferta (`semestre_letivo`, `turno`, `sala`), eliminando redundâncias e anomalias de atualização (como ter de alterar a carga horária de uma disciplina ou a titulação de um professor em múltiplas linhas de turma).

2. **Separação entre `matricula`, `aluno` e `turma`:**  
   A entidade associativa `matricula` referencia apenas `id_aluno` e `id_turma`, impedindo transitividades como `id_matricula` $\rightarrow$ `id_aluno` $\rightarrow$ `{ra, nome, cpf, email}` ou `id_matricula` $\rightarrow$ `id_turma` $\rightarrow$ `{semestre_letivo, sala}`.

3. **Independência de `status_matricula`:**  
   O atributo `status_matricula` (`'Cursando'`, `'Aprovado'`, `'Reprovado'`, `'Trancado'`) registra a situação administrativa oficial do vínculo na secretaria acadêmica (incluindo estados não deriváveis de notas ou frequência, como `'Cursando'` e `'Trancado'`), mantendo dependência funcional direta apenas sobre `id_matricula`.

---

## Resumo de Conformidade

| Tabela | Chave Primária | Chaves Candidatas / Únicas | 1FN | 2FN | 3FN |
| :--- | :--- | :--- | :---: | :---: | :---: |
| `professor` | `id_professor` | `matricula_docente`, `email` | Atende | Atende | Atende |
| `disciplina` | `id_disciplina` | `codigo_disciplina` | Atende | Atende | Atende |
| `aluno` | `id_aluno` | `ra`, `cpf`, `email` | Atende | Atende | Atende |
| `turma` | `id_turma` | — | Atende | Atende | Atende |
| `matricula` | `id_matricula` | `(id_aluno, id_turma)` | Atende | Atende | Atende |
| `avaliacao` | `id_avaliacao` | `(id_matricula, tipo_avaliacao)` | Atende | Atende | Atende |