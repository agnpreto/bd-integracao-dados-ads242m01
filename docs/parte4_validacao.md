
# ETAPA 4 — Validação e Homologação dos Dados

**Aluno:** Jorge Douglas Andrade Steel  
**Disciplina:** Banco de Dados  
**Instituição:** Centro Universitário Fametro  
**SGBD utilizado:** PostgreSQL  
**Período de referência:** Fevereiro de 2025  

---

## 1. Objetivo

Esta etapa tem como objetivo validar a integridade, a consistência e a exatidão das informações importadas para o banco de dados da rede de lojas.

A validação foi realizada por meio de consultas SQL, utilizando o PostgreSQL e a ferramenta pgAdmin 4, permitindo identificar inconsistências cadastrais, operacionais, temporais e quantitativas.

Os resultados servirão como base para uma reunião de validação com o cliente, visando estabelecer critérios para a homologação dos dados.

---

## 2. Metodologia de validação

Foram utilizadas as seguintes técnicas:

- Contagem de registros com COUNT.
- Identificação de registros distintos com DISTINCT.
- Agrupamento de informações com GROUP BY.
- Totalização de valores e quantidades com SUM.
- Cruzamento de tabelas com INNER JOIN e LEFT JOIN.
- Identificação de registros sem correspondência com NOT EXISTS.
- Verificação de possíveis duplicidades.
- Comparação de datas.
- Verificação de valores nulos, negativos ou inválidos.
- Conciliação entre pedidos de compra e entradas de mercadorias.
- Padronização de identificadores para comparação.
- Arredondamento de valores numéricos com ROUND.

As consultas de auditoria foram realizadas sem modificar os registros originais.

---

## 3. Roteiro da reunião com o cliente

### 3.1. Abertura da reunião

Apresentar o objetivo da integração dos dados, as tabelas utilizadas e as etapas realizadas durante a implantação do banco de dados.

Explicar que a validação busca garantir que as informações disponibilizadas sejam confiáveis para utilização operacional e gerencial.

### 3.2. Apresentação da estrutura do banco

Apresentar as cinco tabelas utilizadas:

- venda;
- pedido_compra;
- entradas_mercadoria;
- produtos_filial;
- fornecedor.

Demonstrar os relacionamentos entre produtos, fornecedores, vendas, pedidos e recebimentos de mercadorias.

### 3.3. Apresentação dos indicadores

Apresentar os resultados referentes ao período de 01/02/2025 a 28/02/2025.

### 3.4. Apresentação das inconsistências

Demonstrar as inconsistências identificadas por meio das consultas SQL, explicando seus possíveis impactos nas operações da empresa.

### 3.5. Validação das regras de negócio

Solicitar ao cliente a confirmação das regras relacionadas aos cadastros, pedidos, recebimentos, fornecedores e movimentações de estoque.

### 3.6. Encerramento

Registrar as decisões tomadas, definir os responsáveis pelas correções e estabelecer os critérios necessários para a homologação definitiva.

---

## 4. Indicadores de fevereiro de 2025

### 4.1. Indicadores gerais de vendas

| Indicador | Resultado |
|---|---:|
| Total de registros | 14 |
| Produtos distintos vendidos | 14 |
| Quantidade total vendida | 173,22 |
| Valor total das vendas | R$ 14.093,17 |

### 4.2. Vendas por filial

| Filial | Registros | Quantidade vendida | Valor total |
|---|---:|---:|---:|
| 1 | 13 | 170,22 | R$ 13.545,64 |
| 2 | 1 | 3,00 | R$ 547,53 |
| Total | 14 | 173,22 | R$ 14.093,17 |

Os valores agrupados por filial correspondem aos totais gerais de vendas.

### 4.3. Indicadores de pedidos de compra

| Indicador | Resultado |
|---|---:|
| Total de registros | 17 |
| Pedidos distintos | 17 |
| Produtos distintos | 10 |
| Quantidade pedida | 619 |
| Quantidade entregue registrada | 299 |
| Quantidade pendente | 320 |
| Percentual entregue | 48,30% |
| Percentual pendente | 51,70% |

Foi verificada a consistência aritmética dos totais:

619 - 299 = 320

Entretanto, essa consistência não garante que as quantidades entregues correspondam aos recebimentos efetivamente registrados.

### 4.4. Indicadores de recebimento de mercadorias

| Indicador | Resultado |
|---|---:|
| Total de registros | 10 |
| Notas fiscais distintas | 10 |
| Produtos distintos | 10 |
| Quantidade recebida | 468 |
| Valor total recebido | R$ 36.722,92 |

