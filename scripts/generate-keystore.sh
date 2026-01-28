#!/bin/bash
# ==============================================================================
# BILALLI KEYSTORE GENERATION SCRIPT (Bash)
# ==============================================================================
# This script generates a JKS keystore for signing Android release builds.
# It prompts for company information ONLY and does NOT collect any system,
# user, IP, or location data. All inputs are provided manually by the user.
#
# USAGE: ./generate-keystore.sh
#
# REQUIREMENTS:
#   - Java JDK installed (keytool command available)
#   - Bash shell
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

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
GRAY='\033[0;90m'
NC='\033[0m' # No Color

echo ""
echo -e "${CYAN}==============================================================================${NC}"
echo -e "${CYAN}       BILALLI SPARE PART MANAGER - KEYSTORE GENERATION SCRIPT              ${NC}"
echo -e "${CYAN}==============================================================================${NC}"
echo ""
echo -e "${YELLOW}This script will generate a JKS keystore for signing Android release builds.${NC}"
echo ""
echo -e "${RED}IMPORTANT SECURITY NOTES:${NC}"
echo -e "${RED}  - This script does NOT collect any system, user, IP, or location data${NC}"
echo -e "${RED}  - This script does NOT auto-fill any values${NC}"
echo -e "${RED}  - All information is entered manually by you${NC}"
echo -e "${RED}  - Keep your keystore and passwords secure - NEVER commit to Git${NC}"
echo ""
echo -e "${CYAN}==============================================================================${NC}"
echo ""

# ==============================================================================
# CHECK PREREQUISITES
# ==============================================================================
echo -e "${YELLOW}Checking prerequisites...${NC}"

# Check if keytool is available
if ! command -v keytool &> /dev/null; then
    echo -e "${RED}[ERROR] keytool not found. Please install Java JDK and ensure it's in your PATH.${NC}"
    echo -e "${YELLOW}Download JDK from: https://adoptium.net/${NC}"
    exit 1
fi
echo -e "${GREEN}[OK] keytool is available${NC}"

echo ""

# ==============================================================================
# COLLECT COMPANY INFORMATION (6 REQUIRED FIELDS)
# ==============================================================================
echo -e "${CYAN}Please enter the following company/organization details:${NC}"
echo -e "${GRAY}(These will be embedded in the certificate - enter exactly as you want them)${NC}"
echo ""

# 1. Company/Organization Name
while true; do
    read -p "1. Company/Organization Name (e.g., Bilalli Spare Parts LLC): " companyName
    if [ -n "$companyName" ]; then break; fi
    echo -e "${RED}   [ERROR] Company name cannot be empty. Please try again.${NC}"
done

# 2. Organizational Unit
while true; do
    read -p "2. Organizational Unit (e.g., Mobile Development, IT Department): " orgUnit
    if [ -n "$orgUnit" ]; then break; fi
    echo -e "${RED}   [ERROR] Organizational unit cannot be empty. Please try again.${NC}"
done

# 3. City/Locality
while true; do
    read -p "3. City/Locality (e.g., Prishtina, New York): " city
    if [ -n "$city" ]; then break; fi
    echo -e "${RED}   [ERROR] City cannot be empty. Please try again.${NC}"
done

# 4. State/Province
while true; do
    read -p "4. State/Province (e.g., Kosovo, California): " state
    if [ -n "$state" ]; then break; fi
    echo -e "${RED}   [ERROR] State/Province cannot be empty. Please try again.${NC}"
done

