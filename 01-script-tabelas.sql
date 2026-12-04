-- =====================================================================
-- Acervo Rosa-da-Fonseca - QXD0011 Fundamentos de Bancos de Dados
-- Script de criacao das estruturas (PostgreSQL)
-- Pode ser executado do zero: remove as tabelas se ja existirem.
-- =====================================================================
SET client_encoding = 'UTF8';

DROP TABLE IF EXISTS
    alteracao, moderacao, consentimento_uso, consentimento,
    classifica, fundamenta, vinculo, cita, passa_se_em, participa,
    ocorre_em, relato, documento, manifestacao, personagem, local,
    registro, narrador, fonte, categoria, usuario
CASCADE;

-- ---------------------------------------------------------------------
-- USUARIO
-- Especializacao (Colaborador / Curador -> Historiador e Administrador)
-- mapeada em uma unica tabela, identificada pelo atributo perfil.
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    perfil VARCHAR(15)  NOT NULL DEFAULT 'Colaborador',
    status_conta VARCHAR(10)  NOT NULL DEFAULT 'Ativa',
    
	-- Condição de participação: total e disjunta
    CONSTRAINT ck_usuario_perfil
        CHECK (perfil IN ('Colaborador', 'Historiador', 'Administrador')),
    CONSTRAINT ck_usuario_status
        CHECK (status_conta IN ('Ativa', 'Inativa', 'Banida')),
    -- Documento que justifica o cargo e obrigatorio para o historiador
    CONSTRAINT ck_usuario_documento
        CHECK (perfil <> 'Historiador' OR documento_cargo IS NOT NULL),
    -- Permite que Moderacao e Alteracao referenciem (id, perfil)
    CONSTRAINT uq_usuario_id_perfil UNIQUE (id, perfil)
);

CREATE TABLE usuario (
    id				SERIAL PRIMARY KEY,
    nome			VARCHAR(120) NOT NULL,
    email			VARCHAR(160) NOT NULL UNIQUE,
    senha			VARCHAR(255) NOT NULL,
    perfil			VARCHAR(15)  NOT NULL DEFAULT 'Colaborador',
    status_conta	VARCHAR(10)  NOT NULL DEFAULT 'Ativa',
	-- Condição de participação: total e disjunta
    CONSTRAINT ck_usuario_perfil
        CHECK (perfil IN ('Colaborador', 'Historiador', 'Administrador')),
    CONSTRAINT ck_usuario_status
        CHECK (status_conta IN ('Ativa', 'Inativa', 'Banida')),
);

CREATE TABLE colaborador (
	id INTEGER PRIMARY KEY REFERENCES TO usuario(id) ON DELETE CASCADE
);

CREATE TABLE curador (
	id INTEGER PRIMARY KEY REFERENCES TO usuario(id) ON DELETE CASCADE
);

CREATE TABLE historiador (
	id INTEGER PRIMARY KEY REFERENCES TO curador(id) ON DELETE CASCADE,
	documento_cargo VARCHAR(200) NOT NULL
);

CREATE TABLE administrador (
	id INTEGER PRIMARY KEY REFERENCES TO id(curador) ON DELETE CASCADE
);

CREATE TABLE narrador (
    id		SERIAL PRIMARY KEY,
    nome	VARCHAR(160) NOT NULL,
    vivo	BOOLEAN NOT NULL
);

-- ---------------------------------------------------------------------
-- RELAÇÕES AUXILIÁRES A REGISTRO
-- categoria e fonte
-- ---------------------------------------------------------------------

CREATE TABLE categoria (
    id			SERIAL PRIMARY KEY,
    nome		VARCHAR(80) NOT NULL UNIQUE,
    descricao	TEXT
);

CREATE TABLE fonte (
    id SERIAL PRIMARY KEY,
    referencia TEXT NOT NULL,
    tipo VARCHAR(15) NOT NULL,
    CONSTRAINT ck_fonte_tipo
        CHECK (tipo IN ('Documento', 'Publicacao', 'Testemunho'))
);

-- ---------------------------------------------------------------------
-- REGISTRO (superclasse) e subclasses
-- Cada subclasse tem como chave primaria o id do registro (PK + FK).
-- ---------------------------------------------------------------------

-- Para o caso do cadastro de registros aprovado automaticamente por um historiador,
-- deve ser feito manualmente no momento da inserção no status do registro.
CREATE TABLE registro (
    id                SERIAL PRIMARY KEY,
    titulo            VARCHAR(200) NOT NULL,
    descricao         TEXT         NOT NULL,
    status            VARCHAR(10)  NOT NULL DEFAULT 'Pendente',
    data_envio        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    posterior_periodo BOOLEAN      NOT NULL DEFAULT FALSE,
    excluido          BOOLEAN      NOT NULL DEFAULT FALSE,
    id_autor          INTEGER      NOT NULL REFERENCES usuario(id),
    CONSTRAINT ck_registro_status
        CHECK (status IN ('Pendente', 'Aprovado', 'Rejeitado'))
);