Os indicadores de pedidos utilizam a data do pedido, enquanto os indicadores de recebimento utilizam a data de entrada da mercadoria.

Portanto, a comparação direta dos totais mensais não é suficiente para determinar inconsistências.

A conciliação deve considerar a ordem de compra, o produto, a filial e o item.

---

## 5. Inconsistências identificadas

As consultas de auditoria desta seção consideram a base completa, sem restringir os resultados ao mês de fevereiro.

### 5.1. Vendas de produtos sem cadastro correspondente

Foram identificadas oito combinações de produtos e filiais sem correspondência na tabela produtos_filial.

Produtos envolvidos:

- P21;
- P22;
- P23;
- P24;
- P25;
- P26;
- P27;
- P28.

Essas combinações representam 13 registros de venda.

Impacto:

Comprometimento da integridade referencial e da confiabilidade dos relatórios que dependem do cadastro de produtos.

Recomendação:

Verificar a existência dos produtos no sistema de origem e regularizar seus cadastros nas respectivas filiais.

### 5.2. Datas de entrega anteriores às datas dos pedidos

Foram identificados 20 registros nos quais a data de entrega é anterior à data do pedido.

Impacto:

Inconsistência cronológica que pode comprometer os indicadores de prazo de entrega e desempenho dos fornecedores.

Recomendação:

Conferir as datas nos documentos originais e corrigir os registros após aprovação do cliente.

### 5.3. Possíveis pedidos duplicados

Foram identificados nove grupos de possíveis duplicidades envolvendo os produtos P12 a P20.

Cada grupo apresenta dois registros com o mesmo produto, filial, data do pedido e data de entrega.

Ao todo, 18 registros estão envolvidos.

Impacto:

Possível superestimação das quantidades solicitadas e dos indicadores de compras.

Recomendação:

Verificar se os registros representam pedidos independentes ou duplicações indevidas.

Nenhum registro deve ser excluído sem confirmação.

### 5.4. Pedidos sem ordem de compra válida

Foram identificados 11 registros com ordem de compra igual a zero.

Os registros correspondem aos pedidos de identificadores 19 a 29.

Impacto:

Dificuldade de rastreamento e relacionamento entre pedidos e recebimentos de mercadorias.

Recomendação:

Confirmar se o valor zero representa uma ordem ainda não emitida ou uma informação ausente ou incorreta.

### 5.5. Entradas de mercadorias sem pedido correspondente

Foram identificadas duas entradas sem correspondência válida na tabela pedido_compra.

| Ordem de compra | Nota fiscal | Produto | Quantidade recebida |
|---|---|---|---:|
| 19 | NFE19 | P19 | 64 |
| 20 | NFE20 | P20 | 6 |

Impacto:

Comprometimento da rastreabilidade dos recebimentos e da conciliação entre compras e entradas.

Recomendação:

Localizar os pedidos originais e regularizar os identificadores das ordens de compra.

### 5.6. Divergências entre quantidades entregues e recebidas

Foram identificados 18 pedidos com divergências entre a quantidade entregue registrada na tabela pedido_compra e a quantidade recebida na tabela entradas_mercadoria.

Exemplos:

| Produto | Entregue | Recebido | Diferença |
|---|---:|---:|---:|
| P1 | 10 | 77 | 67 |
| P3 | 2 | 88 | 86 |
| P6 | 55 | 41 | -14 |
| P12 | 48 | 12 | -36 |
| P13 | 91 | 7 | -84 |

Impacto:

Possíveis erros nos controles de estoque, compras, recebimentos e quantidades pendentes.

Recomendação:

Realizar a conciliação com as notas fiscais e os documentos de recebimento para determinar quais informações devem ser corrigidas.

### 5.7. Falta de padronização dos identificadores de fornecedores

Na tabela pedido_compra, os identificadores dos fornecedores são representados por números inteiros.

Exemplos:

- 1;
- 2;
- 3.

Na tabela fornecedor, os identificadores possuem o prefixo F.

Exemplos:

- F1;
- F2;
- F3.

A comparação direta identificou 29 registros sem correspondência.

Após a utilização da função CONCAT para adicionar o prefixo F durante a consulta, nenhum registro permaneceu sem correspondência.

Impacto:

Dificuldade de relacionamento direto entre as tabelas e risco de resultados incorretos nas consultas.

Recomendação:

Padronizar os tipos e formatos dos identificadores, após confirmação da regra de negócio pelo cliente.

A transformação realizada durante a consulta não modificou os dados armazenados.

---

