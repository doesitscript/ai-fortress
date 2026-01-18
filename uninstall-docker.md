# Uninstall Docker - Complete Guide

## Current Status
Docker is running via **Docker Desktop's WSL integration**, not as a standalone WSL installation.

## Method 1: Uninstall Docker Desktop (Recommended)

### Step 1: Quit Docker Desktop
1. Right-click the Docker icon in the system tray (bottom-right)
2. Select **"Quit Docker Desktop"**
3. Wait for it to fully close

### Step 2: Uninstall via Windows Settings
1. Press `Win + I` to open Settings
2. Go to **Apps** → **Installed apps**
3. Search for **"Docker Desktop"**
4. Click the three dots (⋯) → **Uninstall**
5. Follow the uninstall wizard

### Step 3: Clean up remaining files (Run PowerShell as Administrator)
```powershell
# Remove Docker Desktop directories
Remove-Item "C:\Program Files\Docker" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:APPDATA\Docker" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\Docker" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:USERPROFILE\.docker" -Recurse -Force -ErrorAction SilentlyContinue

# Remove WSL Docker integration
wsl --unregister docker-desktop 2>$null
wsl --unregister docker-desktop-data 2>$null
```

## Method 2: Using Chocolatey (Run PowerShell as Administrator)

```powershell
# First, quit Docker Desktop manually
# Then run:
choco uninstall docker-desktop -y --skip-autouninstaller
```

## Method 3: Manual Registry Cleanup (Advanced)

If Docker Desktop doesn't appear in Apps:
1. Open **Registry Editor** (regedit)
2. Navigate to: `HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall`
3. Look for Docker Desktop entries and delete them
4. Remove files manually from `C:\Program Files\Docker`

## Verify Uninstallation

```powershell
docker --version
# Should show: 'docker' is not recognized...
```

## After Uninstallation

- Docker Desktop will be removed from Windows
- WSL Docker integration will be removed
- All Docker containers and images will be deleted
- Docker volumes will be removed

**Note:** This will delete all your Docker data (containers, images, volumes). Make sure to backup anything important first.


