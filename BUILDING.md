Build and obfuscation instructions

This project includes helper scripts to produce obfuscated Flutter release APKs and to configure Android build-time obfuscation.

1) Dart obfuscation (recommended)
- This obfuscates Dart identifiers and reduces reverse engineering risk.
- Run (Windows PowerShell):
  .\scripts\build_release.ps1
- Run (Unix):
  ./scripts/build_release.sh
- The script runs:
  flutter build apk --release --obfuscate --split-debug-info=build/symbols
- Keep the build/symbols directory secure: it maps obfuscated names back to source for stack traces.

2) Java/Kotlin obfuscation (R8/ProGuard)
- The android app build.gradle.kts is configured with isMinifyEnabled=true and shrinkResources=true.
- proguard-rules.pro is provided at android/app/proguard-rules.pro. Review and add keep rules for any reflection-based libs.

3) Signing
- To sign with your release keystore automatically during Gradle build, set these environment variables:
  RELEASE_KEYSTORE_PATH   - path to your keystore file (absolute or relative to repo root)
  RELEASE_KEYSTORE_PASSWORD
  RELEASE_KEY_ALIAS
  RELEASE_KEY_PASSWORD
- If not provided, the build will fall back to debug signing to avoid breaking developer builds.

4) Notes and cautions
- Obfuscation and stripping make reverse engineering harder but not impossible. For high-value targets consider commercial solutions (DexGuard) or native code protections.
- Test the release build on a device before wide deployment. Keep a backup of non-obfuscated build if needed.
