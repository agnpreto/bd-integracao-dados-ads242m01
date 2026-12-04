-- 03_transformacoes.sql
-- Nome: Jorge Douglas Andrade Steel
-- SGBD: PostgreSQL

-- =============================================
-- 1. CONCATENACAO DO CODIGO E DESCRICAO
-- =============================================

SELECT
    produto_id,
    descricao,
    CONCAT(produto_id, ' - ', descricao)
        AS produto_completo
FROM public.produtos_filial
ORDER BY produto_id;


-- =============================================
-- 2. FORMATACAO DAS DATAS
-- =============================================

SELECT
    pedido_id,
    produto_id,
    descricao_produto,
    TO_CHAR(data_pedido, 'DD/MM/YYYY')
        AS data_pedido_formatada,
    TO_CHAR(data_entrega, 'DD/MM/YYYY')
        AS data_entrega_formatada
FROM public.pedido_compra
ORDER BY data_pedido;


-- =============================================
-- 3. PRODUTOS REQUISITADOS MAIS DE 10 VEZES
-- =============================================

-- Interpretacao: cada registro de pedido de
-- compra representa uma requisicao.
-- A quantidade de unidades pedidas nao representa
-- a quantidade de requisicoes.
-- Periodo: fevereiro de 2025.
-- O teste nao retornou produtos acima desse limite.

SELECT
    produto_id,
    MAX(descricao_produto) AS descricao_produto,
    COUNT(*) AS total_requisicoes,
    SUM(qtde_pedida) AS quantidade_total_pedida
FROM public.pedido_compra
WHERE data_pedido >= '2025-02-01'
    AND data_pedido < '2025-03-01'
GROUP BY produto_id
HAVING COUNT(*) > 10
ORDER BY total_requisicoes DESC;


-- =============================================
-- 4. RELACIONAMENTO ENTRE PRODUTOS E FORNECEDORES
-- =============================================

-- Cria a chave estrangeira caso ainda nao exista
-- um relacionamento equivalente.

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE contype = 'f'
          AND conrelid =
              'public.produtos_filial'::regclass
          AND confrelid =
              'public.fornecedor'::regclass
          AND pg_get_constraintdef(oid)
              LIKE 'FOREIGN KEY (idfornecedor)%'
    ) THEN
        ALTER TABLE public.produtos_filial
        ADD CONSTRAINT fk_produtos_fornecedor
        FOREIGN KEY (idfornecedor)
        REFERENCES public.fornecedor(idfornecedor);
    END IF;
END;
$$;


-- =============================================
-- 5. SEQUENCIA PARA NOVOS FORNECEDORES
-- =============================================

CREATE SEQUENCE IF NOT EXISTS public.seq_fornecedor
START WITH 21
INCREMENT BY 1;


-- =============================================
-- 6. FUNCAO PARA GERAR ID DO FORNECEDOR
-- =============================================

CREATE OR REPLACE FUNCTION public.gerar_idfornecedor()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.idfornecedor IS NULL
        OR TRIM(NEW.idfornecedor) = '' THEN

        LOOP
            NEW.idfornecedor :=
                'F' || nextval('public.seq_fornecedor');

            EXIT WHEN NOT EXISTS (
                SELECT 1
                FROM public.fornecedor
                WHERE idfornecedor = NEW.idfornecedor
            );
        END LOOP;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- =============================================
-- 7. TRIGGER DA TABELA FORNECEDOR
-- =============================================

DROP TRIGGER IF EXISTS trg_gerar_idfornecedor
ON public.fornecedor;

CREATE TRIGGER trg_gerar_idfornecedor
BEFORE INSERT ON public.fornecedor
FOR EACH ROW
EXECUTE FUNCTION public.gerar_idfornecedor();


-- =============================================
-- 8. FUNCAO PARA VINCULAR FORNECEDOR AO PRODUTO
-- =============================================

-- Quando um produto nao possui fornecedor,
-- cria-se um cadastro provisorio.
-- Os dados reais do fornecedor deverao ser
-- preenchidos posteriormente.

CREATE OR REPLACE FUNCTION
public.vincular_fornecedor_produto()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.idfornecedor IS NULL
        OR TRIM(NEW.idfornecedor) = '' THEN

        INSERT INTO public.fornecedor (razao_social)
        VALUES ('Fornecedor pendente de cadastro')
        RETURNING idfornecedor
        INTO NEW.idfornecedor;

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- =============================================
-- 9. TRIGGER DA TABELA PRODUTOS_FILIAL
-- =============================================

DROP TRIGGER IF EXISTS trg_fornecedor_produto
ON public.produtos_filial;

CREATE TRIGGER trg_fornecedor_produto
BEFORE INSERT ON public.produtos_filial
FOR EACH ROW
EXECUTE FUNCTION
    public.vincular_fornecedor_produto();


-- =============================================
-- 10. CONSULTA DE VERIFICACAO DO RELACIONAMENTO
-- =============================================

SELECT
    p.produto_id,
    p.descricao,
    p.idfornecedor,
    f.razao_social
FROM public.produtos_filial AS p
LEFT JOIN public.fornecedor AS f
    ON p.idfornecedor = f.idfornecedor
ORDER BY p.produto_id;