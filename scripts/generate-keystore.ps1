# ==============================================================================
# BILALLI KEYSTORE GENERATION SCRIPT (PowerShell)
# ==============================================================================
# This script generates a JKS keystore for signing Android release builds.
# It prompts for company information ONLY and does NOT collect any system,
# user, IP, or location data. All inputs are provided manually by the user.
#
# USAGE: .\generate-keystore.ps1
#
# REQUIREMENTS:
#   - Java JDK installed (keytool command available)
#   - PowerShell 5.0 or later
#
# OUTPUT:
#   - bilalli-release-key.jks (keystore file)
#   - Console output with base64-encoded keystore and GitHub Secrets instructions
#
# SECURITY NOTES:
#   - This script does NOT read any system/user/IP/location data
#   - This script does NOT auto-fill any values
#   - All sensitive data is entered manually by the user
#   - The keystore file should be kept secure and NEVER committed to Git
# ==============================================================================

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host "       BILALLI SPARE PART MANAGER - KEYSTORE GENERATION SCRIPT              " -ForegroundColor Cyan
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "This script will generate a JKS keystore for signing Android release builds." -ForegroundColor Yellow
Write-Host ""
Write-Host "IMPORTANT SECURITY NOTES:" -ForegroundColor Red
Write-Host "  - This script does NOT collect any system, user, IP, or location data" -ForegroundColor Red
Write-Host "  - This script does NOT auto-fill any values" -ForegroundColor Red
Write-Host "  - All information is entered manually by you" -ForegroundColor Red
Write-Host "  - Keep your keystore and passwords secure - NEVER commit to Git" -ForegroundColor Red
Write-Host ""
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host ""

# ==============================================================================
# CHECK PREREQUISITES - AUTO-DETECT JAVA/KEYTOOL
# ==============================================================================
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

# Function to find keytool in common locations
function Find-Keytool {
    # First, check if keytool is in PATH
    $keytoolInPath = Get-Command keytool -ErrorAction SilentlyContinue
    if ($keytoolInPath) {
        return $keytoolInPath.Source
    }

    # Common keytool locations on Windows
    $commonPaths = @(
        # Android Studio bundled JDK (most common for Flutter developers)
        "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe",
        "C:\Program Files\Android\Android Studio\jre\bin\keytool.exe",
        # Standard Java installations
        "C:\Program Files\Java\*\bin\keytool.exe",
        "C:\Program Files (x86)\Java\*\bin\keytool.exe",
        # Eclipse Adoptium / Temurin
        "C:\Program Files\Eclipse Adoptium\*\bin\keytool.exe",
        "C:\Program Files\Eclipse Foundation\*\bin\keytool.exe",
        # Oracle JDK
        "C:\Program Files\Oracle\Java\*\bin\keytool.exe",
        # OpenJDK
        "C:\Program Files\OpenJDK\*\bin\keytool.exe",
        "C:\Program Files\Microsoft\jdk-*\bin\keytool.exe",
        # User-installed locations
        "$env:LOCALAPPDATA\Programs\Eclipse Adoptium\*\bin\keytool.exe",
        "$env:USERPROFILE\.jdks\*\bin\keytool.exe"
    )

    foreach ($pathPattern in $commonPaths) {
        $found = Get-Item -Path $pathPattern -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) {
            return $found.FullName
        }
    }

    # Check JAVA_HOME environment variable
    if ($env:JAVA_HOME) {
        $javaHomeKeytool = Join-Path $env:JAVA_HOME "bin\keytool.exe"
        if (Test-Path $javaHomeKeytool) {
            return $javaHomeKeytool
        }
    }

    return $null
}

# Find keytool
$keytoolPath = Find-Keytool

if (-not $keytoolPath) {
    Write-Host "[ERROR] keytool not found in PATH or common locations." -ForegroundColor Red
    Write-Host ""
    Write-Host "Please do one of the following:" -ForegroundColor Yellow
    Write-Host "  1. Install Java JDK from: https://adoptium.net/" -ForegroundColor Gray
    Write-Host "  2. Or add Java to your PATH environment variable" -ForegroundColor Gray
    Write-Host "  3. Or set JAVA_HOME environment variable" -ForegroundColor Gray
    Write-Host ""
    Write-Host "If you have Android Studio installed, Java should be at:" -ForegroundColor Yellow
    Write-Host "  C:\Program Files\Android\Android Studio\jbr\bin\" -ForegroundColor Gray
    exit 1
}

Write-Host "[OK] keytool found at: $keytoolPath" -ForegroundColor Green

Write-Host ""

