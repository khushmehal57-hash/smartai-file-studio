# SmartAI File Studio

A Flutter starter project for an Android/iOS file resizing and compression app.

## Current starter features
- Clean Material 3 mobile interface
- Website preset library covering SSC, RRB, UPSC, government recruitment, Parivahan Sewa, e-Sewa, identity/certificate portals, passport/visa, education, scholarships and social media
- Image selection and initial image compression workflow
- Image quality and common resolution choices
- Output sharing
- Website presets deliberately avoid invented upload limits; each portal's rules must be verified against its current official instructions

## Important current limitations
This is an MVP starter, not the complete promised product:
- Image compression is the first working processing path.
- The target KB/MB selector is currently a reference control; exact target-size iteration is not implemented yet.
- PDF, MP4/video, MP3/audio, arbitrary file compression, custom website URL lookup, live official requirement verification, and saved user presets are planned work.
- iOS builds require Apple signing and a supported distribution route. An Android APK cannot be installed on iOS.
- Do not upload private identity documents to an untrusted server. This starter performs image processing locally.

## Run locally
Install Flutter SDK, then:
```bash
flutter pub get
flutter run
```

## GitHub Actions
The included Android workflow generates the native Android/iOS project folders on the cloud runner, builds an APK on GitHub Actions and uploads it as a workflow artifact. A tagged release can also publish the APK to GitHub Releases.

## Before public release
1. Test image processing on real Android devices.
2. Implement exact target-size iteration and dimension lock/crop options.
3. Add PDF, video and audio engines with platform testing.
4. Add official-source URLs, verification dates and a process to update each portal preset.
5. Add privacy policy, app icon, package ID and release signing.
6. Configure Apple signing and TestFlight/App Store distribution for iOS.
