create database beefollow;
use beefollow;

set sql_safe_updates = 0;

-- tabela empresa
create table empresa (
    id int primary key auto_increment,
    nome_fantasia varchar(45) not null unique,
    razao_social varchar(45) not null unique,
    cnpj char(14) not null unique,
    dataCadastro datetime default current_timestamp,
    ativo tinyint(1) not null default 1,
    codigo_ativacao char(8) not null,
    constraint chkAtivo check (ativo in(0, 1))
);


-- tabela funcionarios
create table funcionarios (
    id int primary key auto_increment,
    nome varchar(45) not null,
    senha blob not null,
    email varchar(255) not null unique,
    fk_empresa int not null,
    constraint ckfk_empresa foreign key (fk_empresa) references empresa(id)
);

-- tabela apiario
create table apiario (
    id int primary key auto_increment,
    nome varchar(100) not null,
    dataCadastro datetime default current_timestamp,
    fk_empresa int not null,
    constraint cfk_apiario_empresa foreign key (fk_empresa) references empresa(id)
);

-- tabela funcionario_apiario
create table funcionario_apiario (
    apiario_id int,
    funcionarios_id int,
    dt_cadastro date,
    primary key (apiario_id, funcionarios_id),
    constraint cfk_fa_apiario foreign key (apiario_id) references apiario(id),
    constraint cfk_fa_funcionarios foreign key (funcionarios_id) references funcionarios(id)
);

-- tabela unidade federativa
create table unidade_federativa(
    id int primary key auto_increment,
    sigla char(2) not null unique,
    estado varchar(45) not null
);

-- tabela cidade
create table cidade (
    id int primary key auto_increment,
    cidade varchar(255) not null,
    fk_estado int not null,
    constraint cfk_cidade_estado foreign key (fk_estado) references unidade_federativa(id)
);

-- tabela endereco
create table endereco (
    id int primary key auto_increment,
    rua varchar(100),
    numero varchar(6),
    bairro varchar(100),
    cep char(8) not null,
    complemento varchar(200),
    fk_apiario int unique,
    fk_cidade int,
    constraint cfk_apiario_endereco foreign key (fk_apiario) references apiario(id),
    constraint cfk_cidade_endereco foreign key (fk_cidade) references cidade(id)
);

-- tabela colmeia
create table colmeia (
    id int primary key auto_increment,
    descricao varchar(45),
    dataCriacao date,
    fk_apiario int not null,
    constraint cfk_colmeia_apiario foreign key (fk_apiario) references apiario(id)
);

-- tabela sensor
create table sensor (
    id int primary key auto_increment,
    modelo char(4) not null default 'lm35',
    dataInstalacao date,
    ultimaManutencao date,
    proximaManutencao date,
    funcionando tinyint(1),
    constraint chk_funcionando check (funcionando in(0, 1)),
    fk_colmeia int not null,
    constraint cfk_sensor_colmeia foreign key (fk_colmeia) references colmeia(id)
);

update sensor set proximaManutencao = date_add(ultimaManutencao, interval 3 month)
where ultimaManutencao is not null;

-- tabela leitura_temperatura
create table leitura_temperatura (
    id int primary key auto_increment,
    temperatura decimal(5,2) not null,
    dataHora datetime default current_timestamp,
    fk_sensor int not null,
    constraint cfk_leitura_sensor foreign key (fk_sensor) references sensor(id)
);

-- tabela alerta
create table alerta (
    id int primary key auto_increment,
    tipoAlerta varchar(45) not null,
    dataHora datetime default current_timestamp,
    status_alerta tinyint(1) default 0,
    constraint chk_status check (status_alerta in(0, 1)),
    fk_leitura_temperatura int not null,
    constraint cfk_alerta_leitura foreign key (fk_leitura_temperatura) references leitura_temperatura(id)
);

/* INSERTS */

INSERT INTO empresa (nome_fantasia, razao_social, cnpj, ativo, codigo_ativacao) VALUES
('Ouro do Mel', 'Apiario Ouro do Mel Ltda', '12345678000195', 1, 'MEL2026A'),
('Serra Verde Mel', 'Meliponario Serra Verde Ltda', '98765432000110', 1, 'VERDE88X'),
('Vale das Flores', 'Apiarios Vale das Flores S.A.', '45678912000133', 1, 'FLORES99'),
('Colmeia Real', 'Colmeia Real Produtos Naturais Ltda', '74185296000155', 1, 'REAL7744');

