# CI/CD Setup Guide - Bilalli Spare Part Manager

This guide explains how to set up the automated Android build pipeline using GitHub Actions.

## Table of Contents

1. [Overview](#overview)
2. [Security Statement](#security-statement)
3. [Prerequisites](#prerequisites)
4. [Step 1: Generate Keystore](#step-1-generate-keystore)
5. [Step 2: Add GitHub Secrets](#step-2-add-github-secrets)
6. [Step 3: Trigger the Workflow](#step-3-trigger-the-workflow)
7. [Workflow Features](#workflow-features)
8. [Troubleshooting](#troubleshooting)

---

## Overview

This project includes:

- **GitHub Actions Workflow** (`.github/workflows/android-build.yml`) - Automatically builds signed APK and AAB on every push
- **Keystore Generation Script** (`scripts/generate-keystore.ps1` / `scripts/generate-keystore.sh`) - Creates a JKS keystore for signing
- **ProGuard Rules** (`android/app/proguard-rules.pro`) - Handles Play Core class warnings

---

## Security Statement

### What the Keystore Script Does:

✅ Prompts you for company details (6 required fields)  
✅ Generates a JKS keystore using only your inputs  
✅ Outputs base64-encoded keystore for GitHub Secrets  
✅ Provides clear instructions for setup  

### What the Keystore Script Does NOT Do:

❌ Does NOT read system information (hostname, username, etc.)  
❌ Does NOT read user data or personal files  
❌ Does NOT access IP addresses or location data  
❌ Does NOT auto-fill any values  
❌ Does NOT send data anywhere  
❌ Does NOT store passwords in files (except temporarily for base64 export if you choose)  

### GitHub Actions Workflow Security:

- Keystore is stored as base64 in GitHub Secrets (encrypted)
- Keystore is decoded at runtime and deleted after build
- Secrets are masked in logs and never printed
- Build artifacts are uploaded securely

---

## Prerequisites

Before starting, ensure you have:

1. **Java JDK 17+** installed (for `keytool` command)
   - Download from: https://adoptium.net/
   - Verify: `keytool -help` should work

2. **A GitHub repository** for your project

3. **Repository admin access** (to add secrets)

---

## Step 1: Generate Keystore

### On Windows (PowerShell):

```powershell
cd scripts
.\generate-keystore.ps1
```

### On macOS/Linux (Bash):

```bash
cd scripts
chmod +x generate-keystore.sh
./generate-keystore.sh
```

### The script will prompt for:

| # | Field | Example |
|---|-------|---------|
| 1 | Company/Organization Name | Bilalli Spare Parts LLC |
| 2 | Organizational Unit | Mobile Development |
| 3 | City/Locality | Prishtina |
| 4 | State/Province | Kosovo |
| 5 | Country Code (2 letters) | XK |
| 6 | Contact Email | dev@bilallisparepart.com |
| 7 | Key Alias | bilalli-release-key |
| 8 | Keystore Password | (your secure password) |
| 9 | Key Password | (your secure password) |

### Output:

The script will display:
- The base64-encoded keystore (copy this for GitHub)
- Instructions for adding secrets

---

## Step 2: Add GitHub Secrets

1. Go to your GitHub repository
2. Navigate to **Settings** → **Secrets and variables** → **Actions**
3. Click **"New repository secret"** for each:

| Secret Name | Value |
|-------------|-------|
| `BILALLI_KEYSTORE_BASE64` | The entire base64 string from the script output |
| `BILALLI_KEYSTORE_PASSWORD` | The keystore password you entered |
| `BILALLI_KEY_ALIAS` | The key alias you entered (e.g., `bilalli-release-key`) |
| `BILALLI_KEY_PASSWORD` | The key password you entered |

> ⚠️ **Important**: Copy the ENTIRE base64 string - it may be very long!

---

## Step 3: Trigger the Workflow

The workflow runs automatically on:

- Push to `main`, `master`, `develop`, or `release/**` branches
- Pull requests to `main` or `master`
- Manual trigger from GitHub Actions UI

### Manual Trigger:

1. Go to **Actions** tab in your repository
2. Select **"Android Release Build"** workflow
3. Click **"Run workflow"**
4. Select branch and click **"Run workflow"**

### After Build:

1. Go to the completed workflow run
2. Scroll to **Artifacts** section
3. Download:
   - `bilalli-spare-part-manager-apk-vX.X.X` - Signed APK
   - `bilalli-spare-part-manager-aab-vX.X.X` - Signed AAB (for Play Store)

---

## Workflow Features

### Build Configuration:

| Setting | Value |
|---------|-------|
| Flutter Version | 3.32.3 (stable) |
| Java Version | 17 (Temurin) |
| Build Mode | Release |
| Signing | Production keystore |
| Code Shrinking | Enabled (R8) |
| Resource Shrinking | Enabled |

### Security Features:

- ✅ Keystore decoded from base64 at runtime
- ✅ Keystore deleted after build completes
- ✅ Secrets never printed to logs
- ✅ Build fails if signing not configured
- ✅ Concurrent builds are cancelled

### Artifacts:

- APK: Ready for direct installation or distribution
- AAB: Ready for Google Play Store upload
- Retention: 30 days

---

## Troubleshooting

### "Keystore file not found"

**Cause**: `BILALLI_KEYSTORE_BASE64` secret is missing or invalid

**Solution**: 
1. Re-run the keystore generation script
2. Ensure you copied the ENTIRE base64 string
3. Re-add the secret to GitHub

### "Failed to decode keystore"

**Cause**: Base64 string is corrupted or truncated

**Solution**:
1. Generate a new keystore
2. Copy the base64 string carefully (no extra spaces/newlines)

### "Wrong key alias"

**Cause**: `BILALLI_KEY_ALIAS` doesn't match the alias in the keystore

**Solution**: Use the exact alias you entered during keystore generation

### "Build fails with Play Core errors"

**Cause**: R8 can't find Play Core classes

**Solution**: The `proguard-rules.pro` file should handle this. If not:
1. Check that `proguard-rules.pro` exists in `android/app/`
2. Verify `build.gradle.kts` references it

### "APK is debug signed"

**Cause**: `key.properties` file is missing or invalid

**Solution**: 
1. Ensure all 4 secrets are added to GitHub
2. Check the workflow logs for errors in "Create key.properties" step

---

## File Structure

```
project/
├── .github/
│   └── workflows/
│       └── android-build.yml    # GitHub Actions workflow
├── android/
│   └── app/
│       ├── build.gradle.kts     # Updated with signing config
│       └── proguard-rules.pro   # Play Core -dontwarn rules
├── scripts/
│   ├── generate-keystore.ps1    # Windows keystore generator
│   └── generate-keystore.sh     # macOS/Linux keystore generator
└── CI_SETUP_README.md           # This file
```

---

## Local Development

For local release builds (optional):

1. Create `android/key.properties`:
   ```properties
   storePassword=your_keystore_password
   keyPassword=your_key_password
   keyAlias=bilalli-release-key
   storeFile=bilalli-release-key.jks
   ```

2. Copy your keystore to `android/app/bilalli-release-key.jks`

3. Build:
   ```bash
   flutter build apk --release
   flutter build appbundle --release
   ```

> ⚠️ **Never commit** `key.properties` or `*.jks` files to Git!

---

## Support

If you encounter issues:

1. Check the workflow logs in GitHub Actions
2. Verify all secrets are correctly set
3. Ensure keystore was generated successfully
4. Review this README for troubleshooting tips

---

*Last updated: 2026-01-27*
