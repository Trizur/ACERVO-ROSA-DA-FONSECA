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
-- 1. USUARIOS e especializações
-- Ids explícitos para que registro.id_autor e consentimento.id_usuario
-- =====================================================================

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

-- ---------------------------------------------------------------------
-- 2. TABELAS INDEPENDENTES: categoria, fonte e narrador
-- As categorias 5 e 6 ficam sem uso: podem ser excluidas pela tela sem
-- erro. As categorias 1 a 4 estao em uso: excluir uma delas na tela
-- gera o erro de chave estrangeira (demonstracao da integridade).
-- ---------------------------------------------------------------------
INSERT INTO categoria (id, nome, descricao) VALUES
    (1, 'Censura e repressão cultural', 'Proibições, apreensões e controle de jornais, músicas e peças.'),
    (2, 'Prisões e detenções', 'Prisões, interrogatórios e desaparecimentos.'),
    (3, 'Movimento estudantil', 'Passeatas, grêmios e organizações de estudantes.'),
    (4, 'Movimento camponês e sindical', 'Sindicatos rurais, ligas e assembleias de trabalhadores.'),
    (5, 'Exílio e clandestinidade', NULL),
    (6, 'Anistia e redemocratização', NULL);

INSERT INTO fonte (id, referencia, tipo) VALUES
    (1, 'Prontuário policial digitalizado, arquivo regional (exemplo)', 'Documento'),
    (2, 'Jornal O Sertão, edição de 12 de maio de 1968 (exemplo)', 'Publicacao'),
    (3, 'Depoimento oral gravado em 2019 (exemplo)', 'Testemunho'),
    (4, 'Comissão Nacional da Verdade. Relatório final, v. 1. Brasília, 2014 (exemplo)', 'Publicacao'),
    (5, 'Ata de assembleia sindical de 1971 (exemplo)', 'Documento');

INSERT INTO narrador (id, nome, vivo) VALUES
    (1, 'Maria das Dores Ferreira', TRUE),
    (2, 'José Raimundo Nogueira', FALSE),
    (3, 'Antônia Lima', TRUE);

-- ---------------------------------------------------------------------
-- 3. REGISTROS (superclasse)
-- Os ids 1 a 18 sao reaproveitados pelas subclasses (secao 4):
--   Locais 1-4 e 18 | Personagens 5-7 | Manifestacoes 8-9 |
--   Relatos 10-14   | Documentos 15-17
-- Regras tratadas na aplicacao e respeitadas aqui:
--   * o administrador nunca e autor;
--   * apenas historiadores (autores 2 e 3) criam local, personagem e manifestacao;
--   * registro de historiador entra ja como Aprovado;
--   * registro de colaborador so sai de Pendente com uma moderacao;
--   * posterior_periodo = TRUE so no relato 14 (fato de 1986, apos 1985);
--   * o registro 13 foi rejeitado e depois excluido logicamente; nenhum
--     registro com vinculo esta excluido.
-- ---------------------------------------------------------------------

