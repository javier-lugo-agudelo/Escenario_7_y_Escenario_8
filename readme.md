# Sistema de Inventarios — CI/CD Multi-Plataforma

Sistema web de gestión de inventarios construido con Flask y PostgreSQL, integrado con tres plataformas de integración continua: Jenkins, GitHub Actions y GitLab CI/CD.

**Autor:** Javier Lugo Agudelo  
**Curso:** Integración Continua — Escenario 7 y 8

---

## Estado de los pipelines

| Servicio | Estado |
|----------|--------|
| GitHub Actions | [![CI](https://github.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8/actions/workflows/ci.yml/badge.svg)](https://github.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8/actions/workflows/ci.yml) |
| GitLab CI/CD | [![pipeline](https://gitlab.com/edu-group2731350/Escenario_7_y_Escenario_8/badges/main/pipeline.svg)](https://gitlab.com/edu-group2731350/Escenario_7_y_Escenario_8/-/pipelines) |

---

## Arquitectura

```
  DESARROLLADOR
       │
       │ git push
       ▼
  REPOSITORIO GITHUB
  ┌─────────────────────────────────────────────────────┐
  │                                                     │
  │  ┌──────────────────┐   ┌─────────────────────────┐ │
  │  │  GitHub Actions  │   │     GitLab CI/CD        │ │
  │  │  (CI Nube #1)    │   │     (CI Nube #2)        │ │
  │  │                  │   │                         │ │
  │  │  job: test       │   │  stage: test            │ │
  │  │  job: build+int  │   │  stage: build           │ │
  │  └──────────────────┘   │  stage: deploy → Docker │ │
  │                         └─────────────────────────┘ │
  └─────────────────────────────────────────────────────┘

  SERVIDOR LOCAL
  ┌───────────────────────────────────────────────────┐
  │  Jenkins (puerto 8080)                            │
  │  pollSCM cada 5 min → Checkout → Lint → Build → Test │
  │                                                   │
  │  Docker Compose                                   │
  │  ┌─────────────────┐    ┌──────────────────────┐  │
  │  │  app:5000       │◄──►│   db:5432            │  │
  │  │  Flask 3.0      │    │   PostgreSQL 15       │  │
  │  └─────────────────┘    └──────────────────────┘  │
  └───────────────────────────────────────────────────┘
```

## Stack tecnológico

| Capa | Tecnología |
|------|-----------|
| Backend | Flask 3.0 + Python 3.11 |
| Base de datos | PostgreSQL 15 |
| Contenedores | Docker + Docker Compose |
| CI local | Jenkins LTS + JCasC |
| CI nube #1 | GitHub Actions |
| CI nube #2 | GitLab CI/CD |
| Registro de imágenes | Docker Hub (`javierlugoagudelo/inventario-app`) |

## Estructura del proyecto

```
.
├── app/                        # Aplicación Flask (MVC)
│   ├── models/                 # Modelos (db, producto, categoria)
│   ├── controllers/            # Controladores (blueprints Flask)
│   ├── templates/              # Vistas (Jinja2 + Bootstrap 5)
│   ├── static/                 # CSS y JS
│   ├── tests/                  # Pruebas unitarias (pytest + mocking)
│   ├── app.py                  # Punto de entrada
│   ├── Dockerfile
│   └── requirements.txt
├── jenkins/                    # Configuración Jenkins
│   ├── Dockerfile              # Jenkins LTS + Docker CLI
│   ├── casc.yaml               # Jenkins Configuration as Code
│   ├── docker-compose.yml      # Levantar Jenkins en Docker
│   ├── plugins.txt             # Plugins preinstalados
│   └── .env.example            # Variables requeridas
├── .github/workflows/
│   └── ci.yml                  # GitHub Actions (CI nube #1)
├── .gitlab-ci.yml              # GitLab CI/CD (CI nube #2)
├── docker-compose.yml          # App + DB
├── Jenkinsfile                 # Pipeline declarativo (4 stages)
├── CHANGELOG.md                # Historial de versiones (SemVer)
└── docs/
    ├── documento_final.md      # Documento consolidado de entrega
    └── guion_video.md          # Guion para video de sustentación
```

## Inicio rápido

### 1. Levantar la aplicación localmente

```bash
cp .env.example .env
# Editar .env con tus valores
docker compose up -d
```

Aplicación disponible en **http://localhost:5000**

### 2. Ejecutar pruebas unitarias localmente

```bash
cd app
pip install -r requirements.txt
python -m pytest tests/ -v
```

### 3. Levantar Jenkins

```bash
cd jenkins
cp .env.example .env
# Editar .env con valores reales (ver sección Variables de entorno)
docker compose up -d --build
```

Jenkins disponible en **http://localhost:8080** — usuario `admin`.

## Variables de entorno

### Aplicación (`/.env`)

| Variable | Descripción |
|----------|-------------|
| `DB_NAME` | Nombre de la base de datos |
| `DB_USER` | Usuario de PostgreSQL |
| `DB_PASSWORD` | Contraseña de PostgreSQL |
| `DB_PORT` | Puerto de PostgreSQL (default: 5432) |
| `POSTGRES_DB` | Igual que `DB_NAME` (requerido por postgres:15) |
| `POSTGRES_USER` | Igual que `DB_USER` |
| `POSTGRES_PASSWORD` | Igual que `DB_PASSWORD` |
| `SECRET_KEY` | Clave secreta de Flask |

### Jenkins (`/jenkins/.env`)

| Variable | Descripción |
|----------|-------------|
| `JENKINS_ADMIN_PASSWORD` | Contraseña del admin de Jenkins |
| `JENKINS_DB_PASSWORD` | Contraseña de BD inyectada en el pipeline |
| `JENKINS_SECRET_KEY` | Secret key Flask inyectada en el pipeline |
| `GITHUB_REPO_URL` | URL del repositorio GitHub |

### GitHub Actions (Settings > Secrets > Actions)

| Secret | Descripción |
|--------|-------------|
| `POSTGRES_DB` | Nombre de la base de datos |
| `POSTGRES_USER` | Usuario de PostgreSQL |
| `POSTGRES_PASSWORD` | Contraseña de PostgreSQL |
| `SECRET_KEY` | Clave secreta de Flask |

### GitLab CI/CD (Settings > CI/CD > Variables)

| Variable | Tipo | Descripción |
|----------|------|-------------|
| `POSTGRES_DB` | Variable | Nombre de la base de datos |
| `POSTGRES_USER` | Variable | Usuario de PostgreSQL |
| `POSTGRES_PASSWORD` | Variable (Masked) | Contraseña de PostgreSQL |
| `SECRET_KEY` | Variable (Masked) | Clave secreta de Flask |
| `DOCKER_USERNAME` | Variable | Usuario de Docker Hub |
| `DOCKER_PASSWORD` | Variable (Masked) | Token de acceso Docker Hub |

> **Nota de seguridad:** ningún valor real de contraseña aparece en el código fuente. Todos los valores sensibles se gestionan a través del mecanismo de secrets/variables de cada plataforma CI.

## Funcionalidades del sistema

- Listar productos con buscador en tiempo real
- Crear, editar y eliminar productos
- Registrar movimientos de entrada y salida de stock
- Historial de movimientos por producto
- Alertas de stock bajo en el panel principal
- API REST: `GET/POST /mensajes`, `GET /health`

## Pipeline CI/CD

### Jenkins (local)

| Stage | Descripción | Tiempo aprox. |
|-------|-------------|---------------|
| Checkout | Clona el repo, muestra branch y commit | ~15 s |
| Lint | flake8 sobre el código fuente (no bloqueante) | ~45 s |
| Build | Genera .env con credenciales, construye imagen | ~60 s |
| Test | Levanta stack, pytest + integración con curl | ~45 s |

**Tiempo total:** ~2 min 45 s

### GitHub Actions (CI nube #1)

- **job `test`:** 5 pruebas unitarias con pytest (mocking de DB)
- **job `build-and-integration`:** Docker Compose completo + curl tests + caché de capas Docker

**Tiempo total:** ~1 min 50 s

### GitLab CI/CD (CI nube #2)

- **stage `test`:** 5 pruebas unitarias con pytest
- **stage `build`:** Docker Compose + pruebas de integración
- **stage `deploy`** *(solo rama `main`)*: publica imagen en Docker Hub

**Imagen Docker Hub:** `javierlugoagudelo/inventario-app:latest`

## Versionado semántico

| Versión | Fecha | Descripción |
|---------|-------|-------------|
| v0.1.0 | 2026-11-01 | App Flask + PostgreSQL + Docker Compose |
| v1.0.0 | 2026-11-30 | Pipeline Jenkins completo + GitHub Actions |
| v1.2.0 | 2026-12-08 | GitLab CI/CD + Docker Hub + documento final |

Ver [CHANGELOG.md](CHANGELOG.md) para el historial completo.

## Documentación

- [Documento final consolidado](docs/documento_final.md) — comparación de herramientas, troubleshooting, responsabilidades, conclusiones y referencias APA
- [Guion video sustentación](docs/guion_video.md) — script para el video de Escenario 8
# Sistema de Inventarios — CI/CD Multi-Plataforma

Sistema web de gestión de inventarios construido con Flask y PostgreSQL, integrado con tres plataformas de integración continua: Jenkins, GitHub Actions y GitLab CI/CD.

**Autor:** Javier Lugo Agudelo  
**Curso:** Integración Continua — Escenario 7 y 8

---

## Estado de los pipelines

| Servicio | Estado |
|----------|--------|
| GitHub Actions | [![CI](https://github.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8/actions/workflows/ci.yml/badge.svg)](https://github.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8/actions/workflows/ci.yml) |
| GitLab CI/CD | [![pipeline](https://gitlab.com/edu-group2731350/Escenario_7_y_Escenario_8/badges/main/pipeline.svg)](https://gitlab.com/edu-group2731350/Escenario_7_y_Escenario_8/-/pipelines) |

---

## Arquitectura

```
  DESARROLLADOR
       │
       │ git push
       ▼
  REPOSITORIO GITHUB
  ┌─────────────────────────────────────────────────────┐
  │                                                     │
  │  ┌──────────────────┐   ┌─────────────────────────┐ │
  │  │  GitHub Actions  │   │     GitLab CI/CD        │ │
  │  │  (CI Nube #1)    │   │     (CI Nube #2)        │ │
  │  │                  │   │                         │ │
  │  │  job: test       │   │  stage: test            │ │
  │  │  job: build+int  │   │  stage: build           │ │
  │  └──────────────────┘   │  stage: deploy → Docker │ │
  │                         └─────────────────────────┘ │
  └─────────────────────────────────────────────────────┘

  SERVIDOR LOCAL
  ┌───────────────────────────────────────────────────┐
  │  Jenkins (puerto 8080)                            │
  │  pollSCM cada 5 min → Checkout → Lint → Build → Test │
  │                                                   │
  │  Docker Compose                                   │
  │  ┌─────────────────┐    ┌──────────────────────┐  │
  │  │  app:5000       │◄──►│   db:5432            │  │
  │  │  Flask 3.0      │    │   PostgreSQL 15       │  │
  │  └─────────────────┘    └──────────────────────┘  │
  └───────────────────────────────────────────────────┘
```

## Stack tecnológico

| Capa | Tecnología |
|------|-----------|
| Backend | Flask 3.0 + Python 3.11 |
| Base de datos | PostgreSQL 15 |
| Contenedores | Docker + Docker Compose |
| CI local | Jenkins LTS + JCasC |
| CI nube #1 | GitHub Actions |
| CI nube #2 | GitLab CI/CD |
| Registro de imágenes | Docker Hub (`javierlugoagudelo/inventario-app`) |

## Estructura del proyecto

```
.
├── app/                        # Aplicación Flask (MVC)
│   ├── models/                 # Modelos (db, producto, categoria)
│   ├── controllers/            # Controladores (blueprints Flask)
│   ├── templates/              # Vistas (Jinja2 + Bootstrap 5)
│   ├── static/                 # CSS y JS
│   ├── tests/                  # Pruebas unitarias (pytest + mocking)
│   ├── app.py                  # Punto de entrada
│   ├── Dockerfile
│   └── requirements.txt
├── jenkins/                    # Configuración Jenkins
│   ├── Dockerfile              # Jenkins LTS + Docker CLI
│   ├── casc.yaml               # Jenkins Configuration as Code
│   ├── docker-compose.yml      # Levantar Jenkins en Docker
│   ├── plugins.txt             # Plugins preinstalados
│   └── .env.example            # Variables requeridas
├── .github/workflows/
│   └── ci.yml                  # GitHub Actions (CI nube #1)
├── .gitlab-ci.yml              # GitLab CI/CD (CI nube #2)
├── docker-compose.yml          # App + DB
├── Jenkinsfile                 # Pipeline declarativo (4 stages)
├── CHANGELOG.md                # Historial de versiones (SemVer)
└── docs/
    ├── documento_final.md      # Documento consolidado de entrega
    └── guion_video.md          # Guion para video de sustentación
```

## Inicio rápido

### 1. Levantar la aplicación localmente

```bash
cp .env.example .env
# Editar .env con tus valores
docker compose up -d
```

Aplicación disponible en **http://localhost:5000**

### 2. Ejecutar pruebas unitarias localmente

```bash
cd app
pip install -r requirements.txt
python -m pytest tests/ -v
```

### 3. Levantar Jenkins

```bash
cd jenkins
cp .env.example .env
# Editar .env con valores reales (ver sección Variables de entorno)
docker compose up -d --build
```

Jenkins disponible en **http://localhost:8080** — usuario `admin`.

## Variables de entorno

### Aplicación (`/.env`)

| Variable | Descripción |
|----------|-------------|
| `DB_NAME` | Nombre de la base de datos |
| `DB_USER` | Usuario de PostgreSQL |
| `DB_PASSWORD` | Contraseña de PostgreSQL |
| `DB_PORT` | Puerto de PostgreSQL (default: 5432) |
| `POSTGRES_DB` | Igual que `DB_NAME` (requerido por postgres:15) |
| `POSTGRES_USER` | Igual que `DB_USER` |
| `POSTGRES_PASSWORD` | Igual que `DB_PASSWORD` |
| `SECRET_KEY` | Clave secreta de Flask |

### Jenkins (`/jenkins/.env`)

| Variable | Descripción |
|----------|-------------|
| `JENKINS_ADMIN_PASSWORD` | Contraseña del admin de Jenkins |
| `JENKINS_DB_PASSWORD` | Contraseña de BD inyectada en el pipeline |
| `JENKINS_SECRET_KEY` | Secret key Flask inyectada en el pipeline |
| `GITHUB_REPO_URL` | URL del repositorio GitHub |

### GitHub Actions (Settings > Secrets > Actions)

| Secret | Descripción |
|--------|-------------|
| `POSTGRES_DB` | Nombre de la base de datos |
| `POSTGRES_USER` | Usuario de PostgreSQL |
| `POSTGRES_PASSWORD` | Contraseña de PostgreSQL |
| `SECRET_KEY` | Clave secreta de Flask |

### GitLab CI/CD (Settings > CI/CD > Variables)

| Variable | Tipo | Descripción |
|----------|------|-------------|
| `POSTGRES_DB` | Variable | Nombre de la base de datos |
| `POSTGRES_USER` | Variable | Usuario de PostgreSQL |
| `POSTGRES_PASSWORD` | Variable (Masked) | Contraseña de PostgreSQL |
| `SECRET_KEY` | Variable (Masked) | Clave secreta de Flask |
| `DOCKER_USERNAME` | Variable | Usuario de Docker Hub |
| `DOCKER_PASSWORD` | Variable (Masked) | Token de acceso Docker Hub |

> **Nota de seguridad:** ningún valor real de contraseña aparece en el código fuente. Todos los valores sensibles se gestionan a través del mecanismo de secrets/variables de cada plataforma CI.

## Funcionalidades del sistema

- Listar productos con buscador en tiempo real
- Crear, editar y eliminar productos
- Registrar movimientos de entrada y salida de stock
- Historial de movimientos por producto
- Alertas de stock bajo en el panel principal
- API REST: `GET/POST /mensajes`, `GET /health`

## Pipeline CI/CD

### Jenkins (local)

| Stage | Descripción | Tiempo aprox. |
|-------|-------------|---------------|
| Checkout | Clona el repo, muestra branch y commit | ~15 s |
| Lint | flake8 sobre el código fuente (no bloqueante) | ~45 s |
| Build | Genera .env con credenciales, construye imagen | ~60 s |
| Test | Levanta stack, pytest + integración con curl | ~45 s |

**Tiempo total:** ~2 min 45 s

### GitHub Actions (CI nube #1)

- **job `test`:** 5 pruebas unitarias con pytest (mocking de DB)
- **job `build-and-integration`:** Docker Compose completo + curl tests + caché de capas Docker

**Tiempo total:** ~1 min 50 s

### GitLab CI/CD (CI nube #2)

- **stage `test`:** 5 pruebas unitarias con pytest
- **stage `build`:** Docker Compose + pruebas de integración
- **stage `deploy`** *(solo rama `main`)*: publica imagen en Docker Hub

**Imagen Docker Hub:** `javierlugoagudelo/inventario-app:latest`

## Versionado semántico

| Versión | Fecha | Descripción |
|---------|-------|-------------|
| v0.1.0 | 2026-11-01 | App Flask + PostgreSQL + Docker Compose |
| v1.0.0 | 2026-11-30 | Pipeline Jenkins completo + GitHub Actions |
| v1.2.0 | 2026-12-08 | GitLab CI/CD + Docker Hub + documento final |

Ver [CHANGELOG.md](CHANGELOG.md) para el historial completo.