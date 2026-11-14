#!/usr/bin/env bash
# 이 저장소의 .claude/skills/ 에 있는 영상 편집 스킬을 내 컴퓨터의 ~/.claude/skills/ 로 설치합니다.
# 다시 실행해도 안전합니다(기존 설치를 덮어써서 최신 사본으로 맞춥니다).
#
# 사용법:
#   bash scripts/install-video-skills.sh                 # 전부 설치
#   bash scripts/install-video-skills.sh --no-openmontage # OpenMontage(약 165MB) 제외
#   bash scripts/install-video-skills.sh --deps           # 각 스킬의 의존성 설치 스크립트까지 실행
set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$HERE/.claude/skills"
DEST="$HOME/.claude/skills"
TOOLS="$HOME/video-tools"
WITH_OM=1; WITH_DEPS=0
for a in "$@"; do
  case "$a" in
    --no-openmontage) WITH_OM=0;;
    --deps) WITH_DEPS=1;;
    -h|--help) sed -n '2,9p' "$0"; exit 0;;
    *) echo "알 수 없는 옵션: $a"; exit 1;;
  esac
done

say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
mkdir -p "$DEST"

for s in ghost-editor ffmpeg-skill shorts; do
  say "$s → $DEST/$s"
  # 사용자가 넣은 키(.env)와 다운로드한 라이브러리는 보존
  if [ -f "$DEST/$s/.env" ]; then cp "$DEST/$s/.env" "/tmp/.$s.env.bak"; fi
  mkdir -p "$DEST/$s"
  cp -R "$SRC/$s/." "$DEST/$s/"
  if [ -f "/tmp/.$s.env.bak" ]; then mv "/tmp/.$s.env.bak" "$DEST/$s/.env"; fi
done

if [ $WITH_OM = 1 ]; then
  say "OpenMontage → $TOOLS/OpenMontage"
  mkdir -p "$TOOLS"
  if [ -d "$TOOLS/OpenMontage/.git" ]; then
    git -C "$TOOLS/OpenMontage" pull -q --ff-only
  else
    git clone -q --depth 1 https://github.com/OpenMontageInc/OpenMontage.git "$TOOLS/OpenMontage"
  fi
  echo "   OpenMontage는 그 폴더 안에서 claude 를 실행해야 스킬 49개가 로드됩니다: cd $TOOLS/OpenMontage && claude"
fi

if [ $WITH_DEPS = 1 ]; then
  say "의존성 점검/설치"
  command -v ffmpeg >/dev/null || echo "   ffmpeg 없음 → macOS: brew install ffmpeg-full  (자막/drawtext 필터 포함 빌드 권장)"
  python3 "$DEST/ffmpeg-skill/scripts/_contract.py" doctor || true
  bash "$DEST/ghost-editor/scripts/doctor.sh" || true
  python3 "$DEST/ghost-editor/scripts/library_restore.py" || echo "   효과음/음악 다운로드 실패: 나중에 다시 실행하세요"
  (cd "$DEST/shorts" && bash setup.sh) || echo "   shorts setup.sh 실패: 로그를 확인하세요"
  (cd "$DEST/shorts/remotion" && npm install --silent) || true
fi

say "완료. Claude Code를 새로 시작하면 스킬이 보입니다."
cat <<'EOF'
   - "~/Downloads/원본.mov 릴스로 편집해줘"         → ghost-editor
   - "이 릴스 구조 분석해줘: 레퍼런스.mp4"           → ghost-editor (레퍼런스 스타일 복제)
   - "쉬는 구간 자르고 자막 넣고 세로로"              → ffmpeg-skill
   - "/shorts ~/Videos/긴영상.mp4"                   → shorts (claude-shorts)
   - Higgsfield 모션 그래픽은 별도 MCP 연결이 필요합니다(.claude/skills/README.md 참고).
EOF