INSERT INTO registro (id, titulo, descricao, status, data_envio, posterior_periodo, excluido, id_autor) VALUES
    -- Locais (1 a 4 e 18) -> apenas historiadores (2 ou 3)
    (1,  'Antiga Cadeia Pública de Quixadá (exemplo).', 'Prédio no centro de Quixadá usado como cadeia durante o período; foi demolido (exemplo).', 'Aprovado', '2026-08-20 08:00', FALSE, FALSE, 2),
    (2,  'Praça central de Quixadá (exemplo).', 'Praça onde ocorriam reuniões e encontros de moradores nos anos 1960 e 1970 (exemplo).', 'Aprovado', '2026-09-02 09:00', FALSE, FALSE, 2),
    (3,  'Sede do sindicato rural de Quixeramobim (exemplo)', 'Local de reunião de trabalhadores rurais, onde ocorreram assembleias (exemplo).', 'Aprovado', '2026-08-22 10:30', FALSE, FALSE, 3),
    (4,  'Antiga sede de uma faculdade no centro de Fortaleza (exemplo).', 'Instituição de ensino ligada à organização do movimento estudantil (exemplo).', 'Aprovado', '2026-09-03 11:15', FALSE, FALSE, 3),
    (18, 'Cadeia da antiga delegacia de Quixadá (exemplo)', 'Local citado por moradores como lugar de detenções. Ainda sem coordenadas e aguardando conferência (exemplo).', 'Aprovado', '2026-11-10 13:25', FALSE, FALSE, 2),
    -- Personagens (5 a 7) -> apenas historiadores (2 ou 3)
    (5,  'Antônio José Sampaio ("Toinho")', 'Jovem de Quixadá apontado como desaparecido em 1972.', 'Aprovado', '2026-08-25 14:00', FALSE, FALSE, 2),
    (6,  'Francisco de Assis Pinheiro', 'Militante sindical de Quixeramobim, organizador de assembleias de trabalhadores.', 'Aprovado', '2026-09-05 16:10', FALSE, FALSE, 3),
    (7,  'Coronel Heitor Valadares (exemplo)', 'Oficial militar citado em relatos sobre prisões na região.', 'Aprovado', '2026-08-28 09:20', FALSE, FALSE, 3),
    -- Manifestacoes (8 a 9) -> apenas historiadores (2 ou 3)
    (8,  'Passeata estudantil em Fortaleza, junho de 1968', 'Passeata de estudantes pelo centro de Fortaleza.', 'Aprovado', '2026-08-30 15:00', FALSE, FALSE, 2),
    (9,  'Assembleia sindical em Quixeramobim, abril de 1971', 'Assembleia de trabalhadores rurais realizada na sede do sindicato.', 'Aprovado', '2026-09-01 08:45', FALSE, FALSE, 3),
    -- Relatos (10 a 14) -> podem ter outros autores conforme a regra
    (10, 'Relato de Maria das Dores Ferreira sobre a noite na delegacia', 'Depoimento sobre a prisão do irmão da narradora.', 'Aprovado', '2026-09-02 19:30', FALSE, FALSE, 4),
    (11, 'Relato de José Raimundo Nogueira sobre a assembleia de 1971', 'Lembrança de uma assembleia sindical vigiada. Narrador falecido, sem necessidade de consentimento.', 'Aprovado', '2026-09-07 20:10', FALSE, FALSE, 5),
    (12, 'Relato de Antônia Lima sobre a passeata de 1968', 'Depoimento sobre o desaparecimento de colegas após a passeata. Voltou a Pendente com a revogação do consentimento.', 'Pendente', '2026-09-10 18:00', FALSE, FALSE, 6),
    (13, 'Relato sobre prisão de um conhecido', 'Relato curto, sem data nem local definidos. Rejeitado e excluído da lista pública.', 'Rejeitado', '2026-09-28 21:00', FALSE, TRUE, 9),
    (14, 'Relato de Antônia Lima sobre o retorno do irmão', 'Relato do período de redemocratização; aguarda consentimento da narradora.', 'Pendente', '2026-10-20 17:40', TRUE, FALSE, 7),
    -- Documentos (15 a 17)
    (15, 'Fotografia da passeata estudantil de 1968', 'Imagem da passeata, cedida por acervo familiar.', 'Aprovado', '2026-09-13 12:00', FALSE, FALSE, 5),
    (16, 'Ata da assembleia sindical de 1971', 'Cópia digitalizada da ata. Ainda sem vínculo com outro registro, por isso segue Pendente.', 'Pendente', '2026-11-02 10:00', FALSE, FALSE, 8),
    (17, 'Gravação do depoimento de Maria das Dores Ferreira', 'Áudio do depoimento, gravado pelo projeto.', 'Aprovado', '2026-09-15 09:30', FALSE, FALSE, 3);