INSERT INTO apiario (nome, fk_empresa) VALUES
('Apiário Flores da Floresta', 1),
('Apiário Pouso Alegre', 2),
('Apiário Montanha Alta', 3),
('Apiário Serra Azul', 4);
	
INSERT INTO unidade_federativa (sigla, estado) VALUES
('AC', 'Acre'),
('AL', 'Alagoas'),
('AP', 'Amapá'),
('AM', 'Amazonas'),
('BA', 'Bahia'),
('CE', 'Ceará'),
('DF', 'Distrito Federal'),
('ES', 'Espírito Santo'),
('GO', 'Goiás'),
('MA', 'Maranhão'),
('MT', 'Mato Grosso'),
('MS', 'Mato Grosso do Sul'),
('MG', 'Minas Gerais'),
('PA', 'Pará'),
('PB', 'Paraíba'),
('PR', 'Paraná'),
('PE', 'Pernambuco'),
('PI', 'Piauí'),
('RJ', 'Rio de Janeiro'),
('RN', 'Rio Grande do Norte'),
('RS', 'Rio Grande do Sul'),
('RO', 'Rondônia'),
('RR', 'Roraima'),
('SC', 'Santa Catarina'),
('SP', 'São Paulo'),
('SE', 'Sergipe'),
('TO', 'Tocantins');

INSERT INTO cidade (cidade, fk_estado) VALUES
('São José dos Campos', 25),
('Pouso Alegre', 13),
('Nova Friburgo', 19),
('Extrema', 13);

INSERT INTO endereco (rua, numero, bairro, cep, complemento, fk_apiario, fk_cidade) VALUES
('Estrada das Meliponas', 'S/N', 'Zona Rural', '12940000', 'Sítio Boa Vista - Gleba B', 1, 1),
('Rodovia Fernão Dias', 'KM 855', 'Sertãozinho', '37550000', 'Próximo ao alambique', 2, 2),
('Estrada do Vento', '100', 'Alto da Serra', '28600000', 'Fazenda Esperança', 3, 3),
('Estrada do Juncal', 'S/N', 'Juncal', '37640000', 'Sítio Serra Azul', 4, 4);	

INSERT INTO colmeia (descricao, dataCriacao, fk_apiario) VALUES
('1', '2024-02-01', 1),
('2', '2024-02-01', 1),
('3', '2024-02-01', 1),
('4', '2024-02-01', 1),
('5', '2024-02-01', 1),
('6', '2024-02-01', 1),
('7', '2024-02-01', 1),
('8', '2024-02-01', 1),
('9', '2024-02-01', 1),
('10', '2024-02-01', 1),
('11', '2024-02-01', 1),
('1', '2024-04-05', 2),
('2', '2024-04-05', 2),
('3', '2024-04-05', 2),
('4', '2024-04-05', 2),
('5', '2024-04-05', 2),
('6', '2024-04-05', 2),
('7', '2024-04-05', 2),
('8', '2024-04-05', 2),
('9', '2024-04-05', 2),
('10', '2024-04-05', 2),
('11', '2024-04-05', 2),
('1', '2024-05-20', 3),
('2', '2024-05-20', 3),
('3', '2024-05-20', 3),
('4', '2024-05-20', 3),
('5', '2024-05-20', 3),
('6', '2024-05-20', 3),
('7', '2024-05-20', 3),
('8', '2024-05-20', 3),
('9', '2024-05-20', 3),
('10', '2024-05-20', 3),
('11', '2024-05-20', 3),
('1', '2024-07-15', 4),
('2', '2024-07-15', 4),
('3', '2024-07-15', 4),
('4', '2024-07-15', 4),
('5', '2024-07-15', 4),
('6', '2024-07-15', 4),
('7', '2024-07-15', 4),
('8', '2024-07-15', 4),
('9', '2024-07-15', 4),
('10', '2024-07-15', 4),
('11', '2024-07-15', 4);

