# RPM Avatar Server

Small Node.js server that acts as a safe proxy for calling the Ready Player Me (RPM) Pipeline API and extracting the exported `.glb` URL.

Why use this?
- Keeps RPM API keys out of your mobile app (server holds the key)
- Handles RPM-specific behavior (auth errors, response parsing) and returns a simple `{ glbUrl }` to clients

Quick start

1. Copy `.env.example` to `.env` and set `RPM_API_KEY` (if your RPM pipeline requires it):

   ```bash
   cp .env.example .env
   # edit .env and set RPM_API_KEY
   ```

2. Install and run:

   ```bash
   npm install
   npm start
   ```

3. Call the endpoint from the app (POST `/generate-avatar` with the same AvatarParams JSON). Response will be `{ glbUrl: "https://.../avatar.glb" }`.

Client integration

From the Flutter side you can point avatar generation to this proxy by either
passing a `proxyUrl` to `AvatarService.generateAvatar(...)` or by setting the
static configuration at app startup:

```dart
// e.g. in `main()`
import 'package:flutter_application_1/services/avatar_service.dart';

void main() {
   AvatarService.proxyUrl = 'http://localhost:3000';
   runApp(MyApp());
}
```

If you want to run the optional integration test locally, start the server and
set the environment variable `RUN_RPM_PROXY_INTEGRATION=1` when running tests.

Smoke test scripts

There are convenience scripts under `scripts/` to run an end-to-end smoke test
locally. They will start the server, wait for a health check on `/`, run the
integration test, and then stop the server.

Windows (PowerShell):

```powershell
.\scripts\smoke_test.ps1 -Port 3000
```

Unix/macOS:

```bash
./scripts/smoke_test.sh 3000
```

These scripts assume `npm` and `flutter` are on your PATH and will set
`RUN_RPM_PROXY_INTEGRATION=1` while running the integration test.

Running full integration test (emulator/device)

The integration test will exercise the full profile flow and verify the
avatar model is saved. It requires a working device/emulator for the
Flutter integration test environment to launch the app. Use the convenience
scripts to start the server and run the test:

PowerShell (Windows):

```powershell
.\scripts\run_integration.ps1 -Port 3000
```

Unix/macOS:

```bash
./scripts/run_integration.sh 3000
```

Note: If you run the test on an Android emulator, the test sets the proxy
host to `10.0.2.2` (emulator host) so it can reach the server running on
the host machine.


Tests

```bash
npm test
```

Security

- Keep `RPM_API_KEY` private and never commit it to source control.
- In production, run this server behind HTTPS and restrict usage (auth/ACL) as appropriate.
