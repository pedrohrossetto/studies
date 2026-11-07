CREATE TABLE Produtos(
    codigo serial PRIMARY KEY,
    nome text not null,
    preco numeric not null,
    estoque numeric not null
);

CREATE TABLE Vendas(
    codigo serial PRIMARY KEY,
    data_venda date not null,
    total numeric not null
);

CREATE TABLE Vendas_Produtos(
    codigo integer PRIMARY KEY,
    fk_venda_id integer not null,
    fk_produto_id integer not null,
    quantidade numeric not null,
    valor_unitario numeric not null,
    valor_total numeric not null,
    UNIQUE (fk_venda_id, fk_produto_id),
    FOREIGN KEY (fk_venda_id) REFERENCES Vendas(codigo),
    FOREIGN KEY (fk_produto_id) REFERENCES Produtos(codigo)
);

CREATE SEQUENCE Vendas_Produtos_codigo_seq;
