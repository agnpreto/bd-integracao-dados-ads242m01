# Parte 1: Documentação do processo de importação

## Ferramenta utilizada

Para a implantação do banco de dados e a integração dos dados,
foram utilizadas as seguintes ferramentas:

- PostgreSQL 19: sistema gerenciador de banco de dados.
- pgAdmin 4: administração do banco e execução de consultas SQL.
- Visual Studio Code: desenvolvimento e edição dos scripts.
- Python: tratamento e importação dos dados.
- Pandas: leitura e manipulação dos dados da planilha.
- Openpyxl: leitura do arquivo Excel.
- Psycopg2: conexão entre Python e PostgreSQL.
- Git e GitHub: controle de versão do projeto.

### Configuração do ambiente

| Parâmetro | Configuração |
| --- | --- |
| SGBD | PostgreSQL 19 |
| Host | localhost |
| Porta | 5433 |
| Banco de dados | integracao_dados |
| Usuário | postgres |
| Autenticação | Senha informada durante a execução ou variável de ambiente |

A porta 5433 foi utilizada porque a porta padrão 5432
já estava ocupada no ambiente de desenvolvimento.

## Estrutura da planilha

O arquivo base_teste.xlsx possui cinco abas, contendo
informações sobre fornecedores, produtos, pedidos de compra,
entradas de mercadorias e vendas.

| Aba | Coluna | Tipo | Observação |
| --- | --- | --- | --- |
| fornecedor | idfornecedor | VARCHAR | Identificador alfanumérico |
| fornecedor | razao_social | VARCHAR | Razão social do fornecedor |
| produtos_filial | filial_id | INTEGER | Identificador da filial |
| produtos_filial | idproduto | VARCHAR | Importado como produto_id |
| produtos_filial | descricao | VARCHAR | Descrição do produto |
| produtos_filial | estoque | DOUBLE PRECISION | Quantidade em estoque |
| produtos_filial | preco_unitario | DOUBLE PRECISION | Preço unitário |
| produtos_filial | preco_compra | DOUBLE PRECISION | Preço de compra |
| produtos_filial | preco_venda | DOUBLE PRECISION | Preço de venda |
| produtos_filial | idfornecedor | VARCHAR | Identificador do fornecedor |
| pedido_compra | pedido_id | DOUBLE PRECISION | Identificador do pedido |
| pedido_compra | data_pedido | DATE | Data do pedido |
| pedido_compra | item | DOUBLE PRECISION | Item do pedido |
| pedido_compra | produto_id | VARCHAR | Identificador do produto |
| pedido_compra | descricao_produto | VARCHAR | Descrição do produto |
| pedido_compra | ordem_compra | DOUBLE PRECISION | Identificador da ordem de compra |
| pedido_compra | qtde_pedida | DOUBLE PRECISION | Quantidade solicitada |
| pedido_compra | filial_id | INTEGER | Identificador da filial |
| pedido_compra | data_entrega | DATE | Data de entrega |
| pedido_compra | qtde_entregue | DOUBLE PRECISION | Quantidade entregue |
| pedido_compra | preco_compra | DOUBLE PRECISION | Preço de compra |
| pedido_compra | fornecedor_id | INTEGER | Identificador numérico |
| entradas_mercadoria | data_entrada | DATE | Data de recebimento |
| entradas_mercadoria | nro_nfe | VARCHAR | Número da nota fiscal |
| entradas_mercadoria | item | DOUBLE PRECISION | Item da entrada |
| entradas_mercadoria | produto_id | VARCHAR | Identificador do produto |
| entradas_mercadoria | descricao_produto | VARCHAR | Descrição do produto |
| entradas_mercadoria | ordem_compra | DOUBLE PRECISION | Referência à ordem de compra |
| entradas_mercadoria | qtde_recebida | DOUBLE PRECISION | Quantidade recebida |
| entradas_mercadoria | filial_id | INTEGER | Identificador da filial |
| entradas_mercadoria | custo_unitario | NUMERIC(12,4) | Custo unitário |
| venda | venda_id | BIGINT | Identificador da venda |
| venda | data_emissao | DATE | Data da venda |
| venda | horariomov | VARCHAR | Horário da movimentação |
| venda | produto_id | VARCHAR | Identificador do produto |
| venda | qtde_vendida | DOUBLE PRECISION | Quantidade vendida |
| venda | valor_unitario | NUMERIC(12,4) | Valor unitário da venda |
| venda | filial_id | BIGINT | Identificador da filial |
| venda | item | INTEGER | Item da venda |
| venda | unidade_medida | VARCHAR | Unidade de medida |

Os tipos apresentados correspondem à estrutura adotada
no PostgreSQL para receber os dados.

A coluna qtde_pendente foi acrescentada durante a importação,
sendo calculada a partir da quantidade pedida e entregue.

## Erros encontrados no DDL e como foram corrigidos

O arquivo 01_ddl_enunciado.sql foi executado inicialmente
sem alterações, permitindo identificar os erros apresentados
pelo PostgreSQL.

