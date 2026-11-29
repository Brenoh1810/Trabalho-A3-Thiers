# Modelagem (Breno)

| Arquivo | Conteúdo | Status |
|---|---|---|
| [der.md](der.md) | DER (diagrama Mermaid) e cardinalidades | Pronto |
| [esquema-logico.md](esquema-logico.md) | Tabelas, colunas, tipos SQLite, PK, FK e constraints | Pronto |
| [modelagem.pdf](modelagem.pdf) | PDF final (entregável 1): DER conceitual, modelo lógico, dicionário de dados e memorial de normalização | Pronto |
| [pdf/](pdf/) | Fonte do PDF: `modelagem.html` e os diagramas gerados por `gerar_diagramas.py` | — |

Qualquer mudança de nome de coluna tem que ser feita aqui primeiro e avisada ao grupo, porque o DDL, o DML e as consultas dependem destes nomes.

Para regerar o PDF depois de mudar algo: rode `python pdf/gerar_diagramas.py` e imprima `pdf/modelagem.html` em PDF (Edge ou Chrome, A4, sem cabeçalho e rodapé).