# 5. Country Code (2 letters)
while true; do
    read -p "5. Country Code - 2 letters (e.g., XK, US, DE): " country
    country=$(echo "$country" | tr '[:lower:]' '[:upper:]')
    if [ ${#country} -eq 2 ]; then break; fi
    echo -e "${RED}   [ERROR] Country code must be exactly 2 letters. Please try again.${NC}"
done

# 6. Contact Email (for certificate)
while true; do
    read -p "6. Contact Email (e.g., dev@bilallisparepart.com): " email
    if [[ "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then break; fi
    echo -e "${RED}   [ERROR] Please enter a valid email address. Please try again.${NC}"
done

echo ""

# ==============================================================================
# COLLECT KEYSTORE CREDENTIALS
# ==============================================================================
echo -e "${CYAN}Now enter your keystore credentials:${NC}"
echo -e "${GRAY}(Choose strong passwords - minimum 6 characters each)${NC}"
echo ""

# Key Alias
while true; do
    read -p "7. Key Alias (e.g., bilalli-release-key, upload-key): " keyAlias
    if [ -n "$keyAlias" ]; then break; fi
    echo -e "${RED}   [ERROR] Key alias cannot be empty. Please try again.${NC}"
done

# Keystore Password
while true; do
    read -s -p "8. Keystore Password (min 6 characters): " keystorePassword
    echo ""
    if [ ${#keystorePassword} -ge 6 ]; then break; fi
    echo -e "${RED}   [ERROR] Password must be at least 6 characters. Please try again.${NC}"
done

# Key Password
while true; do
    read -s -p "9. Key Password (min 6 characters, can be same as keystore password): " keyPassword
    echo ""
    if [ ${#keyPassword} -ge 6 ]; then break; fi
    echo -e "${RED}   [ERROR] Password must be at least 6 characters. Please try again.${NC}"
done

echo ""

# ==============================================================================
# CONFIRM INFORMATION
# ==============================================================================
echo -e "${CYAN}==============================================================================${NC}"
echo -e "${CYAN}                        REVIEW YOUR INFORMATION                              ${NC}"
echo -e "${CYAN}==============================================================================${NC}"
echo ""
echo -e "${YELLOW}Certificate Information:${NC}"
echo "  1. Company Name:        $companyName"
echo "  2. Organizational Unit: $orgUnit"
echo "  3. City:                $city"
echo "  4. State/Province:      $state"
echo "  5. Country Code:        $country"
echo "  6. Email:               $email"
echo ""
echo -e "${YELLOW}Keystore Configuration:${NC}"
echo "  7. Key Alias:           $keyAlias"
echo "  8. Keystore Password:   ********"
echo "  9. Key Password:        ********"
echo ""

read -p "Is this information correct? (yes/no): " confirm
if [ "$confirm" != "yes" ] && [ "$confirm" != "y" ]; then
    echo -e "${YELLOW}Operation cancelled. Please run the script again.${NC}"
    exit 0
fi

echo ""

# ==============================================================================
# GENERATE KEYSTORE
# ==============================================================================
echo -e "${YELLOW}Generating keystore...${NC}"

keystoreFile="bilalli-release-key.jks"

# Build the Distinguished Name (DN)
dname="CN=$email, OU=$orgUnit, O=$companyName, L=$city, ST=$state, C=$country"

# Remove existing keystore if present
if [ -f "$keystoreFile" ]; then
    rm -f "$keystoreFile"
fi

# Generate the keystore using keytool
keytool -genkeypair \
    -v \
    -keystore "$keystoreFile" \
    -alias "$keyAlias" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -storepass "$keystorePassword" \
    -keypass "$keyPassword" \
    -dname "$dname"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}[OK] Keystore generated successfully: $keystoreFile${NC}"
else
    echo -e "${RED}[ERROR] Failed to generate keystore${NC}"
    exit 1
fi

echo ""

# ==============================================================================
# ENCODE KEYSTORE TO BASE64
# ==============================================================================
echo -e "${YELLOW}Encoding keystore to Base64...${NC}"

keystoreBase64=$(base64 -w 0 "$keystoreFile" 2>/dev/null || base64 "$keystoreFile" | tr -d '\n')

echo -e "${GREEN}[OK] Keystore encoded to Base64${NC}"

echo ""

# ==============================================================================
# OUTPUT GITHUB SECRETS INSTRUCTIONS
# ==============================================================================
echo -e "${CYAN}==============================================================================${NC}"
echo -e "${CYAN}                    GITHUB SECRETS CONFIGURATION                             ${NC}"
echo -e "${CYAN}==============================================================================${NC}"
echo ""
echo -e "${YELLOW}Add the following secrets to your GitHub repository:${NC}"
echo -e "${GRAY}  1. Go to your GitHub repository${NC}"
echo -e "${GRAY}  2. Navigate to Settings > Secrets and variables > Actions${NC}"
echo -e "${GRAY}  3. Click 'New repository secret' for each of the following:${NC}"
echo ""
echo -e "${MAGENTA}==============================================================================${NC}"
echo ""

echo -e "${GREEN}SECRET 1: BILALLI_KEYSTORE_BASE64${NC}"
echo -e "${GRAY}Copy the entire Base64 string below (it may be very long):${NC}"
echo ""
echo "--- BEGIN BASE64 KEYSTORE ---"
echo "$keystoreBase64"
echo "--- END BASE64 KEYSTORE ---"
echo ""

echo -e "${MAGENTA}==============================================================================${NC}"
echo ""

echo -e "${GREEN}SECRET 2: BILALLI_KEYSTORE_PASSWORD${NC}"
echo -e "${GRAY}Value: (the keystore password you entered)${NC}"
echo ""

echo -e "${GREEN}SECRET 3: BILALLI_KEY_ALIAS${NC}"
echo "Value: $keyAlias"
echo ""

echo -e "${GREEN}SECRET 4: BILALLI_KEY_PASSWORD${NC}"
echo -e "${GRAY}Value: (the key password you entered)${NC}"
echo ""

echo -e "${CYAN}==============================================================================${NC}"
echo ""

# ==============================================================================
# SAVE BASE64 TO FILE (OPTIONAL)
# ==============================================================================
read -p "Would you like to save the Base64 keystore to a file? (yes/no): " saveToFile
if [ "$saveToFile" = "yes" ] || [ "$saveToFile" = "y" ]; then
    base64File="bilalli-keystore-base64.txt"
    echo -n "$keystoreBase64" > "$base64File"
    echo ""
    echo -e "${GREEN}[OK] Base64 keystore saved to: $base64File${NC}"
    echo -e "${RED}[WARNING] Delete this file after adding the secret to GitHub!${NC}"
fi

echo ""

# ==============================================================================
# FINAL NOTES
# ==============================================================================
echo -e "${CYAN}==============================================================================${NC}"
echo -e "${CYAN}                              IMPORTANT NOTES                                ${NC}"
echo -e "${CYAN}==============================================================================${NC}"
echo ""
echo -e "${YELLOW}1. KEEP YOUR KEYSTORE SAFE${NC}"
echo -e "${GRAY}   - Store '$keystoreFile' in a secure location (NOT in your Git repo)${NC}"
echo -e "${GRAY}   - Back it up securely - you'll need it to update your app${NC}"
echo -e "${GRAY}   - If lost, you cannot update your app on the Play Store${NC}"
echo ""
echo -e "${YELLOW}2. REMEMBER YOUR PASSWORDS${NC}"
echo -e "${GRAY}   - Store your passwords securely (password manager recommended)${NC}"
echo -e "${GRAY}   - You'll need them if you ever build locally for release${NC}"
echo ""
echo -e "${YELLOW}3. GITHUB SECRETS${NC}"
echo -e "${GRAY}   - Add all 4 secrets to GitHub before pushing code${NC}"
echo -e "${GRAY}   - The workflow will automatically build signed APK/AAB on push${NC}"
echo ""
echo -e "${YELLOW}4. SECURITY${NC}"
echo -e "${GRAY}   - Never commit the keystore file to Git${NC}"
echo -e "${GRAY}   - Never share your passwords in plain text${NC}"
echo -e "${GRAY}   - The .gitignore already excludes *.jks and *.keystore files${NC}"
echo ""
echo -e "${CYAN}==============================================================================${NC}"
echo -e "${CYAN}                         KEYSTORE GENERATION COMPLETE                        ${NC}"
echo -e "${CYAN}==============================================================================${NC}"
echo ""

# Clean up sensitive variables from memory
unset keystorePassword
unset keyPassword
unset keystoreBase64

echo -e "${GREEN}Script completed. Sensitive data has been cleared from memory.${NC}"