INSERT INTO sensor (dataInstalacao, ultimaManutencao, funcionando, fk_colmeia) VALUES
('2024-02-02', '2026-01-10', 1, 1),
('2024-02-02', '2026-01-10', 1, 2),
('2024-02-02', '2026-01-10', 1, 3),
('2024-02-02', '2026-01-10', 1, 4),
('2024-02-02', '2026-01-10', 1, 5),
('2024-02-02', '2026-01-10', 1, 6),
('2024-02-02', '2026-01-10', 1, 7),
('2024-02-02', '2026-01-10', 1, 8),
('2024-02-02', '2026-01-10', 1, 9),
('2024-02-02', '2026-01-10', 1, 10),
('2024-02-02', '2026-01-10', 1, 11),
('2024-04-06', '2026-02-01', 1, 12),
('2024-04-06', '2026-02-01', 1, 13),
('2024-04-06', '2026-02-01', 1, 14),
('2024-04-06', '2026-02-01', 1, 15),
('2024-04-06', '2026-02-01', 1, 16),
('2024-04-06', '2026-02-01', 1, 17),
('2024-04-06', '2026-02-01', 1, 18),
('2024-04-06', '2026-02-01', 1, 19),
('2024-04-06', '2026-02-01', 1, 20),
('2024-04-06', '2026-02-01', 1, 21),
('2024-04-06', '2026-02-01', 1, 22),
('2024-05-21', '2026-03-01', 1, 23),
('2024-05-21', '2026-03-01', 1, 24),
('2024-05-21', '2026-03-01', 1, 25),
('2024-05-21', '2026-03-01', 1, 26),
('2024-05-21', '2026-03-01', 1, 27),
('2024-05-21', '2026-03-01', 1, 28),
('2024-05-21', '2026-03-01', 1, 29),
('2024-05-21', '2026-03-01', 1, 30),
('2024-05-21', '2026-03-01', 1, 31),
('2024-05-21', '2026-03-01', 1, 32),
('2024-05-21', '2026-03-01', 1, 33),
('2024-07-16', '2026-05-05', 1, 34),
('2024-07-16', '2026-05-05', 1, 35),
('2024-07-16', '2026-05-05', 1, 36),
('2024-07-16', '2026-05-05', 1, 37),
('2024-07-16', '2026-05-05', 1, 38),
('2024-07-16', '2026-05-05', 1, 39),
('2024-07-16', '2026-05-05', 1, 40),
('2024-07-16', '2026-05-05', 1, 41),
('2024-07-16', '2026-05-05', 1, 42),
('2024-07-16', '2026-05-05', 1, 43),
('2024-07-16', '2026-05-05', 0, 44);

-- consultar os dados de todas as tabelas
select * from empresa;
select * from apiario;
select * from endereco;
select * from colmeia;
select * from sensor;
select * from leitura_temperatura;
select * from alerta;
select * from funcionarios;

-- qual empresa é responsável por cada apiário?
select
empresa.nome_fantasia AS 'Nome empresa',
apiario.nome AS 'Nome apiário',
endereco.rua as 'Endereço apiário'
from empresa
join apiario on apiario.fk_empresa = empresa.id
join endereco on endereco.fk_apiario = apiario.id;

-- quais colmeias pertencem a cada apiário?
select
apiario.nome,
colmeia.descricao,
colmeia.dataCriacao
from colmeia
join apiario on colmeia.fk_apiario = apiario.id;

-- qual sensor está instalado em cada colmeia e ele está funcionando?
select
colmeia.id,
sensor.modelo,
sensor.ultimaManutencao,
case
when sensor.funcionando = 1 then 'sensor ativo'
else 'sensor inativo' 
end as 'status sensor'
from colmeia
join sensor on sensor.fk_colmeia = colmeia.id;

-- qual temperatura foi registrada em cada colmeia e em que horário?
select
colmeia.id,
apiario.id,
leitura_temperatura.temperatura,
date_format(leitura_temperatura.dataHora, '%d/%m/%Y %H:%i:%s') as 'data e hora'
from colmeia
join sensor on sensor.fk_colmeia = colmeia.id
join leitura_temperatura on leitura_temperatura.fk_sensor = sensor.id
join apiario on colmeia.fk_apiario = apiario.id
where apiario.id = 1;

-- qual colmeia registrou uma temperatura associada a um alerta?
select
colmeia.id,
leitura_temperatura.temperatura,
alerta.dataHora,
alerta.tipoAlerta,
case
when alerta.status_alerta = 0 then 'Pendente'
else 'Resolvido'
end as 'Status Alerta',
case
	when alerta.status_alerta = 0 then 'alerta vermelho'
	else 'alerta verde' 
end as 'alertas'
from colmeia
join sensor on sensor.fk_colmeia = colmeia.id
join leitura_temperatura on leitura_temperatura.fk_sensor = sensor.id
join alerta on alerta.fk_leitura_temperatura = leitura_temperatura.id
order by colmeia.id;

