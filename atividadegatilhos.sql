create table pessoas (
	codigo integer not null primary key,
	nome varchar(50) not null,
	tipo_pessoa char(1) not null,
	check (tipo_pessoa='f' or tipo_pessoa='c'));

create table vendas(
	codigo integer not null primary key,
	data date not null,
	condicao_pagamento char(1)	not null,
	check(condicao_pagamento='v' or condicao_pagamento='p'),
	valor_total numeric(10,2) not null default 0,
	parcelas integer not null default 1,
	prazo integer not null default 0,
	pessoa_funcionario integer not null references pessoas,
	pessoa_cliente integer references pessoas,
	pessoa_tecnico integer references pessoas);
	
create table creditos(
	codigo integer not null primary key,
	venda integer not null references vendas,
	data_vencimento date not null,
	valor numeric(10,2)	not null default 0,
	data_pagamento date);
	
create table mercadorias(
	codigo integer	not null primary key,
	descricao varchar(100) not null,
	valor numeric(10,2) not null default 0,
	tipo char(1) not null, 
	check(tipo='p' or tipo='s'),
	estoque	double precision not null default 0);
	
create table vendas_mercadorias(
	codigo bigserial not null primary key,
	venda integer not null references vendas,
	mercadoria integer not null references mercadorias,
	qtde double precision not null default 1,
	valor_unitario numeric(10,2) not null default 0,
	desconto double precision not null default 0,
	valor_total numeric(10,2) not null default 0);
	
insert into pessoas (codigo, nome, tipo_pessoa) values
(1, 'Paula', 'f'),
(2,'Joao','f'),
(3, 'claudio', 'c'),
(4, 'marina', 'c');

insert into vendas (codigo, data, condicao_pagamento, valor_total, parcelas, prazo,
				   pessoa_funcionario, pessoa_cliente, pessoa_tecnico) values
(1, '2024-09-08', 'v', 100.00, 1, 0, 1, 2, 1),
(2, '2024-07-02', 'p', 200.00, 5, 30, 1, 1, 1),
(3, '2024-10-10', 'p', 300.00, 7, 60, 3, 2, 1);


insert into creditos (codigo, venda, data_vencimento, valor, data_pagamento) values
(1, 1, '2024-10-08', 100.00, NULL),
(2, 2, '2024-08-01', 40.00, '2024-08-02'),
(3, 2, '2024-09-01', 40.00, NULL),
(4, 2, '2024-10-01', 40.00, NULL),
(5, 3, '2024-11-10', 100.00, NULL),
(6, 3, '2024-12-10', 100.00, NULL);

insert into mercadorias (codigo, descricao, valor, tipo, estoque) values
(1, 'Produto A', 50.00, 'p', 100),
(2, 'Produto B', 75.00, 'p', 50),
(3, 'Serviço X', 100.00, 's', 0);

insert into vendas_mercadorias (codigo, venda, mercadoria, qtde, 
								valor_unitario, desconto, valor_total) values 
(1, 1, 1, 1, 50.00, 10, 50.00),
(2, 1, 2, 1, 50.00, 10, 50.00),
(3, 2, 3, 1, 100.00, 20, 100.00),
(4, 3, 1, 2, 50.00, 0, 100.00),
(5, 3, 2, 1, 75.00, 0, 75.00),
(6, 3, 3, 1, 100.00, 0, 100.00);

	
create trigger vendas_AI
after insert
on vendas
for each row
execute procedure vendas_AI();

create or replace function vendas_AI() 
returns trigger 
as 
$$
	declare 
		v_data date;
		v_valor numeric(10,2);
		v_prazo integer;
		v_parcelas integer;
		v_condicao char(1);
		v_count integer;
		v_credito_codigo integer;