CREATE TABLE local (
    id_local            INTEGER PRIMARY KEY REFERENCES registro(id) ON DELETE CASCADE,
    tipo                VARCHAR(40)  NOT NULL,
    municipio           VARCHAR(80)  NOT NULL,
    estado              CHAR(2)      NOT NULL,
    endereco            VARCHAR(200),
	altitude			NUMERIC(8,2),
    latitude            NUMERIC(9,6),
    longitude           NUMERIC(9,6),
	estado_conservacao  VARCHAR(60),
	CONSTRAINT ck_local_altitude  CHECK (altitude BETWEEN -500 AND 9000)
    CONSTRAINT ck_local_latitude  CHECK (latitude  BETWEEN -90  AND 90),
    CONSTRAINT ck_local_longitude CHECK (longitude BETWEEN -180 AND 180),
	CONSTRAIN
    -- coordenadas: ou as duas ou nenhuma, como são originadas de atributo composto, existem juntas
    CONSTRAINT ck_local_coordenadas
        CHECK ((latitude IS NULL) = (longitude IS NULL))
	CONSTRAINT ck_local_altitude_coord
    	CHECK (altitude IS NULL OR latitude IS NOT NULL),
);

CREATE TABLE personagem (
    id_personagem            INTEGER PRIMARY KEY REFERENCES registro(id) ON DELETE CASCADE,
    situacao                 VARCHAR(20) NOT NULL,
    apelido                  VARCHAR(80),
    data_nascimento          DATE,
    data_falecimento_desap   DATE,
    municipio_origem         VARCHAR(80),
    estado_origem            CHAR(2),
    CONSTRAINT ck_personagem_situacao
        CHECK (situacao IN ('Vitima', 'Desaparecido', 'Militante local', 'Militar', 'Outra')),
    CONSTRAINT ck_personagem_datas -- Condição para o sentido das datas
        CHECK (data_nascimento IS NULL OR data_falecimento_desap IS NULL
               OR data_falecimento_desap >= data_nascimento)
);

CREATE TABLE manifestacao (
    id_manifestacao  INTEGER PRIMARY KEY REFERENCES registro(id) ON DELETE CASCADE,
    tipo             VARCHAR(40) NOT NULL,
    data             DATE        NOT NULL
);

CREATE TABLE documento (
    id_documento    INTEGER PRIMARY KEY REFERENCES registro (id) ON DELETE CASCADE,
    arquivo         VARCHAR(255) NOT NULL, -- nome do arquivo
    tipo_midia      VARCHAR(3)   NOT NULL,
    tamanho         INTEGER      NOT NULL, -- em bytes
    direitos_fonte  VARCHAR(255) NOT NULL,
    data_documento  DATE,
    CONSTRAINT ck_documento_midia
        CHECK (tipo_midia IN ('JPG', 'PNG', 'PDF', 'MP3', 'MP4')),
    -- limite de 20 MB por arquivo (RF06)
    CONSTRAINT ck_documento_tamanho
        CHECK (tamanho > 0 AND tamanho <= 20 * 1024 * 1024)
);

CREATE TABLE relato (
    id_relato    INTEGER PRIMARY KEY REFERENCES registro (id) ON DELETE CASCADE,
    texto        TEXT    NOT NULL,
    data_fato    DATE,
    id_narrador  INTEGER NOT NULL REFERENCES narrador (id)   -- Narra (1:N) entre narrador e relato
);

-- ---------------------------------------------------------------------
-- Relacionamentos N:M
-- ---------------------------------------------------------------------

-- Entre registro e fonte
CREATE TABLE fundamenta (
    id_fonte     INTEGER NOT NULL REFERENCES fonte(id) ON DELETE CASCADE,
    id_registro  INTEGER NOT NULL REFERENCES registro(id) ON DELETE CASCADE,
    PRIMARY KEY (id_fonte, id_registro)
);

--  Entre registro e categoria
CREATE TABLE classifica (
    id_categoria  INTEGER NOT NULL REFERENCES categoria(id) ON DELETE CASCADE,
    id_registro   INTEGER NOT NULL REFERENCES registro(id) ON DELETE CASCADE,
    PRIMARY KEY (id_categoria, id_registro)
);

-- Entre Personagem e Relato
CREATE TABLE cita (
    id_relato      INTEGER NOT NULL REFERENCES relato(id_relato) ON DELETE CASCADE,
    id_personagem  INTEGER NOT NULL REFERENCES personagem(id_personagem),
    PRIMARY KEY (id_relato, id_personagem)
);

-- Entre Personagem e Manifestação
CREATE TABLE participa (
    id_personagem    INTEGER NOT NULL REFERENCES personagem(id_personagem) ON DELETE CASCADE,
    id_manifestacao  INTEGER NOT NULL REFERENCES manifestacao(id_manifestacao) ON DELETE CASCADE,
    papel            VARCHAR(12) NOT NULL,
    PRIMARY KEY (id_personagem, id_manifestacao, papel),
    CONSTRAINT ck_participa_papel
        CHECK (papel IN ('Participante', 'Organizador'))
);

