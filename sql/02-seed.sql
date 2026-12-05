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

-- TODO: colaborador

-- TODO: curador

-- TODO: historiador

-- TODO: administrador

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