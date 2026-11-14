# 영상 편집용 Claude 스킬 모음

@업노마드 쇼츠 「영상 편집 2시간 → 15분으로 줄여줄 클로드 AI 스킬」에서 소개한 스킬 5개를 정리했습니다.

| # | 스킬 | 하는 일 | 출처 | 이 저장소에 포함 |
|---|------|---------|------|------------------|
| 1 | **ghost-editor** | 얼굴 나오는 원본 영상을 넣으면 문장마다 가장 좋은 테이크만 남기고 컷·자막·B롤을 붙여 릴스로 완성합니다. 레퍼런스 릴스의 훅·컷 속도·장면 구성·자막 스타일을 분석해서 같은 구조로 편집할 수도 있습니다. | [kurbaitaev/ghost-editor](https://github.com/kurbaitaev/ghost-editor) (MIT, `ce17272`) | ✅ `ghost-editor/` (데모 영상 `docs/media` 제외) |
| 2 | **OpenMontage** | 오픈소스 에이전트형 영상 제작 시스템입니다. 영상 생성, TTS, 음악, Remotion, Manim 등 스킬 49개가 들어 있습니다. | [OpenMontageInc/OpenMontage](https://github.com/OpenMontageInc/OpenMontage) (AGPL-3.0) | ❌ 약 165MB이고 프로젝트 폴더 안에서 실행해야 해서, 설치 스크립트가 `~/video-tools/OpenMontage`에 클론합니다 |
| 3 | **ffmpeg-skill** | 로컬 FFmpeg 도구 42개로 무음 구간 자르기, 자막 넣기, 가로→세로 변환, 음량 맞추기, 플랫폼별 내보내기를 합니다. | [kajisho5/ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) (MIT, `c74097e`) | ✅ `ffmpeg-skill/` |
| 4 | **Editorial Motion Graphics** | 에디토리얼 스타일 모션 그래픽 설명 영상을 만듭니다. | [higgsfield.ai/skills/editorial-motion-graphics](https://higgsfield.ai/skills/editorial-motion-graphics) | ❌ 호스팅형 스킬이라 Higgsfield 계정과 MCP 연결이 필요합니다(아래 참고) |
| 5 | **claude-shorts** (`/shorts`) | 긴 영상을 받아 Whisper로 전사하고, 바이럴 구간을 골라 Remotion 애니메이션 자막과 함께 세로 쇼츠로 렌더링합니다. | [AgriciDaniel/claude-shorts](https://github.com/AgriciDaniel/claude-shorts) (MIT, `a369fad`) | ✅ `shorts/` |

## 설치 (내 Mac에서)

이 스킬들은 경로가 `~/.claude/skills/<이름>`으로 고정되어 있어서 홈 폴더에 설치해야 제대로 동작합니다.

```bash
git clone <이 저장소> && cd jubilant-journey
bash scripts/install-video-skills.sh --deps   # 스킬 복사 + ffmpeg/whisper/효과음 등 의존성
```

- 필요한 것: Apple silicon Mac(ghost-editor 기준), Homebrew, Python 3.10 이상, Node 22 이상, 디스크 약 4GB
- **Gemini API 키**(무료, 권장): ghost-editor의 B롤 검사와 레퍼런스 분석에 쓰입니다. 발급은 https://aistudio.google.com/apikey 에서 하고, 받은 키는 `echo 'GEMINI_API_KEY=키' >> ~/.claude/skills/ghost-editor/.env`로 저장합니다.
- 키가 들어 있는 `.env` 파일은 git에 올리지 마세요(이미 `.gitignore`에 포함되어 있습니다).

### Higgsfield 모션 스킬

1. higgsfield.ai에 가입합니다.
2. 스킬 페이지의 "Requires Higgsfield MCP setup" 안내를 따라 Claude에 MCP를 연결합니다.
3. 스킬 페이지에서 **Try in Claude**를 누릅니다.

## 사용 예시

```text
~/영상/원본.mov 릴스로 편집해줘          # ghost-editor
이 릴스 구조 분석해줘 ~/레퍼런스.mp4      # ghost-editor
쉬는 구간 자르고 자막 넣고 세로로         # ffmpeg-skill
/shorts ~/Videos/podcast.mp4             # claude-shorts
```

## 업데이트

각 스킬은 위 표에 적힌 커밋 기준 사본입니다. 최신 버전이 필요하면 원본 저장소에서 받아 해당 폴더를 덮어쓰세요.
