-- 02 consultas
-- Nome: Jorge Douglas Andrade Steel

-- ==========================================
-- CONSULTA 1
-- Quantidade e valor total vendido por produto
-- durante fevereiro de 2025.
-- ==========================================

SELECT
    produto_id,
    SUM(qtde_vendida) AS quantidade_total_vendida,
    ROUND(
        SUM(qtde_vendida::numeric * valor_unitario),
        2
    ) AS valor_total_vendido
FROM public.venda
WHERE data_emissao >= '2025-02-01'
  AND data_emissao < '2025-03-01'
GROUP BY produto_id
ORDER BY valor_total_vendido DESC;


-- ==========================================
-- CONSULTA 2
-- Produtos solicitados e não recebidos.
-- Considera pedidos de fevereiro de 2025
-- sem recebimento registrado até o fim do mês.
-- ==========================================

SELECT
    p.pedido_id,
    p.ordem_compra,
    p.produto_id,
    p.descricao_produto,
    p.filial_id,
    p.data_pedido,
    p.qtde_pedida
FROM public.pedido_compra AS p
WHERE p.data_pedido >= '2025-02-01'
  AND p.data_pedido < '2025-03-01'
  AND NOT EXISTS (
      SELECT 1
      FROM public.entradas_mercadoria AS e
      WHERE e.ordem_compra = p.ordem_compra
        AND e.produto_id = p.produto_id
        AND e.item = p.item
        AND e.filial_id = p.filial_id
        AND e.data_entrada < '2025-03-01'
        AND e.qtde_recebida > 0
  )
ORDER BY p.data_pedido, p.produto_id;