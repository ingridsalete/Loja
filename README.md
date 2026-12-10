<div align="center">

# 🛍️ LojaTudo
### Projeto de Banco de Dados • ETL • Data Warehouse

**Curso Técnico em Ciência de Dados**  
**Componente:** Armazenamento, Manipulação e Transformação de Dados  
**Professor:** Cláudio Neves

<<<<<<< HEAD
=======
`PostgreSQL` · `SQL` · `ETL` · `Modelagem OLTP` · `Star Schema` · `Análise de Dados`

</div>

---

## 📌 Sobre o projeto

A **LojaTudo** é uma empresa fictícia que precisa organizar informações de clientes, produtos e vendas, originalmente armazenadas em arquivos CSV com diferenças de formatação e possíveis inconsistências.

Este projeto apresenta uma solução de **engenharia de dados**: estruturação dos dados, transformação e carga em um **Data Warehouse**, seguida de consultas SQL para apoiar decisões comerciais.

### 🎯 Objetivos

- Representar o sistema de vendas com um **modelo OLTP normalizado**.
- Construir um **modelo dimensional OLAP em estrela**.
- Criar tabelas, relacionamentos e controles de acesso no PostgreSQL.
- Desenvolver um fluxo **ETL (Extração, Transformação e Carga)** em SQL.
- Responder a cinco perguntas estratégicas sobre o desempenho das vendas.

## 🧩 Modelagem dos dados

### Modelo OLTP

O modelo transacional organiza os dados nas entidades **Cliente**, **Pedido**, **Item_Pedido** e **Produto**. Os relacionamentos representam quais clientes realizam pedidos e quais produtos compõem cada pedido.

### Modelo OLAP — Esquema estrela

O Data Warehouse utiliza a tabela central **`Fato_Vendas`**, relacionada a três dimensões:

| Tabela | Finalidade |
| --- | --- |
| `dw.fato_vendas` | Registra os itens vendidos, suas quantidades e valores. |
| `dw.dim_cliente` | Identifica os clientes e suas cidades. |
| `dw.dim_produto` | Identifica produtos e categorias. |
| `dw.dim_tempo` | Permite análises por dia, mês, ano e trimestre. |

**Granularidade:** cada registro da tabela fato corresponde a um produto em um pedido.

📄 **Diagramas:** [`diagramas/modelos_oltp_olap.pdf`](diagramas/modelos_oltp_olap.pdf)

## ⚙️ Etapas do desenvolvimento

**01 — Modelagem:** criação do DER transacional e do esquema estrela para análise de vendas.

**02 — Implementação e segurança:** criação dos schemas `staging` e `dw`, definição de chaves e restrições e configuração dos perfis `user_etl` (escrita) e `user_analista` (leitura).

**03 — Processo ETL:** importação dos CSVs para `staging`, padronização de textos e cidades, tratamento de datas e valores e carga das dimensões e da tabela fato.

**04 — Análise de negócio:** elaboração de consultas SQL com `JOIN`, `GROUP BY`, `SUM`, `HAVING` e subconsultas.

## 📊 Perguntas de negócio

1. Qual foi o faturamento total da loja por mês e ano?
2. Quais são os cinco produtos mais vendidos em quantidade e quanto geraram em receita?
3. Qual é a média de gasto por cliente, agrupada por cidade, considerando apenas clientes com mais de uma compra?
4. Qual categoria teve o maior crescimento de vendas no último trimestre em comparação com o anterior?
5. Quais clientes estão cadastrados, mas nunca realizaram compras?

As consultas estão em [`sql/03_consultas_negocio.sql`](sql/03_consultas_negocio.sql).

## 📂 Organização do repositório

```text
LojaTudo_Projeto/
├── dados/
│   ├── clientes.csv
│   ├── produtos.csv
│   ├── pedidos.csv
│   └── itens_pedido.csv
├── diagramas/
│   └── modelos_oltp_olap.pdf
├── sql/
│   ├── 01_estrutura_seguranca.sql
│   ├── 02_etl.sql
│   └── 03_consultas_negocio.sql
├── resultados/
│   └── resultados_exemplo.txt
└── README.md
```

## 🚀 Como executar

**Pré-requisitos:** PostgreSQL, acesso a um usuário administrador e terminal com `psql`. O DBeaver é opcional para visualizar e executar consultas.

Na pasta raiz do projeto, crie o banco:

```bash
psql -U postgres -c "CREATE DATABASE lojatudo;"
```

Depois execute os scripts na ordem:

```bash
psql -U postgres -d lojatudo -f sql/01_estrutura_seguranca.sql
psql -U postgres -d lojatudo -f sql/02_etl.sql
psql -U postgres -d lojatudo -f sql/03_consultas_negocio.sql
```

> **No DBeaver:** execute o primeiro script, importe os quatro CSVs para as tabelas correspondentes do schema `staging` e rode o segundo script a partir de `BEGIN;`. O comando `\copy` funciona no `psql`, não diretamente no editor SQL do DBeaver.

> **Segurança:** altere as senhas de exemplo definidas em `01_estrutura_seguranca.sql` antes de executar o script em um ambiente real. Nunca publique credenciais pessoais.

## 🧪 Base de demonstração e resultados

Os arquivos CSV do repositório constituem uma **base fictícia de demonstração**, criada para permitir o desenvolvimento e a reprodução das consultas, já que a atividade não disponibilizou uma base original.

O arquivo [`resultados/resultados_exemplo.txt`](resultados/resultados_exemplo.txt) apresenta resultados calculados a partir dessa base. Para documentar a execução efetiva no PostgreSQL, as consultas podem ser executadas no DBeaver e registradas em capturas de tela.

## 🛠️ Tecnologias

- **PostgreSQL:** armazenamento, integridade e consultas SQL.
- **DBeaver:** administração e exploração do banco de dados.
- **SQL:** definição da estrutura, transformações e análises.
- **GitHub:** versionamento e apresentação do projeto.

---

<div align="center">

**LojaTudo — Da organização dos dados à análise de vendas.**

*Atividade prática acadêmica • Técnico em Ciência de Dados*

</div>
>>>>>>> db2fa6a (Melhoria da apresentação do README)