-- selects principais de cada tabela
select
empresa.nome_fantasia,
case empresa.ativo
when 1 then 'Ativo'
when 0 then 'Inativo'
else 'Inválido'
end as situacao
from empresa;

select
colmeia.id as 'Id Colmeia',
sensor.modelo as 'Modelo Sensor',
case
when sensor.ultimaManutencao is null then 'Nunca teve manutenção'
else concat(datediff(curdate(), sensor.ultimaManutencao), ' dias atrás')
end as 'Status Manutenção'
from sensor
join colmeia on sensor.fk_colmeia = colmeia.id;

select * from leitura_temperatura;
select * from sensor;
select * from colmeia;

select
concat(leitura_temperatura.temperatura, ' ºC ') as temperatura,
date_format(leitura_temperatura.dataHora, '%d/%m/%Y %H:%i:%s') as 'Data e hora',
case
when leitura_temperatura.temperatura between 34 and 36 then 'Normal'
when leitura_temperatura.temperatura > 36 then 'Temperatura elevada, precisa de atenção'
when leitura_temperatura.temperatura < 34 then 'Temperatura abaixo do ideal, precisa de atenção'
end as classificacao
from leitura_temperatura
join sensor on leitura_temperatura.fk_sensor = sensor.id
join colmeia on sensor.fk_colmeia = colmeia.id
join apiario on colmeia.fk_apiario = apiario.id
where apiario.id = 1;

-- View para autenticação do usuário

create view vw_autenticacao_usuario as
select funcionarios.id, funcionarios.nome, funcionarios.senha,
funcionarios.email, funcionarios.fk_empresa,
apiario.id AS fk_apiario from funcionarios
join empresa on empresa.id = funcionarios.fk_empresa
left join apiario on apiario.fk_empresa = empresa.id;

/* Kpis, Gráficos e Tabelas abaixo:*/

/* kpi 1 - Exemplo de como deve ficar no painel:

colmeia com temperatura fora do padrão
	qtd colmeias - total de colmeias
		4 	     / 	     12
	Quais? colmeias : 1, 4, 5, 6
    
*/

-- TODAS AS INFORMAÇÕES

create view vw_kpi1_todas_informacoes as
select
	s.id 'Número da Colmeia',
    lt.temperatura 'Temperatura Registrada',
    case 
		when lt.temperatura >= 34 and lt.temperatura <= 36 then 'Temperatura adequada'
        when lt.temperatura < 34 then 'Processo de Adaptação'
        when lt.temperatura < 38 then 'Temperatura acima do normal'
        else 'Enxameação acontencendo'
    end as 'Colmeias fora do padrão'
    from sensor s
		join leitura_temperatura lt 
			on lt.fk_sensor = s.id
		join colmeia as c
			on s.fk_colmeia = c.id
		join apiario as a
			on c.fk_apiario = a.id
	group by s.id,temperatura;
    
    
-- QUANTIDADE DE COLMEIAS

create view vw_kpi1_qnt_colmeias as
select
    c.fk_apiario,
    count(*) as qtd_colmeias
from colmeia c
group by c.fk_apiario;
    
-- QUANTIDADE DE COLMEIAS EM ALERTA

create view vw_kpi1_qnt_colmeias_em_alerta as
select
    fk_apiario,
    count(*) as qtd_colmeias_alertas
from vw_kpi1_colmeias_em_alerta
group by fk_apiario;

-- COLMEIAS QUE ESTÃO COM ALERTA

create or replace view vw_kpi1_colmeias_em_alerta as
select
    c.fk_apiario,
    c.descricao as colmeia,
    lt.temperatura as temperatura_registrada,
    case
        when lt.temperatura < 34 then 'Processo de Adaptação'
        when lt.temperatura > 36 and lt.temperatura <= 38 then 'Atenção às colmeias'
        when lt.temperatura > 38 then 'Enxameação acontecendo'
        else 'Temperatura normal'
    end as status_colmeia
from colmeia c
join sensor s on s.fk_colmeia = c.id
join leitura_temperatura lt on lt.fk_sensor = s.id
join (
    select
        s2.fk_colmeia,
        max(lt2.id) as ultima_leitura
    from sensor s2
    join leitura_temperatura lt2
        on lt2.fk_sensor = s2.id
    group by s2.fk_colmeia
) ultimas on ultimas.ultima_leitura = lt.id
where lt.temperatura < 34 or lt.temperatura > 36;

/* kpi2 - Exemplo de como deve ficar no painel:

colmeias em processo de enxameação
			1
colmeias: 5 - o que fazer? 

*/

