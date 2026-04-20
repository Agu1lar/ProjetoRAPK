# Install git hooks for this repository (Windows PowerShell)
# Run this from repo root: .\install-githooks.ps1
# This will set core.hooksPath to .githooks and create the folder if needed.
if (-not (Test-Path -Path .git)) {
  Write-Error "This script must be run from the repository root (where .git exists)."
  exit 1
}
# Create .githooks directory if it doesn't exist and move the hook there
if (-not (Test-Path -Path .githooks)) { New-Item -ItemType Directory -Path .githooks | Out-Null }
if (Test-Path -Path .\githooks-pre-commit.sh) {
  Copy-Item -Path .\githooks-pre-commit.sh -Destination .\githooks\pre-commit -Force
}
git config core.hooksPath .githooks
Write-Output "core.hooksPath set to .githooks. Hook installed to .githooks/pre-commit."