# ==============================================================================
# COLLECT COMPANY INFORMATION (6 REQUIRED FIELDS)
# ==============================================================================
Write-Host "Please enter the following company/organization details:" -ForegroundColor Cyan
Write-Host "(These will be embedded in the certificate - enter exactly as you want them)" -ForegroundColor Gray
Write-Host ""

# 1. Company/Organization Name
do {
    $companyName = Read-Host "1. Company/Organization Name (e.g., Bilalli Spare Parts LLC)"
    if ([string]::IsNullOrWhiteSpace($companyName)) {
        Write-Host "   [ERROR] Company name cannot be empty. Please try again." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($companyName))

# 2. Organizational Unit
do {
    $orgUnit = Read-Host "2. Organizational Unit (e.g., Mobile Development, IT Department)"
    if ([string]::IsNullOrWhiteSpace($orgUnit)) {
        Write-Host "   [ERROR] Organizational unit cannot be empty. Please try again." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($orgUnit))

# 3. City/Locality
do {
    $city = Read-Host "3. City/Locality (e.g., Prishtina, New York)"
    if ([string]::IsNullOrWhiteSpace($city)) {
        Write-Host "   [ERROR] City cannot be empty. Please try again." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($city))

# 4. State/Province
do {
    $state = Read-Host "4. State/Province (e.g., Kosovo, California)"
    if ([string]::IsNullOrWhiteSpace($state)) {
        Write-Host "   [ERROR] State/Province cannot be empty. Please try again." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($state))

# 5. Country Code (2 letters)
do {
    $country = Read-Host "5. Country Code - 2 letters (e.g., XK, US, DE)"
    $country = $country.ToUpper()
    if ([string]::IsNullOrWhiteSpace($country) -or $country.Length -ne 2) {
        Write-Host "   [ERROR] Country code must be exactly 2 letters. Please try again." -ForegroundColor Red
        $country = ""
    }
} while ([string]::IsNullOrWhiteSpace($country))

# 6. Contact Email (for certificate)
do {
    $email = Read-Host "6. Contact Email (e.g., dev@bilallisparepart.com)"
    if ([string]::IsNullOrWhiteSpace($email) -or -not ($email -match "^[\w\.\-]+@[\w\.\-]+\.\w+$")) {
        Write-Host "   [ERROR] Please enter a valid email address. Please try again." -ForegroundColor Red
        $email = ""
    }
} while ([string]::IsNullOrWhiteSpace($email))

Write-Host ""

# ==============================================================================
# COLLECT KEYSTORE CREDENTIALS
# ==============================================================================
Write-Host "Now enter your keystore credentials:" -ForegroundColor Cyan
Write-Host "(Choose strong passwords - minimum 6 characters each)" -ForegroundColor Gray
Write-Host ""

# Key Alias
do {
    $keyAlias = Read-Host "7. Key Alias (e.g., bilalli-release-key, upload-key)"
    if ([string]::IsNullOrWhiteSpace($keyAlias)) {
        Write-Host "   [ERROR] Key alias cannot be empty. Please try again." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($keyAlias))

# Keystore Password
do {
    $keystorePassword = Read-Host "8. Keystore Password (min 6 characters)" -AsSecureString
    $keystorePasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($keystorePassword))
    if ($keystorePasswordPlain.Length -lt 6) {
        Write-Host "   [ERROR] Password must be at least 6 characters. Please try again." -ForegroundColor Red
        $keystorePasswordPlain = ""
    }
} while ([string]::IsNullOrWhiteSpace($keystorePasswordPlain))

# Key Password
do {
    $keyPassword = Read-Host "9. Key Password (min 6 characters, can be same as keystore password)" -AsSecureString
    $keyPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($keyPassword))
    if ($keyPasswordPlain.Length -lt 6) {
        Write-Host "   [ERROR] Password must be at least 6 characters. Please try again." -ForegroundColor Red
        $keyPasswordPlain = ""
    }
} while ([string]::IsNullOrWhiteSpace($keyPasswordPlain))

Write-Host ""

# ==============================================================================
# CONFIRM INFORMATION
# ==============================================================================
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host "                        REVIEW YOUR INFORMATION                              " -ForegroundColor Cyan
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Certificate Information:" -ForegroundColor Yellow
Write-Host "  1. Company Name:        $companyName"
Write-Host "  2. Organizational Unit: $orgUnit"
Write-Host "  3. City:                $city"
Write-Host "  4. State/Province:      $state"
Write-Host "  5. Country Code:        $country"
Write-Host "  6. Email:               $email"
Write-Host ""
Write-Host "Keystore Configuration:" -ForegroundColor Yellow
Write-Host "  7. Key Alias:           $keyAlias"
Write-Host "  8. Keystore Password:   ********"
Write-Host "  9. Key Password:        ********"
Write-Host ""

$confirm = Read-Host "Is this information correct? (yes/no)"
if ($confirm.ToLower() -ne "yes" -and $confirm.ToLower() -ne "y") {
    Write-Host "Operation cancelled. Please run the script again." -ForegroundColor Yellow
    exit 0
}

Write-Host ""

# ==============================================================================
# GENERATE KEYSTORE
# ==============================================================================
Write-Host "Generating keystore..." -ForegroundColor Yellow

# Use script's directory for consistent path handling
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$keystoreFile = "bilalli-release-key.jks"
$keystoreFullPath = Join-Path $scriptDir $keystoreFile

# Build the Distinguished Name (DN)
$dname = "CN=$email, OU=$orgUnit, O=$companyName, L=$city, ST=$state, C=$country"

# Remove existing keystore if present
if (Test-Path $keystoreFullPath) {
    Remove-Item $keystoreFullPath -Force
    Write-Host "Removed existing keystore file." -ForegroundColor Gray
}

Write-Host "Running keytool to generate keystore..." -ForegroundColor Gray
Write-Host "  Keystore: $keystoreFile" -ForegroundColor Gray
Write-Host "  Alias: $keyAlias" -ForegroundColor Gray
Write-Host "  DN: $dname" -ForegroundColor Gray
Write-Host ""

# Generate the keystore using keytool
# We use Start-Process with proper argument escaping to handle spaces in dname
$tempOutputFile = [System.IO.Path]::GetTempFileName()
$tempErrorFile = [System.IO.Path]::GetTempFileName()

try {
    # Build argument string with proper quoting for dname
    $arguments = "-genkeypair -v -keystore `"$keystoreFullPath`" -alias `"$keyAlias`" -keyalg RSA -keysize 2048 -validity 10000 -storepass `"$keystorePasswordPlain`" -keypass `"$keyPasswordPlain`" -dname `"$dname`""
    
    $processInfo = New-Object System.Diagnostics.ProcessStartInfo
    $processInfo.FileName = $keytoolPath
    $processInfo.Arguments = $arguments
    $processInfo.RedirectStandardOutput = $true
    $processInfo.RedirectStandardError = $true
    $processInfo.UseShellExecute = $false
    $processInfo.CreateNoWindow = $true
    
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $processInfo
    $process.Start() | Out-Null
    
    $stdout = $process.StandardOutput.ReadToEnd()
    $stderr = $process.StandardError.ReadToEnd()
    $process.WaitForExit()
    
    $exitCode = $process.ExitCode
    
    # Show keytool output (informational)
    if ($stdout) {
        Write-Host $stdout -ForegroundColor Gray
    }
    if ($stderr) {
        # keytool outputs progress to stderr even on success
        Write-Host $stderr -ForegroundColor Gray
    }
    
    # Check if keystore was created successfully
    if (Test-Path $keystoreFullPath) {
        $keystoreSize = (Get-Item $keystoreFullPath).Length
        if ($keystoreSize -gt 0) {
            Write-Host ""
            Write-Host "[OK] Keystore generated successfully!" -ForegroundColor Green
            Write-Host "  File: $keystoreFullPath" -ForegroundColor Green
            Write-Host "  Size: $keystoreSize bytes" -ForegroundColor Green
        } else {
            throw "Keystore file was created but is empty"
        }
    } else {
        # If file doesn't exist, check the error output
        $errorMsg = if ($stderr) { $stderr } else { "Unknown error - no output from keytool" }
        throw "Keystore file was not created. Error: $errorMsg"
    }
} catch {
    Write-Host ""
    Write-Host "[ERROR] Failed to generate keystore: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting tips:" -ForegroundColor Yellow
    Write-Host "  1. Make sure you have write permissions in the current directory" -ForegroundColor Gray
    Write-Host "  2. Check that keytool path is correct: $keytoolPath" -ForegroundColor Gray
    Write-Host "  3. Verify Java is properly installed" -ForegroundColor Gray
    exit 1
} finally {
    # Clean up temp files
    if (Test-Path $tempOutputFile) { Remove-Item $tempOutputFile -Force -ErrorAction SilentlyContinue }
    if (Test-Path $tempErrorFile) { Remove-Item $tempErrorFile -Force -ErrorAction SilentlyContinue }
}

Write-Host ""

# ==============================================================================
# ENCODE KEYSTORE TO BASE64
# ==============================================================================
Write-Host "Encoding keystore to Base64..." -ForegroundColor Yellow

try {
    $keystoreBytes = [System.IO.File]::ReadAllBytes($keystoreFullPath)
    $keystoreBase64 = [System.Convert]::ToBase64String($keystoreBytes)
    
    Write-Host "[OK] Keystore encoded to Base64" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Failed to encode keystore: $_" -ForegroundColor Red
    Write-Host "Looking for: $keystoreFullPath" -ForegroundColor Gray
    exit 1
}

Write-Host ""

# ==============================================================================
# OUTPUT GITHUB SECRETS INSTRUCTIONS
# ==============================================================================
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host "                    GITHUB SECRETS CONFIGURATION                             " -ForegroundColor Cyan
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Add the following secrets to your GitHub repository:" -ForegroundColor Yellow
Write-Host "  1. Go to your GitHub repository" -ForegroundColor Gray
Write-Host "  2. Navigate to Settings > Secrets and variables > Actions" -ForegroundColor Gray
Write-Host "  3. Click 'New repository secret' for each of the following:" -ForegroundColor Gray
Write-Host ""
Write-Host "==============================================================================" -ForegroundColor Magenta
Write-Host ""

Write-Host "SECRET 1: BILALLI_KEYSTORE_BASE64" -ForegroundColor Green
Write-Host "Copy the entire Base64 string below (it may be very long):" -ForegroundColor Gray
Write-Host ""
Write-Host "--- BEGIN BASE64 KEYSTORE ---" -ForegroundColor DarkGray
Write-Host $keystoreBase64
Write-Host "--- END BASE64 KEYSTORE ---" -ForegroundColor DarkGray
Write-Host ""

Write-Host "==============================================================================" -ForegroundColor Magenta
Write-Host ""

Write-Host "SECRET 2: BILALLI_KEYSTORE_PASSWORD" -ForegroundColor Green
Write-Host "Value: (the keystore password you entered)" -ForegroundColor Gray
Write-Host ""

Write-Host "SECRET 3: BILALLI_KEY_ALIAS" -ForegroundColor Green
Write-Host "Value: $keyAlias" -ForegroundColor White
Write-Host ""

Write-Host "SECRET 4: BILALLI_KEY_PASSWORD" -ForegroundColor Green
Write-Host "Value: (the key password you entered)" -ForegroundColor Gray
Write-Host ""

Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host ""

# ==============================================================================
# SAVE BASE64 TO FILE (OPTIONAL)
# ==============================================================================
$saveToFile = Read-Host "Would you like to save the Base64 keystore to a file? (yes/no)"
if ($saveToFile.ToLower() -eq "yes" -or $saveToFile.ToLower() -eq "y") {
    $base64File = Join-Path $scriptDir "bilalli-keystore-base64.txt"
    $keystoreBase64 | Out-File -FilePath $base64File -Encoding UTF8 -NoNewline
    Write-Host ""
    Write-Host "[OK] Base64 keystore saved to: $base64File" -ForegroundColor Green
    Write-Host "[WARNING] Delete this file after adding the secret to GitHub!" -ForegroundColor Red
}

Write-Host ""

# ==============================================================================
# FINAL NOTES
# ==============================================================================
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host "                              IMPORTANT NOTES                                " -ForegroundColor Cyan
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. KEEP YOUR KEYSTORE SAFE" -ForegroundColor Yellow
Write-Host "   - Store '$keystoreFullPath' in a secure location (NOT in your Git repo)" -ForegroundColor Gray
Write-Host "   - Back it up securely - you'll need it to update your app" -ForegroundColor Gray
Write-Host "   - If lost, you cannot update your app on the Play Store" -ForegroundColor Gray
Write-Host ""
Write-Host "2. REMEMBER YOUR PASSWORDS" -ForegroundColor Yellow
Write-Host "   - Store your passwords securely (password manager recommended)" -ForegroundColor Gray
Write-Host "   - You'll need them if you ever build locally for release" -ForegroundColor Gray
Write-Host ""
Write-Host "3. GITHUB SECRETS" -ForegroundColor Yellow
Write-Host "   - Add all 4 secrets to GitHub before pushing code" -ForegroundColor Gray
Write-Host "   - The workflow will automatically build signed APK/AAB on push" -ForegroundColor Gray
Write-Host ""
Write-Host "4. SECURITY" -ForegroundColor Yellow
Write-Host "   - Never commit the keystore file to Git" -ForegroundColor Gray
Write-Host "   - Never share your passwords in plain text" -ForegroundColor Gray
Write-Host "   - The .gitignore already excludes *.jks and *.keystore files" -ForegroundColor Gray
Write-Host ""
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host "                         KEYSTORE GENERATION COMPLETE                        " -ForegroundColor Cyan
Write-Host "==============================================================================" -ForegroundColor Cyan
Write-Host ""

# Clean up sensitive variables from memory
$keystorePasswordPlain = $null
$keyPasswordPlain = $null
$keystoreBase64 = $null

Write-Host "Script completed. Sensitive data has been cleared from memory." -ForegroundColor Green
