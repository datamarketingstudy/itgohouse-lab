#!/usr/bin/env bash
# 잇고하우스 실습 환경 준비
#   1) 데이터 파일(itgohouse.duckdb)을 GitHub Releases에서 내려받아 data/에 둔다
#   2) Claude Code에 DuckDB MCP 서버를 이 폴더 전용(local)으로 등록한다 (읽기 전용)
# 사용법: 저장소 폴더에서  bash setup.sh
set -euo pipefail

REPO="datamarketingstudy/itgohouse-lab"
VERSION="v0.6"
ZIP="itgohouse-${VERSION}.zip"
DB="data/itgohouse.duckdb"
MCP_NAME="itgohouse"

cd "$(dirname "$0")"
ROOT="$(pwd)"

need() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "[멈춤] '$1' 이(가) 설치되어 있지 않습니다. $2"
    exit 1
  fi
}
need claude "Claude Code 설치: https://docs.claude.com/ko/docs/claude-code/setup"
need uvx    "uv 설치: curl -LsSf https://astral.sh/uv/install.sh | sh  (설치 뒤 터미널을 다시 여세요)"
need unzip  "unzip을 설치해 주세요."

# 1) 데이터 내려받기
if [ -f "$DB" ]; then
  echo "[1/2] 데이터 파일이 이미 있습니다: $DB (건너뜀)"
else
  echo "[1/2] 데이터 파일 내려받는 중 ($ZIP, 약 200MB)"
  mkdir -p data
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    gh release download "$VERSION" -R "$REPO" -p "$ZIP" -D data --clobber
  else
    curl -fL --progress-bar -o "data/$ZIP" "https://github.com/$REPO/releases/download/$VERSION/$ZIP"
  fi
  unzip -o -q "data/$ZIP" -d data
  rm -f "data/$ZIP"
  echo "      완료: $DB"
fi

# 2) Claude Code에 DuckDB MCP 등록 (이 폴더에서만 쓰는 local 범위, 읽기 전용)
echo "[2/2] Claude Code에 DuckDB MCP 서버 등록 ($MCP_NAME)"
claude mcp remove "$MCP_NAME" -s local >/dev/null 2>&1 || true
claude mcp add "$MCP_NAME" --scope local -- uvx mcp-server-motherduck --db-path "$ROOT/$DB"

cat <<EOF

준비가 끝났습니다.
  1. 이 폴더에서 Claude Code를 실행하세요:  claude
  2. /mcp 를 입력해 '$MCP_NAME' 이 connected 인지 확인하세요
  3. 첫 질문 예시: "잇고하우스 데이터에 어떤 테이블이 있는지 보여 줘"
EOF
