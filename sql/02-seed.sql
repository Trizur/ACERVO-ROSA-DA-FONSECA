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




-- ---------------------------------------------------------------------
-- 2. TABELAS INDEPENDENTES: categoria, fonte e narrador
-- As categorias 5 e 6 ficam sem uso: podem ser excluidas pela tela sem
-- erro. As categorias 1 a 4 estao em uso: excluir uma delas na tela
-- gera o erro de chave estrangeira (demonstracao da integridade).
-- ---------------------------------------------------------------------
-- TODO: categoria

-- TODO: fonte

-- TODO: narrador
INSERT INTO narrador (id, nome, vivo) VALUES
(1, 'Dona Tereza de Jesus', TRUE),
(2, 'Seu Raimundo Nonato',  TRUE),
(3, 'Maria das Dores',      TRUE),
(4, 'José Alves (in memoriam)', FALSE);
SELECT setval('narrador_id_seq', (SELECT MAX(id) FROM narrador));
-- ---------------------------------------------------------------------
-- 3. REGISTROS (superclasse)
-- ---------------------------------------------------------------------

-- TODO: registro
INSERT INTO registro (id, titulo, descricao, status, data_envio, posterior_periodo, excluido, id_autor) VALUES
-- Locais (1..3)
(1,  'Praça da Sé - Fortaleza',          'Ponto histórico de concentração estudantil e popular.',      'Aprovado',  '2025-02-10 09:00:00', FALSE, FALSE, 2),
(2,  'Sede do DCE da UFC',               'Espaço de articulação do movimento estudantil cearense.',   'Aprovado',  '2025-02-11 10:15:00', FALSE, FALSE, 4),
(3,  'Antigo DOPS - Ceará',              'Prédio utilizado como centro de detenção política.',        'Aprovado',  '2025-02-12 14:20:00', FALSE, FALSE, 3),
-- Personagens (4..6)
(4,  'Rosa da Fonseca',                  'Liderança estudantil e articuladora comunitária.',          'Aprovado',  '2025-02-13 11:00:00', FALSE, FALSE, 2),
(5,  'Bergson Gurjão Farias',            'Estudante de Química da UFC e militante.',                  'Aprovado',  '2025-02-14 16:30:00', FALSE, FALSE, 5),
(6,  'Padre Henrique Pereira Neto',      'Religioso atuante na defesa dos direitos humanos.',         'Pendente',  '2025-02-15 08:45:00', FALSE, FALSE, 6),
-- Manifestações (7..9)
(7,  'Passeata dos Estudantes de 1968',  'Mobilização contra a censura e repressão universitária.',   'Aprovado',  '2025-02-16 13:10:00', FALSE, FALSE, 4),
(8,  'Ato Público pela Anistia (1979)',  'Manifestação popular no centro de Fortaleza.',              'Aprovado',  '2025-02-17 15:00:00', FALSE, FALSE, 3),
(9,  'Vigília pelas Diretas Já (1984)',  'Ato cívico com participação de sindicatos e estudantes.',   'Rejeitado', '2025-02-18 17:40:00', FALSE, FALSE, 7),
-- Relatos (10..14) - alinhados aos comentários da seção 6
(10, 'Memórias das assembleias de 1968', 'Relato oral sobre a organização estudantil.',               'Aprovado',  '2025-02-19 09:30:00', FALSE, FALSE, 5),
(11, 'A resistência nos bairros',        'Depoimento sobre redes de apoio clandestinas.',             'Aprovado',  '2025-02-20 10:00:00', FALSE, FALSE, 2),
(12, 'O dia do fechamento do grêmio',    'Relato de testemunha ocular (consentimento revogado).',     'Pendente',  '2025-02-21 11:20:00', FALSE, FALSE, 6),
(13, 'Cartas da prisão',                 'Relato póstumo compilado a partir de cartas.',              'Aprovado',  '2025-02-22 14:00:00', TRUE,  TRUE,  4),
(14, 'Cotidiano sob vigilância',         'Relato de narradora viva aguardando termo.',                'Pendente',  '2025-02-23 16:10:00', FALSE, FALSE, 7);
SELECT setval('registro_id_seq', (SELECT MAX(id) FROM registro));
-- ---------------------------------------------------------------------
-- 4. SUBCLASSES (mesmo id do registro)
-- ---------------------------------------------------------------------
-- TODO: local
INSERT INTO local (id_local, tipo, municipio, estado, endereco, altitude, latitude, longitude, estado_conservacao) VALUES
(1, 'Praça pública', 'Fortaleza', 'CE', 'Praça da Sé, Centro',          16.00, -3.724500, -38.524100, 'Preservado'),
(2, 'Edificação',    'Fortaleza', 'CE', 'Av. da Universidade, Benfica', 21.50, -3.742100, -38.539200, 'Reformado'),
(3, 'Edificação',    'Fortaleza', 'CE', 'Rua Assunção, Centro',         18.00, -3.729800, -38.526700, 'Tombado');
-- TODO: personagem
INSERT INTO personagem (id_personagem, situacao, apelido, data_nascimento, data_falecimento_desap, municipio_origem, estado_origem) VALUES
(4, 'Militante local', 'Rosinha', '1947-05-12', NULL,         'Quixadá',   'CE'),
(5, 'Desaparecido',    NULL,      '1947-05-17', '1972-05-08', 'Fortaleza', 'CE'),
(6, 'Vitima',          NULL,      '1940-03-19', '1969-05-27', 'Recife',    'PE');
-- TODO: manifestacao
INSERT INTO manifestacao (id_manifestacao, tipo, data) VALUES
(7, 'Passeata',   '1968-06-26'),
(8, 'Ato público','1979-08-22'),
(9, 'Vigília',    '1984-04-16');
-- TODO: relato
INSERT INTO relato (id_relato, texto, data_fato, id_narrador) VALUES
(10, 'Lembro claramente de quando nos reunimos na escadaria...', '1968-06-26', 1),
(11, 'As reuniões aconteciam à noite nas associações...',       '1971-09-14', 4),
(12, 'Naquela manhã a polícia cercou todo o quarteirão...',      '1968-12-13', 2),
(13, 'As cartas chegavam dobradas dentro de livros...',          '1973-04-02', 4),
(14, 'A gente evitava falar nomes completos na rua...',          '1970-11-05', 3);
-- TODO: documento

