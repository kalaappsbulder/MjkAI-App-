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
