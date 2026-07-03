# Codex 컨텍스트 보존 키트

긴 Codex 작업에서 컨텍스트 압축 이후에도 맥락을 잃지 않도록 돕는 공유용 설정 키트입니다.

## 핵심

`~/.codex/config.toml`에 아래 두 설정을 추가합니다.

```toml
model_context_window = 250000
model_auto_compact_token_limit = 200000
```

그리고 `~/.codex/AGENTS.md`에 컨텍스트 보존 규칙을 추가합니다.

- 긴 작업은 중간중간 체크포인트를 남깁니다.
- Ruflo가 있으면 재사용 가능한 결정, 명령, 결과, 주의점을 Ruflo 메모리에 저장합니다.
- Ruflo가 없으면 대화 체크포인트, `SESSION_CHECKPOINT.md`, Git 커밋, PR 설명으로 같은 정보를 남깁니다.
- 압축 또는 재개 후에는 최신 사용자 요청과 현재 목표를 먼저 대조합니다.
- 완료 전에는 실제 파일, 명령 결과, 테스트 결과를 기준으로 확인합니다.

## Windows 빠른 적용

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\install.ps1 -ApplyConfig -InstallAgents -RegisterRuflo -RegisterRepomix
.\scripts\doctor.ps1
```

## macOS/Linux 빠른 적용

```bash
chmod +x scripts/install.sh scripts/doctor.sh
./scripts/install.sh --apply-config --install-agents --register-ruflo --register-repomix
./scripts/doctor.sh
```

## 주의

이 설정은 실제 모델/계정/런타임의 최대 컨텍스트 한계를 우회하지 않습니다. 또한 자동으로 pre-compact 훅을 실행하는 장치도 아닙니다.

역할은 두 가지입니다.

- 자동 압축 전에 여유를 더 확보합니다.
- AGENTS 규칙과 Ruflo 메모리로 압축 후 이어가기 품질을 높입니다.
- Ruflo가 없는 환경에서는 명시적인 체크포인트 파일과 Git 기록으로 대체합니다.

Ruflo memory는 이 키트의 기본 권장 경로입니다. 단, 이 repo는 Ruflo 코드를 포함하거나 재배포하지 않고 `npx`/`npm` 설치 명령으로 연결합니다. Ruflo memory는 사용할 작업공간에서 `npx -y ruflo@latest memory init`로 초기화한 뒤 doctor smoke test를 돌리는 방식이 안전합니다. 관련 고지는 `THIRD_PARTY_NOTICES.md`에 정리되어 있습니다.

개인 `~/.codex/config.toml`, `auth.json`, 토큰, MCP 인증값, 세션 로그는 절대 그대로 공개 repo에 올리지 마십시오.

자세한 fallback 흐름은 `docs/FALLBACK.md`를 보십시오.
