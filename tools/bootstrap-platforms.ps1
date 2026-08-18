$ErrorActionPreference = "Stop"
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw "Flutter is not in PATH. Install/use your Flutter SDK first."
}
Write-Host "Generating missing Android/iOS platform folders without changing WhileAway lib/ source..."
flutter create --platforms=android,ios --project-name whileaway .
flutter pub get
Write-Host "Platform folders ready. Now configure Android/iOS permissions and optional Firebase files described in PLATFORM-SETUP.md."
