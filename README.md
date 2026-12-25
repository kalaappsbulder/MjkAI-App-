# MJKAI App

Flutter frontend for the MJKAI personal AI assistant.

## Product identity

- Assistant and application-facing model identity: **MjkAI-1**
- Creator and developer: **Ameer Hassan Khan**
- Cloud inference: MjkAI-1 private inference service through the authenticated Railway backend.
- Local/offline inference: not yet connected to the Flutter app.

## Connected application flows

- Supabase email/password sign-in, account creation and password reset.
- Main chat through the authenticated backend API.
- Projects list, create, rename, delete, project messages and task status.
- Memory list, create, update, pin and delete.
- Tasks & Automation and job polling.
- Notifications feed and read status.
- Profile identity from the signed-in account.
- Speech input using the device/browser speech-recognition service.
- Spoken replies using the device/browser text-to-speech service.

## Voice behavior

The chat microphone records speech, places recognized words into the composer and sends the final transcript. When voice input is used, the assistant reply is read aloud automatically. Individual assistant messages also have a Play voice action.

Speech recognition can use the device language or a language selected from the speech locales installed on the device. Text-to-speech selects a locale from the response script and prefers an installed matching system voice. The generated Android CI build includes microphone and audio permissions. Voice availability, naturalness, language coverage and microphone permissions depend on the operating system/browser and its installed speech services; the app does not bundle a cloned human voice or a cloud voice provider.

## Remaining integration boundaries

These controls/features still require further integration and must not be mistaken for completed production functionality:

- Provider OAuth and external plugin authorization.
- On-device model runtime and model downloads.
- Android push notifications.
- Cross-device sync and remote device actions.
- Biometric security and account-wide privacy preference persistence.
- Full file storage, backup, upload and export workflows.
- Signed-in physical-device voice verification and platform permission testing.

## Configuration and security

- Supabase URL and publishable key are public client configuration. Never place a service-role key in this app.
- Railway API base URL is configured in `lib/services/backend_api.dart`.
- Google OAuth still needs provider enablement and redirect configuration in Supabase.
- Keep secrets and signing keys out of source control.

## Build and verification

The repository includes `pubspec.yaml`, Flutter source, web assets and CI workflows. CI generates the Android runner scaffold for APK builds; native Android/iOS folders are not currently committed. CI analysis/build checks do not replace microphone permission and voice tests on a physical device.
