-- 04_validacao.sql
-- Nome: Jorge Douglas Andrade Steel
-- SGBD: PostgreSQL
-- Etapa 4: Validacao e qualidade dos dados
-- Periodo de referencia: fevereiro de 2025

-- ==========================================
-- 1. CONFERENCIA DOS REGISTROS IMPORTADOS
-- ==========================================

SELECT 'venda' AS tabela, COUNT(*) AS total
FROM public.venda

UNION ALL

SELECT 'pedido_compra', COUNT(*)
FROM public.pedido_compra

UNION ALL

SELECT 'entradas_mercadoria', COUNT(*)
FROM public.entradas_mercadoria

UNION ALL

SELECT 'produtos_filial', COUNT(*)
FROM public.produtos_filial

UNION ALL

SELECT 'fornecedor', COUNT(*)
FROM public.fornecedor;


-- ==========================================
-- 2. VENDAS DE FEVEREIRO DE 2025
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT produto_id) AS total_produtos,
    ROUND(SUM(qtde_vendida)::numeric, 4)
        AS quantidade_total,
    ROUND(SUM(qtde_vendida::numeric * valor_unitario), 2)
        AS valor_total
FROM public.venda
WHERE data_emissao >= '2025-02-01'
    AND data_emissao < '2025-03-01';


-- ==========================================
-- 3. VENDAS POR FILIAL EM FEVEREIRO
-- ==========================================

SELECT
    filial_id,
    COUNT(*) AS total_registros,
    ROUND(SUM(qtde_vendida)::numeric, 4)
        AS quantidade_total,
    ROUND(SUM(qtde_vendida::numeric * valor_unitario), 2)
        AS valor_total
FROM public.venda
WHERE data_emissao >= '2025-02-01'
    AND data_emissao < '2025-03-01'
GROUP BY filial_id
ORDER BY filial_id;


-- ==========================================
-- 4. PEDIDOS DE COMPRA EM FEVEREIRO
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    SUM(qtde_pedida) AS quantidade_pedida,
    SUM(qtde_entregue) AS quantidade_entregue,
    SUM(qtde_pendente) AS quantidade_pendente
FROM public.pedido_compra
WHERE data_pedido >= '2025-02-01'
    AND data_pedido < '2025-03-01';


-- ==========================================
-- 5. ENTRADAS DE MERCADORIAS EM FEVEREIRO
-- ==========================================

SELECT
    COUNT(*) AS total_registros,
    SUM(qtde_recebida) AS quantidade_recebida,
    ROUND(SUM(qtde_recebida::numeric * custo_unitario), 2)
        AS custo_total
FROM public.entradas_mercadoria
WHERE data_entrada >= '2025-02-01'
    AND data_entrada < '2025-03-01';


-- ==========================================
-- AUDITORIA DE QUALIDADE DA BASE COMPLETA
-- ==========================================
-- As consultas seguintes analisam toda a base
-- importada, incluindo outros meses.


-- ==========================================
-- 6. PRODUTOS VENDIDOS SEM CADASTRO
-- Resultado observado: 8 grupos.
-- ==========================================

SELECT
    v.produto_id,
    v.filial_id,
    COUNT(*) AS total_registros,
    ROUND(SUM(v.qtde_vendida)::numeric, 4)
        AS quantidade_vendida
FROM public.venda AS v
LEFT JOIN public.produtos_filial AS p
    ON v.produto_id = p.produto_id
    AND v.filial_id = p.filial_id
WHERE p.produto_id IS NULL
GROUP BY v.produto_id, v.filial_id
ORDER BY v.produto_id;


-- ==========================================
-- 7. PRODUTOS SOLICITADOS SEM CADASTRO
-- Resultado observado: 0 registros.
-- ==========================================

SELECT
    pc.pedido_id,
    pc.produto_id,
    pc.descricao_produto,
    pc.filial_id,
    pc.data_pedido,
    pc.qtde_pedida
FROM public.pedido_compra AS pc
LEFT JOIN public.produtos_filial AS p
    ON pc.produto_id = p.produto_id
    AND pc.filial_id = p.filial_id
WHERE p.produto_id IS NULL
ORDER BY pc.produto_id;


