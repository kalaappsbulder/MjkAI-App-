# MJKAI App

Flutter frontend source for the MJKAI personal AI assistant.

## Product direction

MJKAI has one consistent assistant identity across two execution modes:

- **Local / Offline:** a compatible on-device model and local tools.
- **Cloud / Online:** the MJKAI cloud backend hosted separately on Railway.

Both modes are intended to share the same personality, project context, conversation experience and account data. Offline devices synchronize when connectivity returns.

## Frontend status — Step 1

The current source includes these screens:

- Splash and welcome / account entry
- Main assistant chat and navigation drawer
- Projects list, project workspace chat, details, tasks and files tabs
- Local AI, Cloud AI, AI Models and Memory
- Tasks & Automation
- Plugins
- Profile and Settings
- Notifications preferences and compact auto-dismissing in-app notification component
- Privacy & Security, Sync & Devices, Storage & Data
- About MJKAI and Help & Support
- Live Camera preview

The Projects entry is available from the chat drawer. Project creation, rename and delete, and project-local chat are currently frontend-local prototype behavior; they are not persisted to the backend yet.

The compact in-app notification is a reusable UI component. The Notifications screen includes a preview action. Android system notifications and real event delivery still require native notification setup and backend/event wiring.

## Important integration boundary

Step 1 covers frontend screens, layout and navigation. The following are not yet production-connected:

- Authentication and account sessions
- Persistent project/chat/task storage
- Cloud API calls, model orchestration and failover
- On-device model runtime and model downloads
- Microphone, speech recognition and voice activity detection
- Provider OAuth / plugin authorization
- Native Android push/local notifications
- Device sync, biometric security and file pickers

Do not treat frontend prototype controls as completed backend functionality.

## Build setup

This repository currently contains Flutter Dart source files only. A Flutter project manifest (pubspec.yaml) and native platform folders are not present yet, so an APK build or device test cannot be run from this repository state. Add/restore the Flutter project scaffolding before running flutter pub get, flutter analyze or an Android build.

## Model storage and secrets

- Keep large model weights out of ordinary Git commits. Use suitable model/object storage or Git LFS where licensing permits.
- Never commit API keys, access tokens, passwords or signing keys.
- Keep the backend in its separate repository/service.


## Step 2 — Backend connection

The app now initializes Supabase with the project's publishable key (never the service-role key) and routes signed-in sessions through an authentication gate.

Connected frontend flows:
- Email/password sign-in, account creation and password reset via Supabase Auth.
- Projects list, create, rename and delete using the RLS-protected `projects` table.
- Project chat messages saved in the RLS-protected `project_messages` table.
- Memory records loaded, saved, pinned and deleted in the private `memories` table.
- Main chat submits tasks to the authenticated Railway worker API.
- Tasks & Automation reads jobs from the worker API and can enqueue a new task.
- Project task tab reads jobs associated with that project.

Configuration:
- Supabase project URL and publishable key are public client configuration. Never put a Supabase service-role key in this app.
- Railway API base URL is configured in `lib/services/backend_api.dart`.
- Google OAuth still needs provider enablement and redirect configuration in Supabase.
- Project chat persistence is connected; AI replies in that project conversation are a Step 3 integration.
- Memory CRUD is connected; automatic memory extraction/summarization is not enabled yet.
- Native Android notification delivery, voice, local model runtime and file uploads remain unconnected.

## Build and verification limits

A Flutter package manifest and static-analysis workflow have been added. The repository still needs the native Android/iOS runner folders generated/restored before producing an APK. No device build or runtime test has been claimed from this source-only workspace.
