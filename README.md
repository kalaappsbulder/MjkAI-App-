# MjkAI App

Frontend repository for the MjkAI mobile application.

## Product direction

MjkAI will have one consistent assistant identity with two execution modes:

- **Local / Offline:** runs a compatible on-device model and local tools.
- **Cloud / Online:** connects to the MjkAI cloud backend hosted on Railway.

Both modes should use the same approved personality, conversation experience, and shared-data design. When a device is offline, cloud synchronization is unavailable until connectivity returns.

## Frontend approach

The planned mobile frontend is **Flutter**. Confirm the final framework and platform targets before implementation if the project direction changes.

## Screen-by-screen design process

We will design and approve each screen with the project owner before implementing it. No screen's visual design or behavior should be treated as final until approved.

Planned discussion order:

1. Splash screen
2. Sign-in / account access
3. Main assistant chat
4. Voice interaction
5. Local / Cloud mode selection
6. Navigation drawer and task views
7. Memory and conversation history
8. Model management
9. Settings and permissions

For each screen, agree on:
- Purpose and user flow
- Exact text and labels
- Layout and visual style
- Buttons and their actions
- Loading, empty, error, and permission states
- Offline behavior and accessibility

## Repository safety

- Keep large model-weight files out of ordinary Git commits. Store weights in suitable model/object storage and keep download metadata here.
- Never commit API keys, access tokens, passwords, signing keys, or other secrets.
- Keep the existing MjkAI backend in its own repository/service; this repository is for the app frontend.

## Current status

- Repository initialized with this project brief.
- UI design is **not yet approved**.
- Implementation will begin after screen-by-screen discussion and approval.