-- ==========================================
-- 8. DATAS DE ENTREGA INCONSISTENTES
-- Resultado observado: 20 registros.
-- ==========================================

SELECT
    pedido_id,
    produto_id,
    descricao_produto,
    data_pedido,
    data_entrega,
    data_pedido - data_entrega AS dias_diferenca
FROM public.pedido_compra
WHERE data_entrega < data_pedido
ORDER BY data_pedido;


-- ==========================================
-- 9. POSSIVEIS PEDIDOS DUPLICADOS
-- Resultado observado: 9 grupos.
-- A duplicidade deve ser confirmada pelo cliente.
-- ==========================================

SELECT
    produto_id,
    filial_id,
    data_pedido,
    data_entrega,
    COUNT(*) AS total_ocorrencias,
    STRING_AGG(
        pedido_id::text, ', '
        ORDER BY pedido_id
    ) AS pedidos_envolvidos
FROM public.pedido_compra
GROUP BY
    produto_id,
    filial_id,
    data_pedido,
    data_entrega
HAVING COUNT(*) > 1
ORDER BY produto_id;


-- ==========================================
-- 10. ORDENS DE COMPRA INVALIDAS
-- Resultado observado: 11 registros.
-- Confirmar se zero representa pedido sem ordem.
-- ==========================================

SELECT
    pedido_id,
    ordem_compra,
    produto_id,
    descricao_produto,
    filial_id,
    data_pedido,
    qtde_pedida
FROM public.pedido_compra
WHERE ordem_compra IS NULL
    OR ordem_compra <= 0
ORDER BY pedido_id;


-- ==========================================
-- 11. ENTRADAS SEM PEDIDO CORRESPONDENTE
-- Resultado observado: 2 registros.
-- ==========================================

SELECT
    e.ordem_compra,
    e.nro_nfe,
    e.produto_id,
    e.descricao_produto,
    e.filial_id,
    e.data_entrada,
    e.qtde_recebida
FROM public.entradas_mercadoria AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM public.pedido_compra AS p
    WHERE p.ordem_compra = e.ordem_compra
        AND p.produto_id = e.produto_id
        AND p.filial_id = e.filial_id
        AND p.item = e.item
        AND p.ordem_compra > 0
)
ORDER BY e.ordem_compra;


-- ==========================================
-- 12. QUANTIDADES INVALIDAS NOS PEDIDOS
-- Resultado observado: 0 registros.
-- ==========================================

SELECT
    pedido_id,
    produto_id,
    descricao_produto,
    qtde_pedida,
    qtde_entregue,
    qtde_pendente,
    ROUND(
        (qtde_pedida - qtde_entregue)::numeric,
        4
    ) AS pendente_esperado
FROM public.pedido_compra
WHERE qtde_pedida IS NULL
    OR qtde_entregue IS NULL
    OR qtde_pendente IS NULL
    OR qtde_pedida <= 0
    OR qtde_entregue < 0
    OR qtde_pendente < 0
    OR qtde_entregue > qtde_pedida
    OR ABS(
        qtde_pedida - qtde_entregue - qtde_pendente
    ) > 0.0001
ORDER BY pedido_id;


-- ==========================================
-- 13. QUANTIDADES E VALORES INVALIDOS
-- NAS VENDAS
-- Resultado observado: 0 registros.
-- ==========================================

SELECT
    venda_id,
    produto_id,
    filial_id,
    data_emissao,
    qtde_vendida,
    valor_unitario
FROM public.venda
WHERE qtde_vendida IS NULL
    OR qtde_vendida <= 0
    OR valor_unitario IS NULL
    OR valor_unitario <= 0
ORDER BY venda_id;


-- ==========================================
-- 14. ESTOQUES E PRECOS INVALIDOS
-- Resultado observado: 0 registros.
-- ==========================================

SELECT
    filial_id,
    produto_id,
    descricao,
    estoque,
    preco_unitario,
    preco_compra,
    preco_venda
FROM public.produtos_filial
WHERE estoque IS NULL
    OR estoque < 0
    OR preco_unitario IS NULL
    OR preco_unitario <= 0
    OR preco_compra IS NULL
    OR preco_compra <= 0
    OR preco_venda IS NULL
    OR preco_venda <= 0
