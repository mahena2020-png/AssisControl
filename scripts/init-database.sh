#!/usr/bin/env bash
set -euo pipefail

sqlcmd=/opt/mssql-tools18/bin/sqlcmd

if [[ -z "${MSSQL_SA_PASSWORD:-}" ]]; then
  echo "Falta MSSQL_SA_PASSWORD para inicializar DB_AssisControl." >&2
  exit 1
fi

state="$("$sqlcmd" -S database -U sa -P "$MSSQL_SA_PASSWORD" -C -b -h -1 -W \
  -Q "SET NOCOUNT ON; IF DB_ID(N'DB_AssisControl') IS NULL SELECT N'MISSING'; ELSE IF OBJECT_ID(N'DB_AssisControl.dbo.usuario', N'U') IS NOT NULL SELECT N'READY'; ELSE SELECT N'INCOMPLETE';")"

if grep -q "READY" <<< "$state"; then
  echo "DB_AssisControl ya está inicializada; se conservan sus datos."
  "$sqlcmd" -S database -U sa -P "$MSSQL_SA_PASSWORD" -C -b -d DB_AssisControl \
    -i /scripts/migracion-matricula.sql
  exit 0
fi

if grep -q "INCOMPLETE" <<< "$state"; then
  echo "DB_AssisControl ya existe pero no está completa; no se vuelve a ejecutar el script porque limpia tablas." >&2
  exit 1
fi

echo "Creando DB_AssisControl con las tablas y el usuario de demostración."
"$sqlcmd" -S database -U sa -P "$MSSQL_SA_PASSWORD" -C -b \
  -i /scripts/DB_AssisControl.sql
"$sqlcmd" -S database -U sa -P "$MSSQL_SA_PASSWORD" -C -b -d DB_AssisControl \
  -i /scripts/migracion-matricula.sql
