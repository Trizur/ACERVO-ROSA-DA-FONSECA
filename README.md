# Acervo Rosa da Fonseca

Sistema de gerenciamento e interface CRUD para o banco de dados do Acervo Histórico Rosa da Fonseca, desenvolvido em Python e PostgreSQL como projeto prático para a disciplina de **Fundamentos de Bancos de Dados** da **Universidade Federal do Ceará (UFC)**.

O projeto surge da necessidade de organizar, preservar e democratizar o acesso à memória histórica do período da ditadura militar brasileira (1964-1985), trazendo foco para o Ceará e cidades do sertão central. Parte dos documentos desse período encontram-se dispersos, em estado de degradação física ou sujeita ao esquecimento. 

A aplicação atua como um acervo digital comunitário e colaborativo, preenchendo a lacuna entre a produção acadêmica e o público geral. Ela centraliza documentos, mídias e relatos em uma plataforma de acesso livre, estruturada de forma a conectar personagens históricos, eventos e locais de memória. A moderação realizada por historiadores e pesquisadores garante a veracidade científica das informações, enquanto a contribuição aberta da comunidade permite resgatar narrativas locais que frequentemente ficam de fora dos livros didáticos tradicionais.  


## Tecnologias utilizadas
* **Linguagem:** Python 3.x (testado com 3.14)
* **Banco de dados:** PostgreSQL
* **Bibliotecas:** psycopg2, SQLAlchemy, pandas, Panel, python-dotenv
* **Interface:** Jupyter Notebook + Panel

## Estrutura do repositório
```
.
├── python/
│   ├── CRUD-categoria.ipynb
│   ├── CRUD-usuario.ipynb
│   ├── requirements.txt
│   ├── .env-example
│   └── .gitignore
├── README.md
└── sql/
    ├── 01-script.sql   # criação das tabelas e restrições
    └── 02-seed.sql     # povoamento das tabelas
```

## Como instalar

### Pré-requisitos
Certifique-se de ter instalados em sua máquina:
* [Python 3](https://python.org)
* [PostgreSQL](https://postgresql.org) (com pgAdmin ou DBeaver, se preferir uma interface)
* [Git](https://git-scm.com)

### Passo a passo

#### 1. Clonar o repositório
```bash
git clone https://github.com/Trizur/ACERVO-ROSA-DA-FONSECA.git
cd ACERVO-ROSA-DA-FONSECA
```

#### 2. Criar o banco no PostgreSQL
No pgAdmin (Query Tool) ou no `psql`:
```sql
CREATE DATABASE acervo;
```

#### 3. Rodar os scripts SQL
Com o banco `acervo` selecionado, execute **nesta ordem**:
1. `sql/01-script.sql` (cria as tabelas)
2. `sql/02-seed.sql` (povoa o banco de dados)

Pelo terminal:
```bash
psql -U postgres -d acervo -f sql/01-script.sql
psql -U postgres -d acervo -f sql/02-seed.sql
```
Os scripts podem ser executados de novo a partir de um banco limpo.

#### 4. Configurar o `.env`
Dentro da pasta `python`, copie o modelo e preencha com os dados do seu PostgreSQL:
```bash
cd python
copy .env-example .env        # Windows
cp .env-example .env          # Linux/macOS
```
```
DB_HOST=localhost
DB_NAME=acervo
DB_USER=postgres
DB_PASS=sua_senha
```
O `.env` não vai para o repositório. Só o `.env-example`.
Para isso, verifique no arquivo `.gitignore` se `.env` está incluso antes de continuar.

#### 5. Criar e ativar o ambiente virtual e instalar as dependências
Ainda na pasta `python`:
```bash
python -m venv venv
venv\Scripts\activate          # Windows
source venv/bin/activate       # Linux/macOS

pip install -r requirements.txt
```

#### 6. Abrir as telas
Com o ambiente ativo, na pasta `python`:
```bash
panel serve CRUD-<tabela>.ipynb --autoreload --show
```
O navegador abre em `http://localhost:5006/CRUD-categoria`. Para parar o servidor, use `Ctrl+C`. O processo é o mesmo para qualquer tabela.

#### Quem fez qual tela
| Responsável | Tabela | Arquivo |
|---|---|---|
| Ana Beatriz Pereira Capistrano | `Usuário` | `python/CRUD-usuario.ipynb` |
| Milena de Sousa Mesquita | `Categoria` | `python/CRUD-categoria.ipynb` |

## Como usar
Cada tela abre na **Tela Inicial**. Clique em **Ir para CRUD** para acessar o formulário e a tabela de dados.

Na tela de categorias:
* **Consultar:** lista todas as categorias. Se o ID for informado, mostra só aquela.
* **Inserir:** cadastra uma categoria (nome obrigatório e único, descrição opcional).
* **Atualizar:** altera a categoria do ID informado.
* **Excluir:** remove a categoria do ID informado. Uma categoria em uso por algum registro não pode ser excluída.

Na tela de usuários:
* **Consultar:** lista todos os usuários. Se o ID for informado, mostra só aquele.
* **Inserir:** cadastra um usuário (nome e senha obrigatórios; e-mail obrigatório e único; status_conta com padrão 'Ativa', podendo ser 'Ativa', 'Inativa' ou 'Banida', e perfil inicial de colaborador conforme o fluxo do sistema).
* **Atualizar:** altera os dados do usuário do ID informado (como nome, e-mail, senha ou status da conta).
* **Excluir:** remove o usuário do ID informado, respeitando as restrições de integridade referencial do banco (como registros criados ou consentimentos registrados por ele).

As mensagens de erro do banco (campo obrigatório, nome repetido, chave estrangeira) aparecem na própria tela.

## Status
Em desenvolvimento.

## Contribuição
Por se tratar de um projeto acadêmico, o repositório serve principalmente como portfólio e referência de estudo. Caso queira sugerir melhorias:

1. Faça um *Fork* do projeto
2. Crie uma *Branch* para sua modificação (`git checkout -b feature/melhoria`)
3. Faça o *Commit* das alterações (`git commit -m 'Adiciona nova funcionalidade'`)
4. Faça o *Push* para a *Branch* (`git push origin feature/melhoria`)
5. Abra um *Pull Request*

## Autores
* **Ana Beatriz Pereira Capistrano** – [GitHub](https://github.com/Trizur)
* **Milena de Sousa Mesquita** – [GitHub](https://github.com/mil-dsm)