## 6. Validações sem inconsistências detectadas

As seguintes verificações não retornaram registros irregulares:

| Verificação | Ocorrências |
|---|---:|
| Pedidos com produtos sem cadastro correspondente | 0 |
| Quantidades inconsistentes dentro dos pedidos | 0 |
| Vendas com quantidades ou valores inválidos | 0 |
| Produtos com estoque ou preços inválidos | 0 |
| Entradas com quantidades ou custos inválidos | 0 |
| Produtos sem fornecedor correspondente | 0 |
| Pedidos sem fornecedor após padronização na consulta | 0 |

A ausência de ocorrências indica que os registros atenderam aos critérios específicos utilizados nessas consultas.

Isso não representa uma garantia absoluta de ausência de outros problemas.

---

## 7. Resumo das inconsistências

| Inconsistência | Ocorrências | Prioridade sugerida |
|---|---:|---|
| Produtos e filiais sem cadastro correspondente nas vendas | 8 combinações | Alta |
| Datas de entrega anteriores ao pedido | 20 registros | Alta |
| Possíveis duplicidades | 9 grupos | Alta |
| Ordens de compra iguais a zero | 11 registros | Alta |
| Entradas sem pedido correspondente | 2 registros | Alta |
| Divergências entre entregas e recebimentos | 18 pedidos | Alta |
| Identificadores de fornecedores não padronizados | 29 registros | Média |

As ocorrências não devem ser somadas como se representassem registros únicos, pois um mesmo registro pode apresentar mais de uma inconsistência.

As prioridades apresentadas são sugestões técnicas e deverão ser confirmadas com o cliente.

---

## 8. Consultas SQL de validação

As consultas utilizadas durante a auditoria estão disponíveis no arquivo:

[04_validacao.sql](../sql/04_validacao.sql)

As consultas operacionais estão disponíveis em:

[02_consultas.sql](../sql/02_consultas.sql)

As consultas de transformação e automação estão disponíveis em:

[03_transformacoes.sql](../sql/03_transformacoes.sql)

Esses arquivos permitem reproduzir as verificações e acompanhar os resultados obtidos durante a validação.

---

## 9. Pontos de confirmação com o cliente

Durante a reunião, deverão ser esclarecidas as seguintes questões:

1. Os totais de vendas de fevereiro correspondem aos relatórios do sistema original?
2. As quantidades vendidas podem possuir valores fracionados?
3. Os produtos P21 a P28 deveriam estar cadastrados nas respectivas filiais?
4. Qual é o significado da ordem de compra igual a zero?
5. Os pedidos com informações semelhantes representam duplicidades ou operações independentes?
6. Qual é a origem das datas de entrega anteriores às datas dos pedidos?
7. Qual informação deve prevalecer em caso de divergência entre quantidade entregue e quantidade recebida?
8. O prefixo F representa o padrão oficial dos identificadores dos fornecedores?
9. Como devem ser tratados os recebimentos sem pedido correspondente?
10. Quais critérios deverão ser utilizados para autorizar a correção dos registros?

---

## 10. Critérios de homologação

Para a homologação definitiva da base de dados, recomenda-se:

- Conferir os registros importados com a planilha original.
- Confirmar os indicadores financeiros com o cliente.
- Regularizar os cadastros de produtos.
- Corrigir ou justificar as inconsistências de datas.
- Confirmar e tratar possíveis duplicidades.
- Regularizar as ordens de compra.
- Conciliar pedidos e recebimentos.
- Padronizar os identificadores de fornecedores.
- Executar novamente as consultas de auditoria.
- Registrar formalmente a aprovação do cliente.

A homologação definitiva permanece condicionada à confirmação das regras de negócio e ao tratamento das inconsistências identificadas.

---

## 11. Conclusão

A utilização do PostgreSQL permitiu realizar a integração, a consulta, a transformação e a auditoria das informações fornecidas.

As consultas SQL possibilitaram identificar problemas de integridade referencial, inconsistências cronológicas, possíveis duplicidades, divergências quantitativas e falta de padronização de identificadores.

Os indicadores de fevereiro de 2025 foram calculados e organizados para apresentação ao cliente.

A validação técnica demonstrou a importância da qualidade dos dados para a confiabilidade dos sistemas de informação e dos processos de tomada de decisão.

Os registros originais foram preservados durante a auditoria, evitando alterações sem autorização e permitindo que as decisões de correção sejam fundamentadas nas regras de negócio.

Conclui-se que a etapa de auditoria técnica foi realizada, permanecendo a homologação definitiva condicionada à análise e à aprovação do cliente.
