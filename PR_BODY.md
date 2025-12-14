Title: Add Ready Player Me proxy, automatic avatar generation, integration tests, and CI

Summary:
This change implements automatic 3D avatar generation using the Ready Player Me
pipeline with a server-side proxy, deterministic fallbacks, and a user-editable
avatar editor flow. It adds unit and integration tests, local smoke scripts, and
a GitHub Actions CI workflow that runs server tests, starts the proxy, boots an
Android emulator, and runs the Flutter integration test. Caching and artifact
uploads are included to speed up and improve CI diagnostics.

Key changes:
- server/: Express proxy (/generate-avatar), tests, and README
- lib/services/avatar_service.dart: proxyUrl support, proxy response handling, and test hook
- integration_test/: full app integration test (deterministic stub)
- scripts/: smoke and integration run scripts
- .github/workflows/ci.yaml: CI workflow with caching and artifact upload

How to run locally (shortcut):
1. Start server: npm start --prefix server
2. Run unit tests: flutter test
3. Run integration test (requires emulator/device): RUN_RPM_PROXY_INTEGRATION=1 flutter test integration_test/app_test.dart -d emulator-5554

Notes:
- CI will run when you push the branch to GitHub or open a PR. If you want me
  to create the branch and open the PR for you, confirm and I will initialize
  git in this workspace and use the GitHub CLI if available.
