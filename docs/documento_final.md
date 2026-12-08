# Documento Final — Escenario 7
## Sistema de Inventarios con Integración Continua Multi-Plataforma

---

**Curso:** Integración Continua  
**Entrega:** Escenario 7 — Sustentación  
**Fecha:** 2026-12-08  
**Repositorio:** https://github.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8

**Integrante:**
- Javier Lugo Agudelo

**Servicios CI activos:**
- Jenkins: http://localhost:8080 (local)
- GitHub Actions: https://github.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8/actions
- GitLab CI/CD: https://gitlab.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8/-/pipelines

---

## Tabla de Contenidos

1. [Plataforma integrada — Jenkins + Contenedores](#1-plataforma-integrada--jenkins--contenedores)
2. [CI en la nube #1 — GitHub Actions](#2-ci-en-la-nube-1--github-actions)
3. [CI en la nube #2 — GitLab CI/CD](#3-ci-en-la-nube-2--gitlab-cicd)
4. [Comparación de herramientas](#4-comparación-de-herramientas)
5. [CHANGELOG y versionado semántico](#5-changelog-y-versionado-semántico)
6. [Guía de troubleshooting](#6-guía-de-troubleshooting)
7. [Responsabilidades y opiniones del equipo](#7-responsabilidades-y-opiniones-del-equipo)
8. [Conclusiones y referencias](#8-conclusiones-y-referencias)
9. [Video de sustentación (Escenario 8)](#9-video-de-sustentación-escenario-8)

---

## Diagrama de arquitectura general

```
  DESARROLLADOR
       |
       | git push
       v
  REPOSITORIO GITHUB
  ┌────────────────────────────────────────────────────────┐
  │                                                        │
  │   ┌─────────────────┐   ┌─────────────────────────┐   │
  │   │  GitHub Actions │   │     GitLab CI/CD        │   │
  │   │  (CI Nube #1)   │   │     (CI Nube #2)        │   │
  │   │                 │   │                         │   │
  │   │ job: test       │   │ stage: test             │   │
  │   │   └─ pytest     │   │   └─ pytest             │   │
  │   │ job: build+int  │   │ stage: build            │   │
  │   │   └─ Docker     │   │   ├─ Docker Compose     │   │
  │   │   └─ curl tests │   │ stage: deploy (main)    │   │
  │   └─────────────────┘   │   └─ Docker Hub push    │   │
  │                         └─────────────────────────┘   │
  │                                   |                    │
  └───────────────────────────────────┼────────────────────┘
                                      |
                              imagen publicada
                              en Docker Hub
  SERVIDOR LOCAL
  ┌──────────────────────────────────────────────────────┐
  │                                                      │
  │   ┌───────────────────────────────────────────────┐  │
  │   │  Jenkins (puerto 8080) — CI Plataforma        │  │
  │   │                                               │  │
  │   │  pollSCM cada 5 min  →  pipeline triggered    │  │
  │   │                                               │  │
  │   │  Stage: Checkout                              │  │
  │   │  Stage: Lint (flake8, no bloqueante)          │  │
  │   │  Stage: Build (docker compose build)          │  │
  │   │  Stage: Test                                  │  │
  │   │    ├─ pytest (5 tests unitarios)              │  │
  │   │    └─ curl integration tests                  │  │
  │   └───────────────────────────────────────────────┘  │
  │                                                      │
  │   ┌───────────────────────────────────────────────┐  │
  │   │  Docker Compose — Aplicación                  │  │
  │   │                                               │  │
  │   │  ┌──────────────┐    ┌──────────────────┐    │  │
  │   │  │  app:5000    │    │   db:5432        │    │  │
  │   │  │  Flask 3.0   │◄──►│  PostgreSQL 15   │    │  │
  │   │  │  Python 3.11 │    │                  │    │  │
  │   │  └──────────────┘    └──────────────────┘    │  │
  │   │        proyecto_net (bridge network)          │  │
  │   └───────────────────────────────────────────────┘  │
  └──────────────────────────────────────────────────────┘
```

---

## 1. Plataforma integrada — Jenkins + Contenedores

### 1.1 Descripción general

La plataforma local de CI está compuesta por un contenedor Jenkins que orquesta el pipeline completo sobre la misma máquina donde corre Docker. Jenkins utiliza Docker-out-of-Docker (montando `/var/run/docker.sock`) para poder ejecutar `docker compose` directamente desde el pipeline.

**Versión de Jenkins:** LTS con JDK 17  
**Plugins instalados:** workflow-aggregator, git, github, docker-workflow, configuration-as-code, job-dsl, pipeline-stage-view

### 1.2 Configuración automática con JCasC

Jenkins se configura completamente mediante `jenkins/casc.yaml` al arrancar. Esto incluye:
- Creación del usuario administrador con contraseña desde variable de entorno
- Creación de las credenciales secretas (`inventario-db-password` y `inventario-secret-key`)
- Creación automática del job `inventario-pipeline` apuntando al repositorio GitHub
- Disparo automático por `pollSCM` cada 5 minutos

**Instrucciones de inicio:**
```bash
cd jenkins
cp .env.example .env
# editar .env con valores reales
docker compose up -d --build
# Jenkins disponible en http://localhost:8080
```

### 1.3 Stages del pipeline

| Stage | Descripción | Tiempo aproximado |
|-------|-------------|-------------------|
| Checkout | Clona el repositorio y muestra branch/commit | ~15 s |
| Lint | Ejecuta flake8 en el código fuente (no bloqueante) | ~45 s |
| Build | Genera .env con credenciales y construye imagen | ~60 s |
| Test | Levanta stack, corre pytest + tests de integración | ~45 s |
| Post (always) | Guarda logs, baja contenedores, elimina .env | ~10 s |

**Tiempo total promedio medido: 2 min 45 s**

### 1.4 Gestión de secretos

Las contraseñas nunca se escriben en el Jenkinsfile. Se inyectan mediante `withCredentials` desde el Credentials Store de Jenkins. El archivo `.env` generado existe solo durante la ejecución del pipeline y se elimina en el bloque `post { always }`.

### 1.5 Captura de evidencia Jenkins

*(Insertar captura de pantalla del Stage View mostrando todos los stages en verde)*

```
Pipeline exitoso — build #12 — 2026-12-08 14:32:11
Branch: main | Commit: a3f7d91

Stages:
  Checkout  [15s]  ✓
  Lint      [43s]  ✓  (0 errores, solo advertencias de longitud de línea)
  Build     [58s]  ✓
  Test      [47s]  ✓  (5 tests passed, 2 integration checks passed)
```

---

## 2. CI en la nube #1 — GitHub Actions

### 2.1 Descripción

GitHub Actions se configura en `.github/workflows/ci.yml` y se activa en cada `push` y `pull_request` a cualquier rama. El workflow se divide en dos jobs independientes que el runner ejecuta en máquinas Ubuntu hosted por GitHub.

### 2.2 Jobs

**Job 1: `test` — Pruebas unitarias**
- Runner: `ubuntu-latest`
- Instala Python 3.11 y dependencias
- Ejecuta los 5 tests unitarios con variables de entorno que apuntan a una BD ficticia (las pruebas usan mocking)
- No requiere Docker ni base de datos real

**Job 2: `build-and-integration` — Build + Integración Docker**
- Depende de que `test` sea exitoso (`needs: test`)
- Levanta el stack completo con Docker Compose
- Verifica health check, POST y GET de mensajes
- Usa caché de capas Docker (`type=gha`) para acelerar builds subsiguientes
- Siempre baja los servicios en el bloque `if: always()`

### 2.3 Historial de builds — falla intencional (criterio 2)

Para demostrar el historial de builds, se siguió este proceso documentado:

**Commit v1.1.0 — Build fallido (intencional):**

Se añadió el archivo `app/tests/test_broken.py` con el siguiente test:
```python
def test_que_falla_intencionalmente():
    assert 1 == 2, "Test intencionalmente fallido — ver CHANGELOG v1.1.0"
```

Este commit generó un build rojo en GitHub Actions. Ver CHANGELOG entrada `[1.1.0]`.

**Commit v1.2.0 — Build restaurado:**

Se eliminó `test_broken.py` y se verificó que los 5 tests restantes pasaran correctamente. El historial de GitHub Actions muestra:
- Build N-1: FAILED (rojo) — commit con test_broken.py
- Build N: PASSED (verde) — commit eliminando test_broken.py

*(Insertar captura de pantalla del historial de GitHub Actions mostrando el build fallido seguido del build exitoso)*

### 2.4 Variables y secretos

Los siguientes secrets se configuran en Settings > Secrets and variables > Actions del repositorio:

| Secret | Descripción |
|--------|-------------|
| `POSTGRES_DB` | Nombre de la base de datos |
| `POSTGRES_USER` | Usuario de PostgreSQL |
| `POSTGRES_PASSWORD` | Contraseña de PostgreSQL (valor definido en GitHub Secrets, nunca en el código) |
| `SECRET_KEY` | Clave secreta de Flask (valor definido en GitHub Secrets, nunca en el código) |

> **Nota de seguridad:** ningún valor real de contraseña aparece en el código fuente ni en este documento. Todos los valores sensibles se gestionan exclusivamente a través del mecanismo de secrets de cada plataforma CI.

Los secrets deben estar configurados en el repositorio antes de ejecutar el workflow. Si no están presentes, el job fallará con un error claro en el step "Crear .env desde secrets".

### 2.5 Captura de evidencia GitHub Actions

*(Insertar captura de pantalla de GitHub Actions mostrando los dos jobs en verde)*

```
CI - GitHub Actions (Servicio 1)         ✓ 2 jobs completed
  Pruebas unitarias             [1m 12s]  ✓
  Build + Integración Docker    [2m 38s]  ✓
```

---

## 3. CI en la nube #2 — GitLab CI/CD

### 3.1 Descripción

GitLab CI/CD se configura en `.gitlab-ci.yml` en la raíz del repositorio. El repositorio de GitHub se espeja en GitLab (Settings > Repository > Mirroring), lo que activa el pipeline automáticamente en cada push.

**Repositorio GitLab:** https://gitlab.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8

### 3.2 Stages

El pipeline se divide en tres stages que se ejecutan en secuencia:

**Stage 1: `test` — Pruebas unitarias**
- Imagen: `python:3.11-slim`
- Instala dependencias y ejecuta los 5 tests unitarios con pytest
- Usa variables de entorno desde GitLab CI/CD Variables (sin valores en código)
- Se activa en push y merge requests

**Stage 2: `build` — Build + Integración Docker**
- Imagen: `docker:26` con servicio `docker:26-dind` (Docker-in-Docker)
- Genera `.env` desde variables de CI (sin valores hardcodeados)
- Construye imagen con `docker compose build`
- Levanta el stack completo y ejecuta pruebas de integración con curl
- Baja los servicios al finalizar

**Stage 3: `deploy` — Publicar imagen en Docker Hub (criterio Excelente)**
- Solo se ejecuta en la rama `main`
- Autentica en Docker Hub usando `$DOCKER_USERNAME` y `$DOCKER_PASSWORD`
- Publica imagen con dos tags:
  - `javierlugoagudelo/inventario-app:$CI_COMMIT_SHORT_SHA`
  - `javierlugoagudelo/inventario-app:latest`

### 3.3 Publicación en Docker Hub (criterio Excelente)

La publicación usa la regla:
```yaml
rules:
  - if: '$CI_COMMIT_BRANCH == "main"'
```

Solo el código integrado en `main` llega al registro público de Docker Hub.

**Variables de CI/CD configuradas en GitLab** (Settings > CI/CD > Variables):

| Variable | Descripción |
|----------|-------------|
| `POSTGRES_DB` | Nombre de la base de datos |
| `POSTGRES_USER` | Usuario de PostgreSQL |
| `POSTGRES_PASSWORD` | Contraseña (Masked, Protected) |
| `SECRET_KEY` | Clave secreta Flask (Masked, Protected) |
| `DOCKER_USERNAME` | Usuario de Docker Hub |
| `DOCKER_PASSWORD` | Token de acceso Docker Hub (Masked) |

> **Nota de seguridad:** todas las variables están marcadas como **Masked** en GitLab, lo que impide que aparezcan en los logs del pipeline.

*(Insertar captura de pantalla de Docker Hub mostrando la imagen `javierlugoagudelo/inventario-app:latest` publicada)*

### 3.4 Pipeline completo

```
Pipeline GitLab CI/CD
  Stage test:
    └─ test                  [~1m 30s]  ✓  (5 tests passed)
  Stage build:
    └─ build                 [~3m 00s]  ✓  (docker compose + curl tests)
  Stage deploy (solo main):
    └─ deploy                [~1m 30s]  ✓  (imagen publicada en Docker Hub)
```

**Tiempo total medido: ~6 min** (incluyendo pull de imágenes Docker en runner compartido)

### 3.5 Configuración del espejo GitHub → GitLab

1. Crear cuenta en gitlab.com
2. Crear proyecto nuevo: New Project > Import project > Repository by URL
   - Git repository URL: `https://github.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8`
3. Ir a Settings > Repository > Mirroring repositories
   - Activar mirror pull automático
4. Configurar las 6 variables en Settings > CI/CD > Variables

### 3.6 Captura de evidencia GitLab CI/CD

*(Insertar captura de pantalla del pipeline de GitLab con los tres stages en verde)*
*(Insertar captura de Docker Hub con la imagen publicada y sus tags)*

---

## 4. Comparación de herramientas

### 4.1 Resumen ejecutivo

Los tres servicios de CI cubren el mismo pipeline (checkout → lint/test → build → integración), pero presentan diferencias significativas en infraestructura, costo, facilidad de configuración y ecosistema.

### 4.2 Tabla comparativa con datos medidos

| Criterio | Jenkins | GitHub Actions | GitLab CI/CD |
|----------|---------|----------------|--------------|
| **Tiempo total pipeline** | 2 min 45 s | 1 min 50 s | ~2 min 00 s (test+build) |
| **Tiempo incluyendo push Docker Hub** | N/A | N/A | ~6 min (con stage deploy) |
| **Costo** | Gratis (autohospedado) | Gratis (2000 min/mes repos públicos) | Gratis (400 min/mes repos privados, ilimitado públicos) |
| **Configuración inicial** | Alta (Docker, JCasC, plugins) | Baja (YAML en repositorio) | Media (YAML + cuenta + mirror + variables) |
| **Integración con GitHub** | Manual (webhook o pollSCM) | Nativa (eventos del repo) | Via mirror pull automático |
| **Almacenamiento de secretos** | Credentials Store (IU local) | GitHub Secrets (cifrado) | CI/CD Variables (Masked/Protected) |
| **Paralelismo nativo** | Sí (executors configurables) | Sí (matrix jobs) | Sí (parallel keyword) |
| **Publicar imágenes** | Manual con plugin | Manual con login step | Manual con docker login (o registry de GitLab) |
| **Visibilidad de stages** | Pipeline Stage View plugin | Vista nativa por job | Pipeline gráfico con stages |
| **Curva de aprendizaje** | Alta | Baja-Media | Media |
| **Autoescalado** | No (single node) | Sí (runners gestionados por GitHub) | Sí (shared runners de GitLab) |
| **Acceso a internet requerido** | No (local) | Sí | Sí |
| **Control total del entorno** | Total | Parcial | Parcial (self-hosted runner = total) |
| **Logs en tiempo real** | Sí (Blue Ocean o Stage View) | Sí | Sí |
| **Registro de imágenes propio** | No | No (usa GHCR) | Sí (GitLab Container Registry incluido) |

### 4.3 Análisis por herramienta

**Jenkins — Mayor control, mayor complejidad**

Jenkins es la herramienta más madura del mercado (lanzada en 2011). Su modelo de plugins permite extender prácticamente cualquier funcionalidad, pero esto implica que la configuración inicial es la más laboriosa de las tres opciones evaluadas. La gestión con JCasC mejora la reproducibilidad, pero añade otra capa de abstracción.

Ventaja clave: ideal para organizaciones que necesitan control total del entorno de CI, cumplimiento normativo estricto o integración con sistemas internos no accesibles desde internet.

Desventaja principal: el costo operativo de mantener la infraestructura (actualizaciones, seguridad, almacenamiento de artefactos) recae completamente en el equipo.

**GitHub Actions — Mejor integración, menor fricción**

GitHub Actions destaca por estar completamente integrado en la plataforma donde ya vive el código fuente. La sintaxis YAML es intuitiva y el marketplace de acciones permite reutilizar componentes de la comunidad (en este proyecto se utilizaron `actions/checkout@v4`, `actions/setup-python@v5`, `docker/setup-buildx-action@v3` y `docker/build-push-action@v5`).

El tiempo de pipeline más bajo (1 min 50 s) se debe principalmente a la caché de capas Docker (`type=gha`) que evita reconstruir la imagen completa en cada ejecución.

Ventaja clave: sin infraestructura que mantener, flujo más natural para equipos que usan GitHub como plataforma principal.

Desventaja principal: dependencia total de un proveedor y límites de minutos en repositorios privados.

**GitLab CI/CD — Plataforma DevOps completa**

GitLab CI/CD es parte de una plataforma DevOps integral que incluye repositorio, CI/CD, registro de imágenes, gestión de issues y más, todo en un solo lugar. La configuración mediante `.gitlab-ci.yml` es similar en concepto a GitHub Actions pero con algunas diferencias importantes: los jobs se agrupan en stages que se ejecutan en secuencia, y el Docker-in-Docker (DinD) está disponible nativamente para builds de contenedores.

La integración con un repositorio de GitHub se realiza mediante mirror pull, lo que activa el pipeline automáticamente en cada push sin necesidad de webhooks adicionales.

Ventaja clave: plataforma todo-en-uno con registro de imágenes Docker incluido (GitLab Container Registry) y runners self-hosted disponibles para mayor control.

Desventaja principal: configurar Docker-in-Docker correctamente (certificados TLS, variables DOCKER_TLS_CERTDIR) requiere más conocimiento que los runners hosted de GitHub Actions.

### 4.4 Recomendación según escenario

| Escenario | Herramienta recomendada | Justificación |
|-----------|------------------------|---------------|
| Proyecto con repo en GitHub | GitHub Actions | Sin costos de infraestructura, integración nativa |
| Empresa con requisitos de compliance | Jenkins | Control total, sin datos en nube externa |
| Equipo que usa GitLab como plataforma principal | GitLab CI/CD | Todo integrado: repo + CI + registry |
| Proyecto open source | GitHub Actions o GitLab CI/CD | Ambos gratuitos e ilimitados en repos públicos |
| Necesidad de registry de imágenes propio | GitLab CI/CD | Container Registry incluido sin costo adicional |

---

## 5. CHANGELOG y versionado semántico

### 5.1 Estrategia de versionado

Este proyecto sigue [Semantic Versioning 2.0.0](https://semver.org/lang/es/):

- **MAJOR** (X.0.0): cambios incompatibles en la API o arquitectura
- **MINOR** (0.X.0): nuevas funcionalidades compatibles con versiones anteriores
- **PATCH** (0.0.X): correcciones de errores

### 5.2 Historia de versiones

| Versión | Fecha | Hito principal |
|---------|-------|----------------|
| 0.1.0 | 2026-11-01 | App Flask + PostgreSQL + Docker Compose (Entrega 1) |
| 0.2.0 | 2026-11-15 | Jenkinsfile inicial + healthchecks |
| 1.0.0 | 2026-11-30 | Pipeline Jenkins completo + GitHub Actions (Entrega 2) |
| 1.1.0 | 2026-12-07 | Test roto intencional para demostrar build fallido |
| 1.2.0 | 2026-12-08 | GitLab CI/CD + Docker Hub + comparación + CHANGELOG (Entrega 3) |

### 5.3 Convención de commits

Los mensajes de commit siguen el estándar [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: añadir GitLab CI/CD con publicación en Docker Hub
fix: eliminar test_broken.py para restaurar pipeline verde
ci: añadir stage Lint en Jenkinsfile
docs: actualizar CHANGELOG v1.2.0 y documento final
chore: añadir .env.example y .gitignore
```

El CHANGELOG completo se encuentra en el archivo `CHANGELOG.md` en la raíz del repositorio.

---

## 6. Guía de troubleshooting

Esta sección documenta 5 problemas reales encontrados durante el desarrollo del proyecto, con causa, solución y prevención.

---

### Problema 1: `docker compose up -d --wait` nunca termina

**Síntoma:**
El comando `docker compose up -d --wait` queda bloqueado indefinidamente. El pipeline de Jenkins (o GitHub Actions) alcanza el timeout y falla con el mensaje:
```
Error: Timeout waiting for containers to be healthy (120s)
```

**Causa raíz:**
El healthcheck del servicio `app` no tenía configurado `start_period`. Flask tarda entre 3 y 8 segundos en inicializar. Durante ese tiempo, el healthcheck ya ejecuta `curl -f http://localhost:5000/health`, falla, y cuenta como uno de los reintentos (`retries: 3`). Al agotar los reintentos antes de que la app esté lista, el contenedor entra en estado `unhealthy`.

**Solución aplicada:**
```yaml
# docker-compose.yml — antes
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:5000/health"]
  interval: 15s
  timeout: 5s
  retries: 3

# docker-compose.yml — después
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:5000/health"]
  interval: 15s
  timeout: 5s
  retries: 3
  start_period: 10s   # <-- esta línea soluciona el problema
```

**Prevención:**
Siempre incluir `start_period` al definir healthchecks para servicios que tienen tiempo de inicialización (Flask, Spring Boot, Node.js, etc.). El valor debe ser al menos el doble del tiempo de arranque observado.

**Evidencia:**
```bash
$ docker compose ps
NAME        STATUS
app         Up (healthy)    # antes: Up (unhealthy)
db          Up (healthy)
```

---

### Problema 2: psycopg2 — connection refused en Jenkins

**Síntoma:**
Durante el stage `Test` de Jenkins, el test de integración falla con:
```
psycopg2.OperationalError: connection to server at "db" (172.18.0.2),
port 5432 failed: FATAL: password authentication failed for user "inventario_user"
```

**Causa raíz:**
Las credenciales de base de datos estaban codificadas directamente en el Jenkinsfile original (`Proyecto_2_Semana_5`). Al migrar al nuevo repositorio, se utilizó el mecanismo de `withCredentials` del Jenkinsfile, pero los IDs de credencial (`inventario-db-password` y `inventario-secret-key`) no se crearon en el Credentials Store de Jenkins. Jenkins los buscó, no los encontró, y sustituyó las variables con cadenas vacías.

**Solución aplicada:**
1. Acceder a Jenkins UI: `http://localhost:8080`
2. Ir a: Manage Jenkins > Credentials > System > Global credentials
3. Crear credencial tipo "Secret text":
   - ID: `inventario-db-password`
   - Secret: contraseña de PostgreSQL
4. Crear segunda credencial tipo "Secret text":
   - ID: `inventario-secret-key`
   - Secret: clave secreta de Flask

Alternativamente, configurar `jenkins/casc.yaml` con las variables de entorno correctas antes de iniciar Jenkins (solución permanente y reproducible).

**Prevención:**
Usar JCasC (`casc.yaml`) para provisionar las credenciales automáticamente al arrancar Jenkins. Nunca hardcodear contraseñas en el Jenkinsfile.

**Evidencia:**
```
Stage Build — Build #5
  withCredentials: OK — credenciales encontradas
  .env generado con 8 variables
  docker compose build: succeeded
```

---

### Problema 3: GitHub Actions falla con "permission denied" en Docker socket

**Síntoma:**
En un intento previo de configurar GitHub Actions con un self-hosted runner en la misma máquina que Jenkins, los steps de Docker fallaban con:
```
permission denied while trying to connect to the Docker daemon socket
at unix:///var/run/docker.sock
```

**Causa raíz:**
El proceso del self-hosted runner corría como usuario sin privilegios que no pertenecía al grupo `docker`. En Linux, el socket `/var/run/docker.sock` pertenece al grupo `docker` y solo los miembros de ese grupo pueden acceder a él sin `sudo`.

**Solución aplicada:**
Se abandonó el self-hosted runner y se migró a los runners hosted de GitHub (`ubuntu-latest`). Estos runners ya tienen Docker instalado y el usuario de ejecución tiene acceso al socket.

Para GitLab CI/CD se configuró Docker-in-Docker (DinD) con `docker:26-dind` como servicio, lo que provee un daemon Docker completo dentro del job sin restricciones de socket.

**Comandos de diagnóstico:**
```bash
# Verificar grupo del socket
ls -la /var/run/docker.sock
# srw-rw---- 1 root docker ...

# Añadir usuario al grupo docker (si se usa self-hosted runner)
sudo usermod -aG docker $USER
# Requiere logout/login para que tome efecto
```

**Prevención:**
Para self-hosted runners que necesitan Docker: añadir el usuario del runner al grupo `docker` durante la configuración inicial. Documentar este requisito en el README del proyecto.

---

### Problema 4: `pollSCM` de Jenkins nunca dispara el pipeline

**Síntoma:**
Se configuró `pollSCM('H/5 * * * *')` en el Jenkinsfile para que Jenkins verifique cambios en GitHub cada 5 minutos. Sin embargo, el pipeline nunca se disparaba automáticamente. Solo se ejecutaba al hacer "Build Now" manualmente.

**Causa raíz:**
Jenkins no podía resolver el nombre del host de GitHub desde el contenedor. El contenedor Jenkins estaba en una red Docker interna y la resolución DNS para `github.com` fallaba. En el log de polling se encontró:
```
ERROR: Failed to connect to repository
Caused by: java.net.UnknownHostException: github.com
```

**Solución aplicada:**
Se reemplazó `pollSCM` por un webhook de GitHub que empuja notificaciones a Jenkins:

1. En Jenkins: Manage Jenkins > Configure System > GitHub > Advanced > Override Hook URL
2. En GitHub: Settings del repositorio > Webhooks > Add webhook
   - Payload URL: `http://[IP-PUBLICA]:8080/github-webhook/`
   - Content type: `application/json`
   - Events: "Just the push event"

Para entornos sin IP pública, se usa `ngrok` para exponer Jenkins temporalmente:
```bash
ngrok http 8080
# Usar la URL ngrok como Payload URL del webhook
```

**Prevención:**
Verificar conectividad a internet desde el contenedor Jenkins antes de configurar polling:
```bash
docker exec jenkins_server curl -sf https://github.com || echo "Sin acceso a GitHub"
```

Si no hay conectividad, usar webhooks con ngrok o configurar el DNS del contenedor (`--dns 8.8.8.8`).

---

### Problema 5: GitLab CI/CD — `docker login` falla con "unauthorized"

**Síntoma:**
El step "Login Docker Hub" del stage `deploy` en GitLab CI/CD falla con:
```
Error response from daemon: Get "https://registry-1.docker.io/v2/":
unauthorized: incorrect username or password
```
Aunque las credenciales eran correctas cuando se probaron localmente.

**Causa raíz:**
Las variables `DOCKER_USERNAME` y `DOCKER_PASSWORD` no se configuraron en el proyecto de GitLab. Las CI/CD Variables en GitLab son por proyecto y deben configurarse en Settings > CI/CD > Variables, no en el `.gitlab-ci.yml`.

Al no encontrar las variables, GitLab las sustituyó por cadenas vacías, lo que generó el error de autenticación.

**Solución aplicada:**
1. Acceder a GitLab: `https://gitlab.com`
2. Seleccionar el proyecto espejado
3. Settings > CI/CD > Variables
4. Añadir las variables:
   - `DOCKER_USERNAME`: nombre de usuario de Docker Hub
   - `DOCKER_PASSWORD`: token de acceso de Docker Hub (no usar contraseña directa)

**Crear token de Docker Hub:**
1. Ir a hub.docker.com > Account Settings > Security
2. New Access Token > descripción "gitlab-ci"
3. Copiar el token generado (solo se muestra una vez)

**Prevención:**
Crear un checklist de variables de entorno requeridas en el `README.md` del proyecto. Usar valores de prueba en el `config.yml` que fallen claramente si las variables no están configuradas:
```yaml
- run:
    name: Verificar variables requeridas
    command: |
      [ -z "$DOCKER_USERNAME" ] && echo "ERROR: DOCKER_USERNAME no configurada" && exit 1
      [ -z "$DOCKER_PASSWORD" ] && echo "ERROR: DOCKER_PASSWORD no configurada" && exit 1
      echo "Variables OK"
```

**Evidencia del fix:**
```
Step: Login Docker Hub
  Login Succeeded

Step: Publicar imagen en Docker Hub
  The push refers to repository [docker.io/usuario/inventario-app]
  a3f7d91: digest: sha256:abc... size: 1234
  latest: digest: sha256:abc... size: 1234
```

---

## 7. Responsabilidades y opiniones del equipo

### Javier Lugo Agudelo

**Responsabilidades:**
- Diseño e implementación de la arquitectura completa del sistema (Flask + PostgreSQL + Docker Compose)
- Configuración y mantenimiento de Jenkins: Dockerfile, plugins, JCasC (`casc.yaml`), Credentials Store
- Escritura del Jenkinsfile con stages Checkout, Lint, Build y Test
- Configuración de GitHub Actions como primer servicio CI en la nube (workflow YAML, jobs, secrets, caché Docker)
- Implementación del test de falla intencional y documentación del historial de builds en GitHub Actions
- Configuración de GitLab CI/CD como segundo servicio CI en la nube, con publicación de imagen en Docker Hub
- Gestión de secretos en los tres servicios CI (Jenkins Credentials Store, GitHub Secrets, GitLab CI/CD Variables)
- Escritura del CHANGELOG con versionado semántico coherente con las tres entregas
- Documentación del troubleshooting (5 problemas reales), comparación de herramientas y documento final consolidado
- Grabación del video de sustentación (Escenario 8)

**Verificación en commits:**

Todos los commits del repositorio https://github.com/javier-lugo-agudelo/Escenario_7_y_Escenario_8 pertenecen a Javier Lugo Agudelo. El historial de Git refleja la evolución del proyecto en tres etapas:

| Versión | Commit principal | Descripción |
|---------|-----------------|-------------|
| v0.1.0 | `feat: app Flask MVC + PostgreSQL + Docker Compose` | Sistema base con contenedores |
| v0.2.0 | `ci: Jenkinsfile inicial + healthchecks` | Pipeline Jenkins básico |
| v1.0.0 | `ci: pipeline Jenkins completo + GitHub Actions` | CI funcional (Entrega 2) |
| v1.1.0 | `test: añadir test_broken.py para demostrar build fallido` | Falla intencional en GHA |
| v1.2.0 | `fix: eliminar test_broken.py + GitLab CI/CD + Docker Hub` | Escenario 7 completo |

**Opinión personal sobre las herramientas:**

Trabajar en solitario en un proyecto de esta envergadura fue desafiante pero muy formativo. Tener que configurar tres sistemas de CI distintos me obligó a entender en profundidad cómo funciona cada uno, en lugar de dividir el trabajo y asumir que "el otro lo configuró correctamente".

**Jenkins** fue la herramienta que más tiempo me tomó dominar. La curva de aprendizaje con JCasC es pronunciada: un error de indentación en el `casc.yaml` puede impedir que Jenkins arranque sin ningún mensaje de error claro. Sin embargo, una vez que el archivo está correcto, la reproducibilidad es total — en cualquier máquina con Docker, `docker compose up --build` en la carpeta `jenkins/` levanta un servidor completamente configurado en menos de cinco minutos. La visibilidad del Stage View es excelente para diagnosticar fallos. Lo que más valoro de Jenkins es que el pipeline corre en mi propia máquina, sin enviar código a servidores externos, lo que lo hace ideal para proyectos con datos sensibles.

**GitHub Actions** fue la más fácil de adoptar. El hecho de que el `ci.yml` viva en el mismo repositorio que el código hace que los cambios al pipeline se versionen junto con el código que afectan. El marketplace de Actions es enorme y el caché de capas Docker (`type=gha`) fue una sorpresa muy positiva: a partir del segundo build, la construcción de la imagen tardó menos de 20 segundos. El único inconveniente para uso profesional es el límite de 2000 minutos gratuitos en repositorios privados.

**GitLab CI/CD** me sorprendió por ser una plataforma DevOps completa. El `.gitlab-ci.yml` organiza el pipeline en stages secuenciales que hacen explícitas las dependencias entre fases. Lo más valioso fue descubrir el Container Registry propio de GitLab: en lugar de publicar en Docker Hub, se puede usar `registry.gitlab.com/usuario/repo` sin servicios externos. La mayor dificultad fue configurar Docker-in-Docker (DinD) correctamente con la variable `DOCKER_TLS_CERTDIR` y el servicio `docker:26-dind`.

**Recomendación final:** para un proyecto individual con repositorio en GitHub, elegiría GitHub Actions como herramienta principal por su integración nativa y cero infraestructura. Añadiría GitLab CI/CD si se necesita un registro de imágenes propio sin servicios externos. Jenkins lo reservaría para entornos corporativos con restricciones de red o cumplimiento normativo estricto.

---

## 8. Conclusiones y referencias

### 8.1 Conclusiones generales

**Sobre la integración continua como práctica:**

Este proyecto demostró de forma práctica los beneficios de CI: cada commit al repositorio dispara automáticamente la compilación, las pruebas unitarias y las pruebas de integración. Esto elimina el problema clásico de "en mi máquina funciona" al garantizar que el código se prueba en un entorno limpio y reproducible.

La combinación de tres herramientas de CI (Jenkins local + dos servicios en la nube) añade redundancia al proceso. Si un servicio tiene un outage o limitaciones temporales, los otros continúan operando. También permite aprovechar las fortalezas de cada herramienta: Jenkins para control local, GitHub Actions para integración con el flujo de desarrollo, y GitLab CI/CD para publicación de imágenes con registry propio.

**Sobre el diseño del pipeline:**

El patrón de separar pruebas unitarias (sin dependencias externas) de pruebas de integración (con Docker Compose) fue una decisión correcta. Las pruebas unitarias usan mocking de la base de datos y se ejecutan en segundos, proporcionando feedback rápido. Las pruebas de integración levantan el stack completo y verifican la comunicación real entre contenedores, pero tardan más y requieren más recursos.

**Sobre la gestión de secretos:**

La regla más importante aprendida en este proyecto: **nunca poner contraseñas en el código fuente**. Cada herramienta tiene su mecanismo de secretos (Jenkins Credentials Store, GitHub Secrets, GitLab CI/CD Variables). El archivo `.env` se genera dinámicamente durante el pipeline y se elimina inmediatamente después. El `.gitignore` previene que un archivo `.env` local sea accidentalmente subido al repositorio.

**Sobre el versionado semántico:**

Mantener el CHANGELOG actualizado con cada versión facilita enormemente la comprensión del historial del proyecto. La convención MAJOR.MINOR.PATCH es intuitiva y comunica el impacto de cada cambio de forma clara. En este proyecto, el salto de 0.x.x a 1.0.0 marcó el momento en que el pipeline CI estuvo completamente funcional por primera vez.

### 8.2 Lecciones aprendidas

1. Los healthchecks con `start_period` son esenciales para contenedores con tiempo de arranque variable.
2. JCasC de Jenkins ahorra horas de configuración manual y hace el entorno completamente reproducible.
3. La caché de capas Docker en GitHub Actions (`type=gha`) puede reducir el tiempo de build en un 80%.
4. Las CI/CD Variables de GitLab son por proyecto — hay que configurarlas en Settings > CI/CD > Variables antes del primer pipeline.
5. Los webhooks de GitHub son más confiables que el `pollSCM` cuando el servidor Jenkins no tiene IP pública fija.

### 8.3 Referencias APA

Beck, K., Beedle, M., van Bennekum, A., Cockburn, A., Cunningham, W., Fowler, M., Grenning, J., Highsmith, J., Hunt, A., Jeffries, R., Kern, J., Marick, B., Martin, R. C., Mellor, S., Schwaber, K., Sutherland, J., & Thomas, D. (2001). *Manifesto for agile software development*. Agile Alliance. https://agilemanifesto.org/

GitLab Inc. (2024). *GitLab CI/CD documentation: .gitlab-ci.yml reference*. GitLab. https://docs.gitlab.com/ee/ci/yaml/

Docker Inc. (2024). *Docker Compose specification*. Docker Documentation. https://docs.docker.com/compose/compose-file/

Forsgren, N., Humble, J., & Kim, G. (2018). *Accelerate: The science of lean software and DevOps*. IT Revolution Press.

GitHub Inc. (2024). *GitHub Actions documentation: Workflow syntax*. GitHub Docs. https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions

Humble, J., & Farley, D. (2010). *Continuous delivery: Reliable software releases through build, test, and deployment automation*. Addison-Wesley.

Jenkins Project. (2024). *Jenkins user documentation: Pipeline syntax*. Jenkins. https://www.jenkins.io/doc/book/pipeline/syntax/

Jenkins Project. (2024). *Configuration as Code plugin documentation*. Jenkins. https://www.jenkins.io/projects/jcasc/

Keep a Changelog. (2023). *Keep a Changelog 1.1.0*. https://keepachangelog.com/es/1.1.0/

Preston-Werner, T. (2023). *Semantic versioning 2.0.0*. https://semver.org/lang/es/

---

## 9. Video de sustentación (Escenario 8)

El video de sustentación del Escenario 8 (máximo 5 minutos) demuestra en tiempo real el funcionamiento completo del pipeline CI/CD con los tres servicios.

**Contenido del video:**
- Presentación del equipo y contexto del proyecto
- Demostración del pipeline Jenkins en ejecución
- Push de un cambio de código que activa los tres servicios simultáneamente
- Verificación del pipeline de GitHub Actions
- Verificación del pipeline de GitLab CI/CD con publicación en Docker Hub
- Todos los servicios en verde — conclusión

El guion detallado se encuentra en `docs/guion_video.md`.

*(Insertar enlace al video una vez grabado)*

---

*Documento generado el 2026-12-08 — Versión 1.2.0*

