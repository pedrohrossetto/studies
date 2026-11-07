CREATE OR REPLACE FUNCTION gerar_codigo_vendas_produtos()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.codigo IS NULL THEN
        NEW.codigo := nextval('Vendas_Produtos_codigo_seq');
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_gerar_codigo_vendas_produtos ON Vendas_Produtos;

CREATE TRIGGER trg_gerar_codigo_vendas_produtos
BEFORE INSERT ON Vendas_Produtos
FOR EACH ROW
EXECUTE FUNCTION gerar_codigo_vendas_produtos();


--------------------------------

CREATE OR REPLACE FUNCTION trazer_preco_produto()
RETURNS TRIGGER AS $$
BEGIN
    SELECT preco
    INTO NEW.valor_unitario
    FROM Produtos
    WHERE codigo = NEW.fk_produto_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Produto % não encontrado', NEW.fk_produto_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_trazer_preco_produto ON Vendas_Produtos;

CREATE TRIGGER trg_trazer_preco_produto
BEFORE INSERT OR UPDATE OF fk_produto_id ON Vendas_Produtos
FOR EACH ROW
EXECUTE FUNCTION trazer_preco_produto();


--------------------------------

CREATE OR REPLACE FUNCTION calcular_valor_total_venda_produto()
RETURNS TRIGGER AS $$
BEGIN
    NEW.valor_total := NEW.quantidade * NEW.valor_unitario;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_calcular_valor_total_venda_produto ON Vendas_Produtos;

CREATE TRIGGER trg_calcular_valor_total_venda_produto
BEFORE INSERT OR UPDATE ON Vendas_Produtos
FOR EACH ROW
EXECUTE FUNCTION calcular_valor_total_venda_produto();

--------------------------------

CREATE OR REPLACE FUNCTION atualizar_estoque_produto_vendido()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE Produtos
        SET estoque = estoque - NEW.quantidade
        WHERE codigo = NEW.fk_produto_id;

    ELSIF TG_OP = 'DELETE' THEN
        UPDATE Produtos
        SET estoque = estoque + OLD.quantidade
        WHERE codigo = OLD.fk_produto_id;

    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.fk_produto_id = NEW.fk_produto_id THEN
            UPDATE Produtos
            SET estoque = estoque + OLD.quantidade - NEW.quantidade
            WHERE codigo = NEW.fk_produto_id;
        ELSE
            UPDATE Produtos
            SET estoque = estoque + OLD.quantidade
            WHERE codigo = OLD.fk_produto_id;

            UPDATE Produtos
            SET estoque = estoque - NEW.quantidade
            WHERE codigo = NEW.fk_produto_id;
        END IF;
    END IF;

    RETURN NULL; -- O retorno é ignorado por gatilhos AFTER.
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_atualizar_estoque_produto_vendido ON Vendas_Produtos;

CREATE TRIGGER trg_atualizar_estoque_produto_vendido
AFTER INSERT OR UPDATE OR DELETE ON Vendas_Produtos
FOR EACH ROW
EXECUTE FUNCTION atualizar_estoque_produto_vendido();


--------------------------------



CREATE OR REPLACE FUNCTION atualizar_total_vendas()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE Vendas
        SET total = total + NEW.valor_total
        WHERE codigo = NEW.fk_venda_id;

    ELSIF TG_OP = 'DELETE' THEN
        UPDATE Vendas
        SET total = total - OLD.valor_total
        WHERE codigo = OLD.fk_venda_id;

    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.fk_venda_id = NEW.fk_venda_id THEN
            UPDATE Vendas
            SET total = total - OLD.valor_total + NEW.valor_total
            WHERE codigo = NEW.fk_venda_id;
        ELSE
            UPDATE Vendas
            SET total = total - OLD.valor_total
            WHERE codigo = OLD.fk_venda_id;

            UPDATE Vendas
            SET total = total + NEW.valor_total
            WHERE codigo = NEW.fk_venda_id;
        END IF;
    END IF;

    RETURN NULL; -- O retorno é ignorado por gatilhos AFTER.
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_atualizar_total_vendas ON Vendas_Produtos;

CREATE TRIGGER trg_atualizar_total_vendas
AFTER INSERT OR UPDATE OR DELETE ON Vendas_Produtos
FOR EACH ROW
EXECUTE FUNCTION atualizar_total_vendas();
