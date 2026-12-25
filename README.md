# Next Page

Hands-free PDF page-turner for iPad. Built for pianists whose hands stay on the keys:
pucker to turn forward, turn your head left/right to turn back/forward.

- **Platform:** iPad only (iPadOS 18+), SwiftUI + PDFKit + ARKit face tracking.
- **First target:** iPad Pro with Face ID (TrueDepth). Other devices degrade to manual browsing.
- **Gestures:** pucker (`mouthPucker`) → next page; head yaw left → previous, right → next.
  Shared cooldown prevents double turns. Stepless threshold sliders for on-device calibration.
- **Dependencies:** none beyond Apple system frameworks.

## Build

1. Install the latest stable Xcode (27.x) from the Mac App Store.
2. Open `NextPage.xcodeproj`, sign with your Apple ID (Automatically manage signing).
3. Run on an iPad Pro with Face ID. ARKit face tracking is unavailable in the Simulator,
   so the Simulator uses a simulated face-signal source for automated tests.

## Spec

The full MVP specification lives in the author's Obsidian vault:
`NextPage/specs/001-努嘴翻页-MVP.md` (problem, user stories, implementation & testing
decisions, design system, on-device acceptance checklist).

## Status

MVP in development. Roadmap: ARKit (phase 1) → Vision + Core AI (phase 2) → AirPods (phase 3).