-- ---------------------------------------------------------------------
-- 5. RELACIONAMENTOS N:M
-- ---------------------------------------------------------------------
-- TODO: classifica

-- TODO: fundamenta

-- TODO: ocorre_em
INSERT INTO ocorre_em (id_local, id_manifestacao) VALUES
(1, 7),
(2, 7),
(1, 8),
(3, 9);
-- TODO: passa_se_em

-- TODO: cita

-- TODO: vinculo


INSERT INTO participa (id_personagem, id_manifestacao, papel) VALUES
(4, 7, 'Organizador'),
(5, 7, 'Participante'),
(4, 8, 'Organizador'),
(6, 8, 'Participante'),
(4, 9, 'Participante');
-- ---------------------------------------------------------------------
-- 6. CONSENTIMENTO
-- Relato 10 (narradora viva): termo 1 foi revogado e o termo 2 esta valido.
-- Relato 12 (narradora viva): o termo 3 foi revogado e o relato voltou a
-- Pendente. Relato 14 (narradora viva) ainda nao tem consentimento.
-- ---------------------------------------------------------------------

-- TODO: consentimento
INSERT INTO consentimento (id, data_registro, data_revogacao, forma_registro, id_relato, id_usuario) VALUES
(1, '2025-02-19', '2025-03-01', 'Termo assinado digitalmente', 10, 2), -- revogado
(2, '2025-03-05', NULL,         'Termo assinado presencialmente', 10, 2), -- válido atual
(3, '2025-02-21', '2025-03-10', 'Gravação em áudio autorizada',  12, 3); -- revogado (sem substituto)

SELECT setval('consentimento_id_seq', (SELECT MAX(id) FROM consentimento));

--consentimento_uso
INSERT INTO consentimento_uso (id_consentimento, uso) VALUES
(1, 'Texto'),
(2, 'Texto'),
(2, 'Voz'),
(3, 'Texto'),
(3, 'Imagem'),
(3, 'Voz');
-- ---------------------------------------------------------------------
-- 7. MODERACAO e ALTERACAO
-- Moderacao so para registros enviados por colaboradores. Nenhum curador
-- modera o proprio registro.
-- ---------------------------------------------------------------------

-- TODO: moderacao e alteracao
INSERT INTO moderacao (id_curador, id_registro, data_hora, decisao, justificativa) VALUES
-- Registro 2 (autor 4 - colaborador) aprovado pelo historiador 2
(2, 2, '2025-02-11 14:00:00', 'Aprovado',  'Coordenadas e endereço verificados nos arquivos da UFC.'),
-- Registro 5 (autor 5 - colaborador) aprovado pela historiadora 3
(3, 5, '2025-02-15 09:20:00', 'Aprovado',  'Dados biográficos confirmados pela Comissão da Verdade.'),
-- Registro 7 (autor 4 - colaborador) aprovado pelo administrador 1
(1, 7, '2025-02-16 18:00:00', 'Aprovado',  NULL),
-- Registro 9 (autor 7 - colaborador) rejeitado pelo historiador 2 (justificativa obrigatória)
(2, 9, '2025-02-19 11:15:00', 'Rejeitado', 'Data informada diverge das fontes primárias; reenviar com referência.'),
-- Registro 10 (autor 5 - colaborador) aprovado pela historiadora 3
(3, 10, '2025-03-06 10:30:00', 'Aprovado', 'Relato validado após renovação do termo de consentimento.'),
-- Registro 13 (autor 4 - colaborador) aprovado inicialmente pelo historiador 2
(2, 13, '2025-02-23 08:40:00', 'Aprovado', 'Transcrição conferida com os originais.');

INSERT INTO alteracao (id_historiador, id_registro, data_hora, acao, justificativa) VALUES
-- Historiador 2 edita registro 2 para padronizar coordenadas
(2, 2,  '2025-02-12 10:05:00', 'Edicao',   'Padronização da altitude e precisão das coordenadas geográficas.'),
-- Historiadora 3 edita registro 10 após ajuste textual
(3, 10, '2025-03-06 10:45:00', 'Edicao',   'Correção ortográfica na transcrição do depoimento oral.'),
-- Historiador 2 realiza exclusão lógica (excluido = TRUE) no registro 13
(2, 13, '2025-03-12 16:00:00', 'Exclusao', 'Registro duplicado identificado após revisão documental do acervo.');

COMMIT;