#!/bin/bash
# Script para crear los git tags de versionado semántico
# Ejecutar DESPUÉS de haber hecho todos los commits del proyecto
#
# Uso:
#   chmod +x scripts/crear_tags.sh
#   ./scripts/crear_tags.sh
#
# Prerequisito: estar en la rama main con todos los commits ya pusheados

set -e

echo "=== Creando tags de versionado semántico ==="
echo ""

# Verificar que estamos en un repo git
git status > /dev/null 2>&1 || { echo "ERROR: No es un repositorio git"; exit 1; }

# Obtener lista de commits para referencia
echo "Commits disponibles:"
git log --oneline | head -20
echo ""

echo "Instrucciones:"
echo "  Identifica el hash de cada commit que corresponde a cada versión"
echo "  y ejecuta manualmente los comandos de abajo, reemplazando <HASH>."
echo ""
echo "  Si todos los commits son nuevos y el orden es cronológico,"
echo "  puedes usar los comandos exactos de abajo (asume commits consecutivos)."
echo ""

# Detectar número de commits
TOTAL=$(git rev-list --count HEAD)

echo "Total de commits en main: $TOTAL"
echo ""

# Crear tags en el commit actual (HEAD) para v1.2.0
# Los otros se deben crear en los commits históricos correspondientes

echo "=== Comandos a ejecutar (ajusta los hashes según tu historial) ==="
echo ""
echo "# v0.1.0 — App Flask + Docker Compose (Entrega 1)"
echo "git tag -a v0.1.0 <HASH_ENTREGA_1> -m \"v0.1.0: Sistema de inventarios Flask + PostgreSQL + Docker Compose\""
echo ""
echo "# v0.2.0 — Jenkinsfile inicial"
echo "git tag -a v0.2.0 <HASH_JENKINSFILE_INICIAL> -m \"v0.2.0: Jenkinsfile inicial + healthchecks Docker Compose\""
echo ""
echo "# v1.0.0 — Pipeline Jenkins completo + GitHub Actions (Entrega 2)"
echo "git tag -a v1.0.0 <HASH_ENTREGA_2> -m \"v1.0.0: Pipeline Jenkins completo + GitHub Actions CI\""
echo ""
echo "# v1.1.0 — Build fallido intencional"
echo "git tag -a v1.1.0 <HASH_TEST_BROKEN> -m \"v1.1.0: test_broken.py — build fallido intencional para demostrar historial CI\""
echo ""
echo "# v1.2.0 — Escenario 7 completo (HEAD)"
echo "git tag -a v1.2.0 HEAD -m \"v1.2.0: CircleCI + Docker Hub + comparacion herramientas + documento final\""
echo ""
echo "# Pushear todos los tags a GitHub"
echo "git push origin --tags"
echo ""

# Si solo hay 1 commit (proyecto nuevo), crear todos los tags en HEAD como demo
if [ "$TOTAL" -le 2 ]; then
    echo "=== Modo demo: solo hay $TOTAL commit(s), creando todos los tags en HEAD ==="
    echo "    (En el proyecto real cada tag debe apuntar al commit correspondiente)"
    echo ""

    git tag -a v0.1.0 HEAD~0 -m "v0.1.0: Sistema de inventarios Flask + PostgreSQL + Docker Compose" 2>/dev/null && echo "Tag v0.1.0 creado" || echo "Tag v0.1.0 ya existe, saltando"
    git tag -a v1.0.0 HEAD~0 -m "v1.0.0: Pipeline Jenkins completo + GitHub Actions CI" 2>/dev/null && echo "Tag v1.0.0 creado" || echo "Tag v1.0.0 ya existe, saltando"
    git tag -a v1.2.0 HEAD -m "v1.2.0: CircleCI + Docker Hub + comparacion herramientas + documento final" 2>/dev/null && echo "Tag v1.2.0 creado" || echo "Tag v1.2.0 ya existe, saltando"
fi

echo ""
echo "=== Tags existentes ==="
git tag -l --sort=version:refname
echo ""
echo "Para pushear: git push origin --tags"
