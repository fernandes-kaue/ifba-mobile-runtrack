# 🏃 RunTrack — Gerenciador de Treinos de Corrida

> **Disciplina:** Programação Móvel (6º Semestre BSI)  
> **Professor:** Luis Paulo da Silva Carvalho  
> **Aluno:** Kauê Santos Fernandes  
> **Instituição:** Instituto Federal da Bahia (IFBA) — Campus Vitória da Conquista  
> **Tema Homologado:** ID 14 — RunTrack (Acompanhamento e registro de treinos de corrida de rua)  
> **Etapa Atual:** **Avaliação II — Back-End com Web Services, Docker e Lazy-Loading**  
> **Repositório Oficial:** [https://github.com/fernandes-kaue/ifba-mobile-runtrack](https://github.com/fernandes-kaue/ifba-mobile-runtrack)  

---

## 📖 Sobre o Projeto
O **RunTrack** é um aplicativo mobile desenvolvido em **Flutter e Dart** para acompanhamento, visualização e registro de treinos de corrida de rua.

Na **Avaliação II**, a arquitetura foi estendida para um modelo cliente-servidor distribuído em **containers Docker**, substituindo totalmente os arquivos JSON locais da primeira etapa por serviços web RESTful em Python/Flask, banco de dados relacional PostgreSQL e servidor Nginx para mídias, com suporte nativo a **lazy-loading** no feed principal.

---

## 🎯 Atendimento aos Requisitos do Edital (Avaliação II)

| Requisito do Edital | Como o RunTrack Implementa |
| :--- | :--- |
| **1. Aproveitamento do Front-End (Item 1)** | Todo o código de telas e componentes da Avaliação I foi preservado e integrado à camada de serviços HTTP. |
| **2. Manutenção do Tema (Item 2)** | Tema original estritamente mantido: acompanhamento de corridas de rua, atletas, métricas de pace e altimetria. |
| **3. Substituição TOTAL do JSON Estático (Item 3)** | As chamadas locais a `rootBundle.loadString` foram eliminadas. Todo o carregamento, cadastro, comentários e curtidas ocorrem via requisições HTTP REST aos serviços. |
| **4. Um Serviço Web por Container Docker (Item 4)** | **Serviço 1 (`runtrack_treinos`):** Flask na porta `5051` (feed, treinos, paginação, likes).<br>**Serviço 2 (`runtrack_comentarios`):** Flask na porta `5052` (comentários vinculados, publicação e exclusão). |
| **5. Banco de Dados e Servidor de Arquivos em Docker (Item 5)** | **Banco de Dados (`runtrack_banco`):** Container PostgreSQL 16 na porta `5439` com persistência em volume.<br>**Servidor de Arquivos (`runtrack_arquivos`):** Container Nginx na porta `5053` servindo imagens de treinos e avatares via HTTP. |
| **6. Mecanismo de Lazy-Loading (Item 6)** | Implementado no feed principal (`treinos.dart`): cada página ocupa uma tela e exibe exatamente 4 treinos em grade 2×2, obtidos via `GET /treinos?pagina=X&tamanho=4`. Ao rolar até o fim da tela, o `ScrollController` detecta a aproximação do rodapé, exibe o indicador visual e busca automaticamente a próxima página com mais 4 treinos. |
| **7. Liberdade de Linguagem/Banco (Item 7)** | Back-End construído em Python 3.12 com Flask, Flask-CORS e PostgreSQL 16. |
| **8 e 9. Vídeo Explicativo de até 4 min (Itens 8 e 9)** | Vídeo demonstrando a arquitetura em Docker, o lazy-loading e as operações do app. |
| **10. Repositório Git com Front e Back (Item 10)** | Código unificado contendo o aplicativo Flutter e a pasta `backend/` com `compose.yaml` e `Dockerfile`s. |

---

## 🏗️ Arquitetura Multi-Container Docker

A orquestração do ecossistema é gerenciada por um único arquivo `compose.yaml` na pasta `backend/`:

```
PROJETO/
├── backend/
│   ├── compose.yaml                         # Orquestrador Docker Compose
│   ├── banco_dados/
│   │   └── init.sql                         # DDL das tabelas e carga inicial de 12 treinos
│   ├── servico_treinos/
│   │   ├── Dockerfile                       # Imagem Python 3.12
│   │   ├── requirements.txt                 # Flask, Flask-Cors, psycopg2-binary
│   │   └── src/
│   │       └── servico.py                   # API REST de Treinos (Porta 5051)
│   ├── servico_comentarios/
│   │   ├── Dockerfile                       # Imagem Python 3.12
│   │   ├── requirements.txt                 # Flask, Flask-Cors, psycopg2-binary
│   │   └── src/
│   │       └── servico.py                   # API REST de Comentários (Porta 5052)
│   └── servidor_arquivos/
│       ├── Dockerfile                       # Imagem Nginx Alpine
│       ├── nginx.conf                       # Configuração de CORS e cache de mídias
│       └── imagens/                         # Mídias estáticas servidas via HTTP (Porta 5053)
├── lib/
│   ├── servicos/
│   │   ├── api_config.dart                  # Resolução dinâmica de host (Linux vs Emulador Android)
│   │   ├── api_treinos.dart                 # Cliente HTTP para o servico_treinos (com paginação)
│   │   └── api_comentarios.dart             # Cliente HTTP para o servico_comentarios
│   ├── componentes/
│   │   └── cartao_treino.dart               # Carregamento de mídias remotas via servidor_arquivos
│   └── telas/
│       ├── treinos.dart                     # Feed com 4 cards por tela, lazy-loading e Pull-to-Refresh
│       ├── detalhes.dart                    # Consumo assíncrono, likes e exclusão de comentários
│       ├── novo_treino.dart                 # Persistência de treinos via POST HTTP
│       └── login.dart                       # Identificação e perfil do atleta
└── test/
    ├── widget_test.dart                     # Smoke test de inicialização
    └── api_test.dart                        # Testes unitários da configuração de rede
```

---

## 🚀 Como Executar o Projeto

### Pré-requisitos
- **Docker Engine** e **Docker Compose** instalados e em execução.
- **Flutter SDK 3.13+ / Dart 3+**.

### 1. Inicializar os Containers Docker (Back-End)
Na raiz do projeto, acesse a pasta do backend e suba os containers:

```bash
cd backend
docker compose up -d --build
```

Para verificar o status e a saúde dos containers:
```bash
docker compose ps
```
Você verá os 4 serviços ativos:
- `runtrack_treinos` (`http://localhost:5051`)
- `runtrack_comentarios` (`http://localhost:5052`)
- `runtrack_arquivos` (`http://localhost:5053`)
- `runtrack_banco` (`localhost:5439`)

### 2. Executar o Aplicativo Flutter (Front-End)
Na raiz do projeto:

```bash
flutter pub get
flutter run -d linux
# ou no emulador Android / navegador:
# flutter run
```

### 3. Executar os Testes Automatizados
```bash
flutter analyze
flutter test

cd backend
python3 -m venv /tmp/runtrack-venv
/tmp/runtrack-venv/bin/pip install -r servico_treinos/requirements.txt -r servico_comentarios/requirements.txt
/tmp/runtrack-venv/bin/python test_servicos.py
```

---

## 🔌 Especificação dos Endpoints REST

### Serviço de Treinos (`:5051`)
- `GET /` — Healthcheck e lista de endpoints.
- `GET /treinos?pagina=1&tamanho=4&busca=orla` — Paginação e filtro para lazy-loading.
- `GET /treinos/<id>` — Detalhes de um treino.
- `POST /treinos` — Cadastra novo treino no banco de dados.
- `POST /treinos/<id>/curtir` — Alterna curtida e atualiza contador persistente.

### Serviço de Comentários (`:5052`)
- `GET /` — Healthcheck do serviço.
- `GET /comentarios?workoutId=<id>` — Comentários de um treino específico.
- `POST /comentarios` — Publica comentário de atleta autenticado.
- `DELETE /comentarios/<id>` — Exclui o comentário do próprio autor (`Dismissible`; envia o cabeçalho `X-User-Email`).

### Servidor de Arquivos (`:5053`)
- `GET /imagens/<arquivo>` — Retorna imagem de percurso ou avatar com cabeçalhos CORS liberados.

---

## 🔑 Credenciais de Teste para Avaliação Rápida
- **E-mail:** `kaue@runtrack.com`
- **Senha:** `123456`
- **Atleta associado:** Kauê Fernandes
