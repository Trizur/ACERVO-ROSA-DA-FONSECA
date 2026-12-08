-- =====================================================================
-- Acervo Rosa-da-Fonseca - QXD0011 Fundamentos de Bancos de Dados
-- Script de povoamento das tabelas (PostgreSQL)

-- Execute depois do 01-script.sql.
-- Todos os dados sao ficticios: foram criados apenas para demonstrar o
-- funcionamento do banco e das telas.
-- Pode ser executado de novo: limpa as tabelas antes de inserir.
-- =====================================================================

SET client_encoding = 'UTF8';

BEGIN;

TRUNCATE
    alteracao, moderacao, consentimento_uso, consentimento,
    classifica, fundamenta, vinculo, cita, passa_se_em, participa,
    ocorre_em, relato, documento, manifestacao, personagem, local,
    registro, narrador, fonte, categoria,
    administrador, historiador, curador, colaborador, usuario
RESTART IDENTITY CASCADE;

-- ---------------------------------------------------------------------
-- 1. USUARIOS e seus perfis
-- ---------------------------------------------------------------------
-- TODO: usuario
-- =====================================================================
-- POVOAMENTO: usuario e especializações
-- Ids explícitos para que registro.id_autor e consentimento.id_usuario
=====================================================================

INSERT INTO usuario (id, nome, email, senha, status_conta) VALUES
(1, 'Helena Albuquerque',  'helena.albuquerque@acervo.org',  'hash_demo_helena_01',  'Ativa'),
(2, 'Carlos Eduardo Lima', 'carlos.lima@acervo.org',         'hash_demo_carlos_02',  'Ativa'),
(3, 'Marta Siqueira',      'marta.siqueira@acervo.org',      'hash_demo_marta_03',   'Ativa'),
(4, 'João Pedro Nogueira', 'joao.nogueira@email.com',        'hash_demo_joao_04',    'Ativa'),
(5, 'Francisca Ribeiro',   'francisca.ribeiro@email.com',    'hash_demo_fran_05',    'Ativa'),
(6, 'Antônio Bezerra',     'antonio.bezerra@email.com',      'hash_demo_antonio_06', 'Ativa'),
(7, 'Luciana Monteiro',    'luciana.monteiro@email.com',     'hash_demo_luciana_07', 'Ativa'),
(8, 'Rafael Oliveira',     'rafael.oliveira@email.com',      'hash_demo_rafael_08',  'Inativa'),
(9, 'Sebastião Cavalcante','sebastiao.cavalcante@email.com', 'hash_demo_sebas_09',   'Banida');

-- Colaboradores (perfil inicial de todo cadastro)
INSERT INTO colaborador (id) VALUES (4), (5), (6), (7), (8), (9);

-- Curadores (superclasse de Historiador e Administrador)
INSERT INTO curador (id) VALUES (1), (2), (3);

-- Administrador (não é autor de registros)
INSERT INTO administrador (id) VALUES (1);

-- Historiadores/Pesquisadores
INSERT INTO historiador (id, documento_cargo) VALUES
(2, 'Diploma de Doutorado em História - UFC'),
(3, 'Declaração de vínculo com o Núcleo de Pesquisa em Memória - UFC');

-- Ajusta a sequência para o CRUD continuar a partir do id 10
SELECT setval('usuario_id_seq', (SELECT MAX(id) FROM usuario));


-- colaborador
INSERT INTO colaborador (id) VALUES
(4), (5), (6), (7), (8), (9);

-- curador (superclasse de historiador e administrador)
INSERT INTO curador (id) VALUES
(1), (2), (3);

-- historiador
INSERT INTO historiador (id, documento_cargo) VALUES
(2, 'Diploma de Doutorado em História - UFC'),
(3, 'Declaração de vínculo com o Núcleo de Pesquisa em Memória - UFC');

-- administrador
INSERT INTO administrador (id) VALUES
(1);

-- ---------------------------------------------------------------------
-- 2. TABELAS INDEPENDENTES: categoria, fonte e narrador
-- As categorias 5 e 6 ficam sem uso: podem ser excluidas pela tela sem
-- erro. As categorias 1 a 4 estao em uso: excluir uma delas na tela
-- gera o erro de chave estrangeira (demonstracao da integridade).
-- ---------------------------------------------------------------------
-- TODO: categoria

-- TODO: fonte

-- TODO: narrador

-- ---------------------------------------------------------------------
-- 3. REGISTROS (superclasse)
-- ---------------------------------------------------------------------

-- TODO: registro

-- ---------------------------------------------------------------------
-- 4. SUBCLASSES (mesmo id do registro)
-- ---------------------------------------------------------------------
-- TODO: local

-- TODO: personagem

-- TODO: manifestacao

-- TODO: relato

-- TODO: documento

-- ---------------------------------------------------------------------
-- 5. RELACIONAMENTOS N:M
-- ---------------------------------------------------------------------
-- TODO: classifica

-- TODO: fundamenta

-- TODO: ocorre_em

-- TODO: passa_se_em

-- TODO: cita

-- TODO: vinculo

-- ---------------------------------------------------------------------
-- 6. CONSENTIMENTO
-- Relato 10 (narradora viva): termo 1 foi revogado e o termo 2 esta valido.
-- Relato 12 (narradora viva): o termo 3 foi revogado e o relato voltou a
-- Pendente. Relato 14 (narradora viva) ainda nao tem consentimento.
-- ---------------------------------------------------------------------

-- TODO: consentimento

-- ---------------------------------------------------------------------
-- 7. MODERACAO e ALTERACAO
-- Moderacao so para registros enviados por colaboradores. Nenhum curador
-- modera o proprio registro.
-- ---------------------------------------------------------------------

-- TODO: moderacao e alteracao