create view vw_kpi2_qnt_colmeias_enxameacao as
select
    fk_apiario,
    count(*) as qtd_colmeias
from vw_kpi2_colmeias_em_enxameacao
group by fk_apiario;

create view vw_kpi2_colmeias_em_enxameacao as
select
    c.fk_apiario,
    c.descricao as colmeia
from colmeia c
join sensor s on s.fk_colmeia = c.id
join leitura_temperatura lt on lt.fk_sensor = s.id
join (
    select
        s2.fk_colmeia,
        max(lt2.id) as ultima_leitura
    from sensor s2
    join leitura_temperatura lt2
        on lt2.fk_sensor = s2.id
    group by s2.fk_colmeia
) ultimas on ultimas.ultima_leitura = lt.id
where lt.temperatura > 38;


/* kpi3 - Exemplo de como deve ficar no painel:

colmeias em processo de adaptação
			1
colmeias: 5 - o que fazer? 

*/


create view vw_kpi3_colmeias_em_adaptacao as
select
    c.fk_apiario,
    c.descricao as colmeia
from colmeia c
join sensor s on s.fk_colmeia = c.id
join leitura_temperatura lt on lt.fk_sensor = s.id
join (
    select
        s2.fk_colmeia,
        max(lt2.id) as ultima_leitura
    from sensor s2
    join leitura_temperatura lt2
        on lt2.fk_sensor = s2.id
    group by s2.fk_colmeia
) ultimas on ultimas.ultima_leitura = lt.id
where lt.temperatura < 34;


create view vw_kpi3_qnt_colmeias_adaptacao as
select
    fk_apiario,
    count(*) as qtd_colmeias_adaptacao
from vw_kpi3_colmeias_em_adaptacao
group by fk_apiario;


/*kpi 4 - Exemplo de como deve ficar no painel:

	status do sensor - total 12
	   ativo: 11 | Inativo: 1
   Qual Sensor? sensor com falha: 11 

*/

create view vw_kpi4_qnt_colmeias as
select
	c.fk_apiario,
    count(s.id) as qtd_ativos
from sensor s
join colmeia c on s.fk_colmeia = c.id
where s.funcionando = 1
group by c.fk_apiario;
	
create view vw_kpi4_qnt_colmeias_falhas as
select
    c.fk_apiario,
    count(s.id) as qtd_inativos
from sensor s
join colmeia c on s.fk_colmeia = c.id
where s.funcionando = 0
group by c.fk_apiario;

create view vw_kpi4_colmeias_problemas as
select distinct
    c.fk_apiario,
    c.descricao as colmeia
from sensor s
join colmeia c on s.fk_colmeia = c.id
where s.funcionando = 0;
    
/* Views para grafico, tabela de sensores e alertas*/

-- Gráfico - apenas a última leitura de cada colmeia do apiário

create view vw_grafico as
select colmeia.descricao, colmeia.fk_apiario, leitura_temperatura.temperatura, 
date_format(leitura_temperatura.dataHora, '%d/%m/%Y %H:%i:%s') as ultimaAtualizacao from colmeia
join sensor on sensor.fk_colmeia = colmeia.id
join leitura_temperatura on leitura_temperatura.fk_sensor = sensor.id
where leitura_temperatura.id in (
      select max(lt2.id)
      from leitura_temperatura lt2
      join sensor s2 on lt2.fk_sensor = s2.id
      group by s2.fk_colmeia
  )
order by colmeia.id;

-- Status dos sensores - com data formatada

create view vw_status_sensores as
select colmeia.descricao, colmeia.fk_apiario,
date_format(sensor.ultimaManutencao, '%d/%m/%Y') as ultimamanutencao,
date_format(sensor.proximaManutencao, '%d/%m/%Y') as proximaManutencao,
sensor.funcionando
from colmeia
join sensor on sensor.fk_colmeia = colmeia.id;

-- Alertas recentes - com data formatada e ordenados do mais novo para o mais antigo

create view vw_alertas_recentes as
select colmeia.descricao, colmeia.fk_apiario, leitura_temperatura.temperatura,
date_format(leitura_temperatura.dataHora, '%d/%m/%Y %H:%i:%s') as dataHora from colmeia
join sensor on sensor.fk_colmeia = colmeia.id
join leitura_temperatura on leitura_temperatura.fk_sensor = sensor.id
order by leitura_temperatura.dataHora desc;