-- ---------------------------------------------------------------------
-- 4. SUBCLASSES (mesmo id do registro)
-- ---------------------------------------------------------------------
INSERT INTO local (id_local, tipo, municipio, estado, endereco, altitude, latitude, longitude, estado_conservacao) VALUES
    (1,  'Cadeia', 'Quixadá', 'CE', 'Centro', 190.00, -4.970700, -39.015000, 'Demolido'),
    (2,  'Praça', 'Quixadá', 'CE', NULL, NULL, NULL, NULL, NULL),
    (3,  'Sindicato', 'Quixeramobim', 'CE', 'Rua do Comércio', NULL, -5.199200, -39.292900, 'Preservado'),
    (4,  'Instituição de ensino', 'Fortaleza', 'CE', 'Centro', 21.00, -3.731900, -38.526700, 'Preservado'),
    (18, 'Cadeia', 'Quixadá', 'CE', 'Centro', NULL, NULL, NULL, NULL);

INSERT INTO personagem (id_personagem, situacao, apelido, data_nascimento, data_falecimento_desap, municipio_origem, estado_origem) VALUES
    (5, 'Desaparecido', 'Toinho', '1944-03-12', '1972-06-01', 'Quixadá', 'CE'),
    (6, 'Militante local', NULL, '1948-07-02', NULL, 'Quixeramobim', 'CE'),
    (7, 'Militar', NULL, '1930-01-15', NULL, NULL, NULL);

INSERT INTO manifestacao (id_manifestacao, tipo, data) VALUES
    (8, 'Passeata', '1968-06-21'),
    (9, 'Assembleia', '1971-04-17');

-- Narradores: 1 e 3 estao vivos (precisam de consentimento), 2 faleceu.
INSERT INTO relato (id_relato, texto, data_fato, id_narrador) VALUES
    (10, 'Eu tinha dez anos quando levaram meu irmão. Fiquei com minha mãe na porta da delegacia até amanhecer.', '1971-09-14', 1),
    (11, 'A assembleia lotou o sindicato. Todo mundo falava baixo porque havia gente de fora observando.', '1971-04-17', 2),
    (12, 'Depois da passeata, vários colegas deixaram de aparecer na faculdade e ninguém explicava por quê.', '1968-06-22', 3),
    (13, 'Prenderam um conhecido, mas não sei dizer quando nem onde.', NULL, 2),
    (14, 'Meu irmão voltou quando já se falava em eleições diretas. Demorou a contar o que passou.', '1986-02-10', 3);

INSERT INTO documento (id_documento, arquivo, tipo_midia, tamanho, direitos_fonte, data_documento) VALUES
    (15, 'passeata_1968.jpg', 'JPG', 2457600, 'Acervo familiar, uso autorizado pela família',    '1968-06-21'),
    (16, 'ata_assembleia_1971.pdf', 'PDF', 1048576, 'Arquivo do sindicato (cópia digitalizada)',       '1971-04-17'),
    (17, 'depoimento_maria.mp3', 'MP3', 15728640, 'Gravação do projeto, uso autorizado pela narradora', NULL);
>>>>>>> 3aec80e13265206f5f566dd129671a4e2a946634

-- ---------------------------------------------------------------------
-- 5. RELACIONAMENTOS N:M
-- ---------------------------------------------------------------------
-- Todo registro tem ao menos uma categoria (regra tratada na aplicacao).
INSERT INTO classifica (id_categoria, id_registro) VALUES
    (2, 1), (3, 2), (1, 2), (4, 3), (3, 4), (2, 5), (4, 6), (2, 7), (3, 8),
    (4, 9), (2, 10), (4, 11), (3, 12), (1, 13), (1, 14), (3, 15), (4, 16),
    (2, 17), (2, 18);

-- Todo local e todo personagem tem ao menos uma fonte (regra da aplicacao).
INSERT INTO fundamenta (id_fonte, id_registro) VALUES
    (1, 1), (2, 2), (4, 2), (5, 3), (2, 4), (1, 5), (3, 5), (3, 6), (1, 7),
    (1, 18), (2, 8), (5, 9), (3, 10);

-- TODO: ocorre_em
<<<<<<< HEAD
INSERT INTO ocorre_em (id_local, id_manifestacao) VALUES
(4, 8),
(3, 9);

INSERT INTO passa_se_em (id_relato, id_local) VALUES
    (10, 1), (10, 2), (11, 3), (12, 4), (13, 2), (14, 1);