| Tabela | Erro | Correção |
| --- | --- | --- |
| produtos_filial | Ausência de vírgula antes da chave primária. SQLSTATE 42601 | Inclusão da vírgula após a declaração da coluna |
| entradas_mercadoria | Coluna ordem_compra inexistente na chave primária. SQLSTATE 42703 | Inclusão da coluna ordem_compra |
| produtos_filial | Referência à coluna inexistente idproduto. SQLSTATE 42703 | Substituição por produto_id |
| fornecedor | Referência à coluna inexistente idproduto. SQLSTATE 42703 | Definição da chave primária utilizando somente o identificador do fornecedor |
| produtos_filial | Nome incorreto decricao | Renomeação para descricao |
| produtos_filial | Nome incorreto idfonecedor | Renomeação para idfornecedor |
| fornecedor | Nome incorreto idforncedor | Renomeação para idfornecedor |
| produtos_filial | Identificador do fornecedor definido como INTEGER | Alteração para VARCHAR(25), permitindo valores alfanuméricos |

Após as correções, o DDL foi executado com sucesso
e as cinco tabelas foram criadas no PostgreSQL.

Foram elaborados dois arquivos:

- sql/01_ddl_postgres.sql
- sql/01_ddl_mysql.sql

A versão PostgreSQL foi implantada e validada no ambiente
de desenvolvimento. A versão MySQL foi adaptada para a
sintaxe desse SGBD, mas não foi executada em um servidor MySQL.

## Erros encontrados no script de importação e como foram corrigidos

| Erro | Efeito | Correção |
| --- | --- | --- |
| Porta configurada como 5432 | Incompatibilidade com o servidor utilizado | Alteração para 5433 |
| Banco configurado como postgres | Importação para um banco diferente do projeto | Alteração para integracao_dados |
| Senha definida diretamente no código | Exposição de credenciais | Utilização de variável de ambiente ou solicitação segura da senha |
| Caminho relativo da planilha | Dependência do diretório de execução | Utilização da biblioteca pathlib |
| Conversão limitada de datas | Possibilidade de perda ou conversão incorreta de datas | Tratamento de datas e valores seriais do Excel |
| Rollback dentro do laço | Possibilidade de desfazer inserções anteriores válidas | Utilização de SAVEPOINT por registro |
| Contagem baseada no tamanho da planilha | Relatório de inserção potencialmente incorreto | Contagem baseada nas inserções efetivas |
| Mensagem de sucesso incondicional | Possibilidade de ocultar falhas | Relatório condicionado à quantidade de erros |
| Tratamento posicional das colunas | Dependência da ordem das colunas da planilha | Utilização dos nomes das colunas |

## Tratamentos aplicados aos dados

Durante a importação, foram realizados os seguintes tratamentos:

- Remoção de espaços desnecessários nos nomes das colunas.
- Remoção de espaços nas extremidades dos valores textuais.
- Conversão dos valores seriais do Excel para datas.
- Tratamento de valores ausentes como NULL.
- Conversão de tipos numéricos para valores compatíveis com o banco.
- Renomeação de idproduto para produto_id na aba produtos_filial.
- Desconsideração das colunas sem cabeçalho definido.
- Cálculo da quantidade pendente nos pedidos de compra.
- Tratamento de conflitos de chave primária.
- Controle individual das inserções por meio de SAVEPOINT.
- Contabilização de registros inseridos, ignorados e com erros.

A quantidade pendente foi calculada pela seguinte expressão:

qtde_pendente = qtde_pedida - qtde_entregue

A planilha original foi preservada para permitir a
rastreabilidade dos dados e a investigação posterior
das inconsistências.

Os identificadores de fornecedores foram preservados conforme
os dados de origem. A compatibilidade entre os identificadores
numéricos e alfanuméricos deverá ser investigada na etapa
de validação.

## Conferência final

Após a execução do script importar.py, foi realizada
uma consulta utilizando SELECT COUNT(*) para verificar
a quantidade de registros armazenados em cada tabela.

| Tabela | Linhas na planilha | Linhas no banco | Diferença |
| --- | ---: | ---: | ---: |
| fornecedor | 20 | 20 | 0 |
| produtos_filial | 20 | 20 | 0 |
| pedido_compra | 29 | 29 | 0 |
| entradas_mercadoria | 20 | 20 | 0 |
| venda | 33 | 33 | 0 |
| Total | 122 | 122 | 0 |

### Consulta utilizada na validação

```sql
SELECT 'fornecedor' AS tabela, COUNT(*) AS total
FROM public.fornecedor

UNION ALL

SELECT 'produtos_filial', COUNT(*)
FROM public.produtos_filial

UNION ALL

SELECT 'pedido_compra', COUNT(*)
FROM public.pedido_compra

UNION ALL

SELECT 'entradas_mercadoria', COUNT(*)
FROM public.entradas_mercadoria

UNION ALL

SELECT 'venda', COUNT(*)
FROM public.venda;
```

### Resultado da importação

- Total de registros na planilha: 122.
- Total de registros inseridos: 122.
- Total de registros ignorados: 0.
- Total de erros de importação: 0.
- Correspondência quantitativa: 100%.

## Conclusão

A primeira etapa do projeto foi executada com sucesso
no PostgreSQL. Os erros estruturais do DDL foram identificados
e corrigidos, o script de importação foi aprimorado e os
122 registros da planilha foram inseridos sem erros.

A conferência realizada por meio de consultas SQL confirmou
a correspondência quantitativa entre os registros da planilha
e os registros armazenados no banco de dados.

Entretanto, a correspondência quantitativa não garante,
isoladamente, a integridade referencial ou a consistência
comercial das informações. Essas verificações serão realizadas
nas próximas etapas do projeto.
