#!/bin/bash
# ─────────────────────────────────────────────────────────────────
#  ilarri.sh — Script para manejar el proyecto Ilarri con Docker
#  Uso: ./ilarri.sh [local|prod] [up|down|logs|build|reset]
# ─────────────────────────────────────────────────────────────────

set -e

ENTORNO=$1
ACCION=${2:-up}

mostrar_ayuda() {
  echo ""
  echo "  🌟 Ilarri — Control Docker"
  echo ""
  echo "  Uso: ./ilarri.sh [entorno] [acción]"
  echo ""
  echo "  Entornos:"
  echo "    local    → desarrollo con hot-reload"
  echo "    prod     → producción optimizada"
  echo ""
  echo "  Acciones:"
  echo "    up       → levantar servicios (default)"
  echo "    down     → detener servicios"
  echo "    logs     → ver logs en tiempo real"
  echo "    build    → reconstruir imágenes"
  echo "    reset    → eliminar volúmenes (¡borra la BD!)"
  echo ""
  echo "  Ejemplos:"
  echo "    ./ilarri.sh local"
  echo "    ./ilarri.sh local logs"
  echo "    ./ilarri.sh prod up"
  echo "    ./ilarri.sh prod down"
  echo ""
}

if [ -z "$ENTORNO" ]; then
  mostrar_ayuda
  exit 0
fi

# Determinar archivo compose y env según entorno
case $ENTORNO in
  local)
    COMPOSE_FILE="docker/docker-compose.local.yml"
    echo "🔧  Entorno: LOCAL (hot-reload activado)"
    ;;
  prod)
    COMPOSE_FILE="docker/docker-compose.prod.yml"
    echo "🚀  Entorno: PRODUCCIÓN"
    ;;
  *)
    echo "❌  Entorno desconocido: '$ENTORNO'. Usa 'local' o 'prod'."
    mostrar_ayuda
    exit 1
    ;;
esac

# Ejecutar acción
case $ACCION in
  up)
    docker compose -f $COMPOSE_FILE up -d
    echo ""
    echo "✅  Servicios levantados."
    if [ "$ENTORNO" = "local" ]; then
      echo "   Frontend → http://localhost:3000"
      echo "   Backend  → http://localhost:8000"
      echo "   Docs API → http://localhost:8000/docs"
    fi
    ;;
  down)
    docker compose -f $COMPOSE_FILE down
    echo "🛑  Servicios detenidos."
    ;;
  logs)
    docker compose -f $COMPOSE_FILE logs -f
    ;;
  build)
    docker compose -f $COMPOSE_FILE build --no-cache
    echo "🏗️   Imágenes reconstruidas."
    ;;
  reset)
    echo "⚠️   Esto eliminará los volúmenes (incluyendo la base de datos)."
    read -p "   ¿Estás seguro? (s/N): " confirm
    if [ "$confirm" = "s" ] || [ "$confirm" = "S" ]; then
      docker compose -f $COMPOSE_FILE down -v
      echo "🗑️   Volúmenes eliminados."
    else
      echo "   Cancelado."
    fi
    ;;
  *)
    echo "❌  Acción desconocida: '$ACCION'."
    mostrar_ayuda
    exit 1
    ;;
esac
