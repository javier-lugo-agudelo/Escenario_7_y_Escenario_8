# Changelog

Todos los cambios notables de este proyecto están documentados aquí.
Formato basado en [Keep a Changelog](https://keepachangelog.com/es/1.1.0/).
Versionado semántico: [SemVer](https://semver.org/lang/es/).

## [Unreleased]

## [1.2.0] - 2026-12-08

### Añadido
- GitLab CI/CD como segundo servicio de CI en la nube con publicación de imagen en Docker Hub
- Stage de Lint en Jenkinsfile con flake8 (no bloqueante)
- Comparación de herramientas CI con datos medidos (Jenkins, GitHub Actions, CircleCI)
- CHANGELOG con versionado semántico coherente con las tres entregas
- Documento final consolidado con diagrama de flujo, capturas y referencias APA
- `.env.example` y `.gitignore` para facilitar configuración del proyecto
- Video de sustentación (Escenario 8): cambio en código dispara los tres servicios CI

### Cambiado
- Jenkinsfile: añadido stage Lint antes de Build para detectar errores de estilo temprano
- GitHub Actions workflow: separado en dos jobs (test y build-integration) para mejor visibilidad
- `casc.yaml`: actualizado branch de `master` a `main`
- Footer de la app actualizado a "Escenario 7"

### Corregido
- Build fallido en GitHub Actions (v1.1.0) por test intencionalmente roto — corregido eliminando `test_broken.py`

## [1.1.0] - 2026-12-07

### Añadido
- `test_broken.py`: prueba intencionalmente fallida para demostrar historial de build fallido en GitHub Actions
- Disparo automático en GitHub Actions en cada push y pull request

### Corregido
- Eliminado `test_broken.py` para restaurar pipeline verde

## [1.0.0] - 2026-11-30

### Añadido
- Pipeline Jenkins completo (Checkout → Build → Test) con disparo automático via pollSCM
- GitHub Actions como primer servicio CI en la nube (build + pruebas de integración)
- Jenkinsfile con credenciales inyectadas desde Jenkins Credentials Store
- Jenkins configurado con JCasC (casc.yaml) y job creado automáticamente al inicio
- Pruebas unitarias con pytest y mocking de PostgreSQL (5 tests, sin DB real)
- Pruebas de integración entre contenedores via curl dentro del contenedor app

## [0.2.0] - 2026-11-15

### Añadido
- Jenkinsfile inicial con stages Checkout, Build y Test
- Contenedor Jenkins con Docker-out-of-Docker y plugins preinstalados
- Healthchecks en docker-compose para ambos servicios (app y db)

## [0.1.0] - 2026-11-01

### Añadido
- Sistema de inventarios Flask + PostgreSQL con arquitectura MVC
- Dos contenedores orquestados con Docker Compose (app + db)
- Red Docker interna `proyecto_net` para comunicación entre contenedores
- CRUD completo de productos con movimientos de stock
- Alertas de stock bajo en el panel principal
- 5 pruebas unitarias con mocking de base de datos
