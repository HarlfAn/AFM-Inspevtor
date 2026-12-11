# AFM Inspector

A small iPad/iPhone app that reads the on-device Apple Foundation Model variant using Apple's `FoundationModels` framework.

## Build

1. Create a GitHub repository and upload these files.
2. Run **Actions → Build AFM Inspector IPA** (or push to `main`).
3. Open the completed workflow run and download the `AFMInspector-IPA` artifact.
4. Extract `AFMInspector.ipa` from the downloaded artifact.
5. Import the IPA into LiveContainer.

## Notes

- The app reads `SystemLanguageModel.default.variant` on iOS/iPadOS 27 or later.
- It reports `AFM 3 Core` or `AFM 3 Core Advanced` as returned by the OS.
- This is an unsigned build. LiveContainer must be able to sign/load it in its guest-app environment.
- LiveContainer documents limitations around special entitlements and app extensions. This app does not request Private Cloud Compute access or use app extensions.
- The GitHub runner must have an Xcode version with the iOS 27 SDK. If the runner image does not yet provide it, the workflow will fail at compile time; choose a runner/Xcode image that includes that SDK.