-- Entre local e relato
CREATE TABLE passa_se_em (
    id_relato  INTEGER NOT NULL REFERENCES relato (id_relato) ON DELETE CASCADE,
    id_local   INTEGER NOT NULL REFERENCES local (id_local),
    PRIMARY KEY (id_relato, id_local)
);

-- Entre local e manifestação
CREATE TABLE ocorre_em (
    id_local         INTEGER NOT NULL REFERENCES local(id_local) ON DELETE CASCADE,
    id_manifestacao  INTEGER NOT NULL REFERENCES manifestacao(id_manifestacao) ON DELETE CASCADE,
    PRIMARY KEY (id_local, id_manifestacao)
);

CREATE TABLE vinculo (
    id_registro_origem   INTEGER NOT NULL REFERENCES registro(id) ON DELETE CASCADE,
    id_registro_destino  INTEGER NOT NULL REFERENCES registro(id) ON DELETE CASCADE,
    tipo_relacao         VARCHAR(40) NOT NULL,
    descricao            TEXT,
    PRIMARY KEY (id_registro_origem, id_registro_destino, tipo_relacao),
    -- um registro nao se liga a ele mesmo
    CONSTRAINT ck_vinculo_distintos
        CHECK (id_registro_origem <> id_registro_destino)
);

-- ---------------------------------------------------------------------
-- CONSENTIMENTO (situacao e derivada: valido enquanto data_revogacao
-- for nula). Um relato pode ter varios termos ao longo do tempo, mas
-- no maximo um valido por vez.
-- ---------------------------------------------------------------------
CREATE TABLE consentimento (
    id              SERIAL PRIMARY KEY,
    data_registro   DATE        NOT NULL DEFAULT CURRENT_DATE,
    data_revogacao  DATE,
    forma_registro  VARCHAR(40) NOT NULL,
    id_relato       INTEGER NOT NULL REFERENCES relato(id_relato) ON DELETE CASCADE,     -- Possui (N:1) com relato
    id_usuario      INTEGER NOT NULL REFERENCES usuario id) ON DELETE CASCADE,           -- Registra (N:1) com usuário
    CONSTRAINT ck_consentimento_datas
        CHECK (data_revogacao IS NULL OR data_revogacao >= data_registro)
);


CREATE UNIQUE INDEX uq_consentimento_valido
    ON consentimento (id_relato) WHERE data_revogacao IS NULL;

-- Atributo multivalorado 'autorizações'
CREATE TABLE consentimento_uso (
    id_consentimento  INTEGER NOT NULL REFERENCES consentimento (id) ON DELETE CASCADE,
    uso               VARCHAR(10) NOT NULL,
    PRIMARY KEY (id_consentimento, uso),
    CONSTRAINT ck_consentimento_uso CHECK (uso IN ('Texto', 'Imagem', 'Voz'))
);

-- ---------------------------------------------------------------------
-- MODERACAO e ALTERACAO (entidades fracas de Curador/Historiador e Registro)
-- A chave estrangeira composta (id, perfil) garante, sem gatilho, que so
-- historiador ou administrador modera, e que so historiador altera.
-- ---------------------------------------------------------------------
CREATE TABLE moderacao (
    id_curador     INTEGER     NOT NULL REFERENCES TO curador(id) ON DELETE CASCADE,
    perfil_curador VARCHAR(15) NOT NULL REFERENCES TO usuario(perfil),
    id_registro    INTEGER     NOT NULL REFERENCES registro(id) ON DELETE CASCADE,
    data_hora      TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decisao        VARCHAR(10) NOT NULL,
    justificativa  TEXT,
    PRIMARY KEY (id_curador, id_registro, data_hora),
    FOREIGN KEY (id_curador, perfil_curador) REFERENCES usuario (id, perfil),
    CONSTRAINT ck_moderacao_perfil
        CHECK (perfil_curador IN ('Historiador', 'Administrador')),
    CONSTRAINT ck_moderacao_decisao
        CHECK (decisao IN ('Aprovado', 'Rejeitado')),
    -- a rejeicao exige justificativa
    CONSTRAINT ck_moderacao_justificativa
        CHECK (decisao = 'Aprovado' OR justificativa IS NOT NULL)
);

CREATE TABLE alteracao (
    id_historiador     INTEGER     NOT NULL REFERENCES TO historiador(id),
    perfil_historiador VARCHAR(15) NOT NULL DEFAULT 'Historiador',
    id_registro        INTEGER     NOT NULL REFERENCES registro (id),
    data_hora          TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    acao               VARCHAR(10) NOT NULL,
    justificativa      TEXT        NOT NULL,
    PRIMARY KEY (id_historiador, id_registro, data_hora),
    FOREIGN KEY (id_historiador, perfil_historiador) REFERENCES usuario (id, perfil),
    CONSTRAINT ck_alteracao_perfil CHECK (perfil_historiador = 'Historiador'),
    CONSTRAINT ck_alteracao_acao CHECK (acao IN ('Edicao', 'Exclusao'))
);