INSERT INTO cita (id_relato, id_personagem) VALUES
    (10, 5), (10, 7), (11, 6), (12, 5);

INSERT INTO participa (id_personagem, id_manifestacao, papel) VALUES
    (5, 8, 'Participante'), -- Antônio José Sampaio participou da passeata de 1968 (8)
    (6, 9, 'Organizador'),  -- Francisco de Assis Pinheiro organizou a assembleia de 1971 (9)
    (6, 9, 'Participante'); -- Francisco também consta como participante

-- Vinculos entre registros (criados pela curadoria). Documento aprovado
-- precisa estar ligado a ao menos um registro (15 e 17).
-- Registros com vinculo nao podem ser excluidos.
INSERT INTO vinculo (id_registro_origem, id_registro_destino, tipo_relacao, descricao) VALUES
    (15, 8,  'documenta', 'Fotografia da passeata'),
    (17, 10, 'documenta', 'Gravação do depoimento'),
    (5,  1,  'esteve preso em', NULL),
    (10, 5,  'menciona', 'O relato cita Antônio');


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
INSERT INTO moderacao (id_curador, id_registro, data_hora, decisao, justificativa) VALUES
    -- Relato 10 (autor 4 - colaborador) aprovado pelo historiador 2 após consentimento válido
    (2, 10, '2026-09-06 10:00:00', 'Aprovado',  'Depoimento validado com termo de consentimento vigente.'),
    -- Relato 11 (autor 5 - colaborador) aprovado pela historiadora 3 (narrador falecido)
    (3, 11, '2026-09-08 14:20:00', 'Aprovado',  'Narrador falecido; relato compatível com os registros da assembleia.'),
    -- Relato 12 (autor 6 - colaborador) aprovado inicialmente antes da revogação do termo 3
    (2, 12, '2026-09-11 09:15:00', 'Aprovado',  'Aprovado mediante termo de consentimento registrado em áudio.'),
    -- Relato 13 (autor 9 - colaborador banido) rejeitado pelo administrador 1 (justificativa obrigatória)
    (1, 13, '2026-09-29 11:30:00', 'Rejeitado', 'Relato vago, sem data, local ou identificação verificável.'),
    -- Documento 15 (autor 5 - colaborador) aprovado pela historiadora 3
    (3, 15, '2026-09-14 16:00:00', 'Aprovado',  'Fotografia autenticada e vinculada à passeata de 1968.');

INSERT INTO alteracao (id_historiador, id_registro, data_hora, acao, justificativa) VALUES
    -- Historiador 2 edita o local 1 para complementar informações históricas
    (2, 1,  '2026-08-21 15:10:00', 'Edicao',   'Atualização do estado de conservação e das coordenadas geográficas.'),
    -- Historiadora 3 edita o relato 10 após revisão ortográfica
    (3, 10, '2026-09-06 10:25:00', 'Edicao',   'Padronização ortográfica da transcrição do depoimento oral.'),
    -- Historiador 2 exclui logicamente o relato 13 (excluido = TRUE)
    (2, 13, '2026-09-30 09:00:00', 'Exclusao', 'Exclusão lógica após rejeição por ausência de informações mínimas.');

-- ---------------------------------------------------------------------
-- 8. SEQUENCIAS
-- Os ids acima foram inseridos manualmente, entao as sequencias dos
-- campos SERIAL precisam continuar depois do maior id. Sem isso, o
-- primeiro INSERT feito pelo CRUD (sem informar o id) daria chave duplicada.
-- ---------------------------------------------------------------------
SELECT setval('usuario_id_seq',       (SELECT MAX(id) FROM usuario));
SELECT setval('narrador_id_seq',      (SELECT MAX(id) FROM narrador));
SELECT setval('categoria_id_seq',     (SELECT MAX(id) FROM categoria));
SELECT setval('fonte_id_seq',         (SELECT MAX(id) FROM fonte));
SELECT setval('registro_id_seq',      (SELECT MAX(id) FROM registro));
SELECT setval('consentimento_id_seq', (SELECT MAX(id) FROM consentimento));

COMMIT;