begin
	select NEW.data, NEW.valor_total, NEW.prazo, NEW.parcelas, NEW.condicao_pagamento
	into v_data, v_valor, v_prazo, v_parcelas, v_condicao;

	if (v_condicao = 'v') then 
		insert into creditos (codigo, venda, data_vencimento, valor, data_pagamento) 
		values ((select coalesce(max(codigo), 0) + 1 from creditos), NEW.codigo, v_data, v_valor, v_data);
	else
		v_count = 1;
		while (v_count <= v_parcelas) loop
			insert into creditos (codigo, venda, data_vencimento, valor) 
			values ((select coalesce(max(codigo), 0) + 1 from creditos), NEW.codigo, v_data + (v_prazo * v_count), v_valor / v_parcelas);
			v_count = v_count + 1;
		end loop;
	end if;

	return NEW;
end;
$$
language plpgsql;

select * from creditos;

create trigger vendas_mercadorias_BI
before insert
on vendas_mercadorias
for each row
execute procedure vendas_mercadorias_BI();

create or replace function vendas_mercadorias_BI()
returns trigger
as
$$
begin
select valor into NEW.valor_unitario from mercadorias where codigo = NEW.mercadoria;

    NEW.valor_total := (NEW.qtde * NEW.valor_unitario)- ((NEW.qtde * NEW.valor_unitario) * (NEW.desconto/100));


    return NEW;
end;
$$
language plpgsql;

select * from vendas_mercadorias;

select * from vendas_mercadorias where venda = 1 and mercadoria = 1;
select * from mercadorias where codigo = 1;
select * from vendas where codigo = 1;

create trigger vendas_mercadorias_AI
after insert
on vendas_mercadorias
for each row
execute procedure vendas_mercadorias_AI();


create or replace function vendas_mercadorias_AI()
returns trigger
as
$$
begin
	update mercadorias 
    set estoque = estoque - NEW.qtde 
    where codigo = NEW.mercadoria;

    update vendas 
    set valor_total = valor_total + NEW.valor_total 
    where codigo = NEW.venda;

    return NEW;
end;
$$
language 'plpgsql';

insert into vendas_mercadorias (venda, mercadoria, qtde) 
values (1, 1, 2);
select * from vendas_mercadorias;


create trigger vendas_mercadorias_AD
after delete
on vendas_mercadorias
for each row
execute procedure vendas_mercadorias_AD();

create or replace function vendas_mercadorias_AD()
returns trigger
as
$$
begin
	update mercadorias 
    set estoque = estoque + OLD.qtde 
    where codigo = OLD.mercadoria;

    update vendas 
    set valor_total = valor_total - OLD.valor_total 
    where codigo = OLD.venda;

    return OLD;
end;
$$
language 'plpgsql';

delete from vendas_mercadorias 
where venda = 1 and mercadoria = 1 and qtde = 2;

select * from vendas_mercadorias;

create trigger vendas_mercadorias_BU
before update
on vendas_mercadorias
for each row
execute procedure vendas_mercadorias_BU();

create or replace function vendas_mercadorias_BU()
returns trigger
as
$$
begin
	if NEW.mercadoria <> OLD.mercadoria or NEW.valor_unitario <> OLD.valor_unitario 
    or NEW.desconto <> OLD.desconto or NEW.valor_total <> OLD.valor_total then
        raise exception 'Só é permitido alterar a quantidade (qtde).';
    end if;

    NEW.valor_total := NEW.qtde * OLD.valor_unitario - OLD.desconto;
	return NEW;
end;
$$
language 'plpgsql';


create trigger vendas_mercadorias_AU
after update
on vendas_mercadorias
for each row
execute procedure vendas_mercadorias_AU();

create or replace function vendas_mercadorias_AU()
returns trigger
as
$$
begin
	update mercadorias
    set estoque = estoque + old.qtde - new.qtde
    where codigo = old.mercadoria;


    return NEW;
end;
$$
language 'plpgsql';

select * from mercadorias;
select * from vendas_mercadorias;
update vendas_mercadorias set qtde = 3 where codigo = 4;