ORDER BY produto_id;


-- ==========================================
-- 15. QUANTIDADES E CUSTOS INVALIDOS
-- NAS ENTRADAS
-- Resultado observado: 0 registros.
-- ==========================================

SELECT
    ordem_compra,
    nro_nfe,
    produto_id,
    descricao_produto,
    filial_id,
    data_entrada,
    qtde_recebida,
    custo_unitario
FROM public.entradas_mercadoria
WHERE qtde_recebida IS NULL
    OR qtde_recebida <= 0
    OR custo_unitario IS NULL
    OR custo_unitario <= 0
ORDER BY ordem_compra;


-- ==========================================
-- 16. DIVERGENCIAS ENTRE ENTREGAS
-- E RECEBIMENTOS
-- Resultado observado: 18 registros.
-- ==========================================

SELECT
    p.pedido_id,
    p.ordem_compra,
    p.produto_id,
    p.qtde_pedida,
    p.qtde_entregue,
    COALESCE(SUM(e.qtde_recebida), 0)
        AS total_recebido,
    ROUND(
        (COALESCE(SUM(e.qtde_recebida), 0)
        - p.qtde_entregue)::numeric, 4
    ) AS diferenca
FROM public.pedido_compra AS p
LEFT JOIN public.entradas_mercadoria AS e
    ON p.ordem_compra = e.ordem_compra
    AND p.produto_id = e.produto_id
    AND p.filial_id = e.filial_id
    AND p.item = e.item
WHERE p.ordem_compra > 0
GROUP BY
    p.pedido_id,
    p.ordem_compra,
    p.produto_id,
    p.qtde_pedida,
    p.qtde_entregue,
    p.filial_id,
    p.item
HAVING ABS(
    COALESCE(SUM(e.qtde_recebida), 0)
    - p.qtde_entregue
) > 0.0001
ORDER BY p.pedido_id;


-- ==========================================
-- 17. PRODUTOS SEM FORNECEDOR
-- Resultado observado: 0 registros.
-- ==========================================

SELECT
    p.produto_id,
    p.descricao,
    p.filial_id,
    p.idfornecedor
FROM public.produtos_filial AS p
LEFT JOIN public.fornecedor AS f
    ON p.idfornecedor = f.idfornecedor
WHERE f.idfornecedor IS NULL
ORDER BY p.produto_id;


-- ==========================================
-- 18. INCOMPATIBILIDADE DOS IDENTIFICADORES
-- DOS FORNECEDORES
-- Resultado observado: 29 registros.
-- Pedido: INTEGER (1, 2, 3...)
-- Fornecedor: VARCHAR (F1, F2, F3...)
-- ==========================================

SELECT
    p.pedido_id,
    p.produto_id,
    p.descricao_produto,
    p.fornecedor_id,
    p.data_pedido
FROM public.pedido_compra AS p
LEFT JOIN public.fornecedor AS f
    ON p.fornecedor_id::text = f.idfornecedor
WHERE f.idfornecedor IS NULL
ORDER BY p.pedido_id;


-- ==========================================
-- 19. VALIDACAO APOS PADRONIZACAO
-- DOS IDENTIFICADORES DOS FORNECEDORES
-- Resultado observado: 0 registros.
-- O prefixo F permite a correspondencia.
-- A regra deve ser confirmada pelo cliente.
-- ==========================================

SELECT
    p.pedido_id,
    p.produto_id,
    p.descricao_produto,
    p.fornecedor_id,
    p.data_pedido
FROM public.pedido_compra AS p
LEFT JOIN public.fornecedor AS f
    ON CONCAT('F', p.fornecedor_id) = f.idfornecedor
WHERE f.idfornecedor IS NULL
ORDER BY p.pedido_id;


-- ==========================================
-- CONSIDERACOES FINAIS
-- ==========================================
-- As inconsistencias foram identificadas
-- por meio de consultas SQL de auditoria.
--
-- Nenhum registro original foi alterado
-- por este script de validacao.
--
-- As correcoes dos dados devem ser discutidas
-- com o cliente para preservar a confiabilidade
-- e a integridade das informacoes.