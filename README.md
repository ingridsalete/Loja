# LojaTudo — Atividade Prática de Banco de Dados

Projeto acadêmico conforme o enunciado do Prof. Cláudio Neves (curso Técnico de Ciência de Dados).

## Entregáveis
- `diagramas/modelos_oltp_olap.pdf`: DER OLTP normalizado e esquema estrela OLAP.
- `sql/01_estrutura_seguranca.sql`: schemas staging e dw, tabelas, chaves e usuários.
- `sql/02_etl.sql`: importação dos CSVs, TRIM, UPPER, tratamento de nulos/datas e INSERT SELECT.
- `sql/03_consultas_negocio.sql`: as cinco consultas solicitadas.
- `dados/`: quatro arquivos CSV **fictícios**, criados para demonstrar o projeto.
- `resultados/resultados_exemplo.txt`: resultados calculados a partir dos dados fictícios, **não são prints do banco**.

## Como executar no PostgreSQL
1. Crie um banco chamado `lojatudo` (`CREATE DATABASE lojatudo;`).
2. No terminal, na pasta raiz do projeto, execute:
   `psql -U postgres -d lojatudo -f sql/01_estrutura_seguranca.sql`
3. Altere as senhas de exemplo no script antes de executar em qualquer ambiente real.
4. Importe e execute o ETL com:
   `psql -U postgres -d lojatudo -f sql/02_etl.sql`
5. Execute as análises com:
   `psql -U postgres -d lojatudo -f sql/03_consultas_negocio.sql`
6. No DBeaver, rode cada consulta e salve **capturas reais das respostas** para completar o requisito de prints do professor.

**Observação:** o comando `\\copy` é específico do `psql`; para executar pelo DBeaver, importe cada CSV em sua tabela `staging.*_raw` usando o assistente de importação e execute somente o trecho SQL a partir de `BEGIN;`.

**Limites:** este pacote não foi executado em um servidor PostgreSQL nesta sessão. Os dados e resultados são ilustrativos. O enunciado menciona cinco fases, mas o PDF recebido descreve apenas as fases 1 a 4.
