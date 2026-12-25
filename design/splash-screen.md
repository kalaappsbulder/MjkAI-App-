# MjkAI Splash Screen — Black Drop

## Approved direction
A minimal, cinematic splash screen on a pure black background. The supplied MjkAI mark drops from the top, makes one gentle bounce, settles, and receives a restrained cyan glow. The wordmark and tagline fade in afterward.

## Visual system
- Background: `#000000` (pure black)
- Logo accent/glow: `#00D9FF` (electric cyan, used sparingly)
- Main wordmark: `#F4F7FF`
- Supporting text: muted white/grey
- No rings, dashboards, particles, loading bars, or extra sci-fi decoration.

## Timeline (target 4.5 seconds)
| Time | Motion |
|---|---|
| 0.0–0.65s | Pure black; no distracting elements |
| 0.65–1.90s | Logo drops from above the viewport and settles with a subtle bounce |
| 1.90–2.20s | Small cyan glow blooms around the logo |
| 2.20–3.10s | “MJ KAI” fades in |
| 2.60–3.50s | “YOUR PERSONAL AI” fades in |
| 4.50s | Parent app receives `onFinished` and opens the next screen |

The animation should never hold the user on a splash screen if the app is already ready. The parent app may shorten the wait when initialization completes.

## Implementation
- Flutter widget: `lib/splash_screen.dart`
- Widget name: `MjkAiSplashScreen`
- Navigation remains with the parent app via `onFinished`.
- Add the original logo at `assets/images/mjkai-logo.png` and register it under Flutter assets in `pubspec.yaml`.
- Until the original image asset is added, the widget displays an “MK” fallback mark.
- Sound is intentionally omitted by default; any impact sound should be optional and muted unless the user enables it.

## Acceptance checklist
- [ ] Original supplied MjkAI logo asset added.
- [ ] Tested on a small Android phone and a larger phone.
- [ ] Checked reduced-motion/accessibility behavior.
- [ ] Parent app routes only after its initialization is ready.
- [ ] No credentials, API keys, or model weights in this repository.
