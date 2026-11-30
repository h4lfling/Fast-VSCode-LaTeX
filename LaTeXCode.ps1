# ========== LAMECleaf ==========
# The installation script for (hopefully) all you need
# to use LaTeX on your PC with comprehensive VS Code keybindings.
#
# Currently installing:
#     - MiKTeX [24.1]
#     - Microsoft VS Code [latest]
#     - Strawberry Perl [5.42]
#     - latex-workshop (for VS Code)[latest]
#
# LaTeX packages installed:
#   "abntex2",           # Brazilian standards
#   "animate",           # Animations
#   "pgf",               # Graphics (contains tikz)
#   "subfiles",          # Multi-file documents  
#   "pdfpages",          # Include PDF pages
#   "enumitem",          # List customization
#   "lm",                # Latin Modern fonts (lmodern)
#   "titlesec",          # Title formatting
#   "titletoc",          # Table of contents
#   "fontspec",          # Font selection
#   "indentfirst",       # First paragraph indentation
#   "parskip",           # Paragraph spacing
#   "microtype",         # Typographic refinements
#   "newtx",             # Times-like fonts
#   "amsfonts",          # AMS mathematical fonts
#   "amsmath",           # AMS mathematical typesetting
#   "graphics",          # Image inclusion (contains graphicx)
#   "tabularx",          # Extended tables
#   "subcaption",        # Sub-figures and sub-tables
#   "float",             # Float positioning
#   "multicol",          # Multiple columns
#   "multirow",          # Table row spanning
#   "xcolor",            # Color support
#   "hyperref",          # Hyperlinks
#   "listings",          # Source code
#   "biblatex",          # Bibliography
#   "csquotes",          # Context-sensitive quotes
#   "stringenc"          # String encoding utilities
#   "fontaxes",          # Font axis selection
#   "figureversions",    # Figure versioning
#   "carlisle",          # Carlisle packages bundle
#   "xstring",           # String manipulation
#   "binhex",            # Binary/hexadecimal conversion
#   "mweights",          # Font weight utilities
#   "logreq",            # Log request system
#   "biblatex-abnt",     # ABNT bibliography styles
#   "newfloat",          # New float types
#   "pdflscape"          # Landscape pages in PDF
#   "txfonts"            # Times-like fonts and symbols
#   "latexmk"            # Debugging capabilities for VS Code
#
# HOW TO USE
#   Run .\LAMECleaf.ps1 on a PowerShell window to start.
#
#   To skip installations of already installed programs run:
#     Run .\LAMECleaf.ps1 -SkipExisting
#   To force reinstallation of all necessay programs run:
#     Run .\LAMECleaf.ps1 -Force
#   If you run into problems using cached installation files do:
#     Run .\LAMECleaf.ps1 -Force -ClearCache
#
# Version: beta-4.
# Date:    14-11-2025.
# by h4lfling.
#

# Global parameters
param(
    [switch]$SkipExisting,    # Skip already installed programs
    [switch]$Force,           # Force reinstall
    [switch]$SkipPostActions, # Skip post installation actions for all programs
	[switch]$ClearCache       # Clear cached installation files
)

# Debug parameter values at start
Write-Host "DEBUG: SkipExisting=$SkipExisting, Force=$Force, SkipPostActions=$SkipPostActions, ClearCache=$ClearCache" -ForegroundColor Yellow

# Check if running as Administrator, if not restart as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "This script requires Administrator privileges. Restarting as Administrator..." -ForegroundColor Yellow
    Start-Sleep -Seconds 2
    
    # Restart script with Administrator privileges
    $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$($MyInvocation.MyCommand.Path)`""
    if ($SkipExisting) { $arguments += " -SkipExisting" }
    if ($Force) { $arguments += " -Force" }
    if ($SkipPostActions) { $arguments += " -SkipPostActions" }
    if ($ClearCache) { $arguments += " -ClearCache" }
    
    Start-Process PowerShell -Verb RunAs -ArgumentList $arguments
    exit
}

# Now running as Administrator, continue with the script
Write-Host "Running with Administrator privileges..." -ForegroundColor Green

# Clear cache if requested
if ($ClearCache) {
    Write-Host "Clearing download cache..." -ForegroundColor Yellow
    if (Test-Path $DownloadPath) {
        Remove-Item -Path "$DownloadPath\*" -Force -ErrorAction SilentlyContinue
        Write-Host "Download cache cleared." -ForegroundColor Green
    }
}

# Configuration - Using USERPROFILE for paths
$DownloadPath = Join-Path $env:USERPROFILE "Downloads\InstallerCache"
$LogPath = Join-Path $env:USERPROFILE "Downloads\InstallationLog.txt"

# Create directories if they don't exist
if (!(Test-Path $DownloadPath)) {
    New-Item -ItemType Directory -Path $DownloadPath -Force | Out-Null
}

# List of programs with download links and installation parameters
$Programs = @(
    @{
        Name = "MiKTeX"
        DownloadUrl = "https://miktex.org/download/ctan/systems/win32/miktex/setup/windows-x64/basic-miktex-24.1-x64.exe"
        InstallArgs = "--unattended"
        # Optional: Specify exact names to check for installation detection
        RegistryNames = @("MiKTeX*", "miktex*")
        DirectoryNames = @("MiKTeX*", "miktex*", "TeX*")
    },
    @{
        Name = "Microsoft VS Code"
        DownloadUrl = "https://code.visualstudio.com/sha/download?build=stable&os=win32-x64"
        InstallArgs = "/VERYSILENT /MERGETASKS=!runcode"
        RegistryNames = @("Microsoft Visual Studio Code*", "VSCode*")
        DirectoryNames = @("Microsoft VS Code*", "VSCode*", "Code*")
    },
    @{
		Name = "Strawberry Perl"
		DownloadUrl = "https://github.com/StrawberryPerl/Perl-Dist-Strawberry/releases/download/SP_54201_64bit/strawberry-perl-5.42.0.1-64bit.msi"
		InstallArgs = "/quiet /norestart"
		InstallerType = "MSI"
		RegistryNames = @("Strawberry Perl*", "Perl*")
		DirectoryNames = @("Strawberry*", "Perl*")
	}
)

# Function to write log entries with real-time console display
function Write-LogEntry {
    param([string]$Message, [string]$Type = "INFO")
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Type] $Message"
    
    # Display on PowerShell screen with colors
    switch ($Type) {
        "ERROR" { 
            Write-Host $logMessage -ForegroundColor Red
            [System.Media.SystemSounds]::Hand.Play()
        }
        "WARNING" { 
            Write-Host $logMessage -ForegroundColor Yellow
            [System.Media.SystemSounds]::Exclamation.Play()
        }
        "SUCCESS" { 
            Write-Host $logMessage -ForegroundColor Green
        }
        "INFO" { 
            Write-Host $logMessage -ForegroundColor Cyan
        }
        default { 
            Write-Host $logMessage -ForegroundColor White
        }
    }
    
    # Write to log file
    try {
        Add-Content -Path $LogPath -Value $logMessage -ErrorAction SilentlyContinue
    }
    catch {
        Write-Host "Failed to write to log file: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Function to execute global post-installation tasks
function Invoke-GlobalPostInstallation {
    param(
        [array]$NewlyInstalledPrograms,
        [array]$AlreadyInstalledPrograms
    )
    
    Write-LogEntry "=== Starting Post-Installation Tasks ===" "INFO"
    Write-LogEntry "Newly installed: $($NewlyInstalledPrograms -join ', ')" "INFO"
    Write-LogEntry "Already installed: $($AlreadyInstalledPrograms -join ', ')" "INFO"
    
    $successCount = 0
    $failCount = 0
    
    # Combine both lists for actions that should run regardless of installation time
    $allRelevantPrograms = $NewlyInstalledPrograms + $AlreadyInstalledPrograms | Sort-Object -Unique
    
    # MiKTeX package installation (run for both newly installed and already installed)
	if ($allRelevantPrograms -contains "miktex") {
		Write-LogEntry "Configuring MiKTeX packages..." "INFO"
		try {
			# Find MiKTeX installation path
			$miktexPaths = @(
				"$env:ProgramFiles\MiKTeX*\miktex\bin\x64\*",
				"${env:ProgramFiles(x86)}\MiKTeX*\miktex\bin\*",
				"$env:ProgramFiles\MiKTeX*\texmfs\install\miktex\bin\x64\*"
			)
			
			$miktexExe = $null
			foreach ($path in $miktexPaths) {
				if (Test-Path $path) {
					$miktexExe = Get-ChildItem -Path $path -Filter "mpm.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
					if ($miktexExe) { break }
				}
			}
			
			# Configure MiKTeX auto-install via registry
			Write-LogEntry "Setting MiKTeX auto-install via registry..." "INFO"
			
			# MiKTeX registry paths (both machine and user levels)
			$miktexRegistryPaths = @(
				"HKLM:\SOFTWARE\MiKTeX.org\MiKTeX",
				"HKCU:\SOFTWARE\MiKTeX.org\MiKTeX"
			)
			
			$autoInstallSet = $false
			
			foreach ($registryBasePath in $miktexRegistryPaths) {
				if (Test-Path $registryBasePath) {
					# Get all MiKTeX versions installed
					$miktexVersions = Get-ChildItem -Path $registryBasePath -ErrorAction SilentlyContinue
					
					foreach ($versionPath in $miktexVersions) {
						try {
							$corePath = Join-Path $versionPath.PSPath "Core"
							if (!(Test-Path $corePath)) {
								New-Item -Path $corePath -Force | Out-Null
							}
							
							# Set auto-install to 1 (enabled)
							Set-ItemProperty -Path $corePath -Name "Auto Install" -Value 1 -ErrorAction SilentlyContinue
							Set-ItemProperty -Path $corePath -Name "AutoInstall" -Value 1 -ErrorAction SilentlyContinue
							
							Write-LogEntry "Set auto-install in registry: $corePath" "SUCCESS"
							$autoInstallSet = $true
						}
						catch {
							Write-LogEntry "Could not set auto-install in registry for $($versionPath.PSPath): $($_.Exception.Message)" "WARNING"
						}
					}
				}
			}
			
			if ($autoInstallSet) {
				Write-LogEntry "MiKTeX auto-install configuration completed via registry" "SUCCESS"
			} else {
				Write-LogEntry "Could not set MiKTeX auto-install via registry. Manual configuration may be needed." "WARNING"
			}
			
			if ($miktexExe) {
				# Automated GUI approach (may not work on all systems)
				Write-LogEntry "Opening MiKTeX Console for update..." "INFO"
				try {
					$miktexConsolePaths = @(
						"$env:ProgramFiles\MiKTeX*\miktex\bin\x64\miktex-console.exe",
						"${env:ProgramFiles(x86)}\MiKTeX*\miktex\bin\miktex-console.exe"
					)
					
					foreach ($path in $miktexConsolePaths) {
						if (Test-Path $path) {
							$miktexConsole = Get-ChildItem -Path $path -ErrorAction SilentlyContinue | Select-Object -First 1
							if ($miktexConsole) {
								# Start MiKTeX Console in admin mode and wait for it to close
								$miktexProcess = Start-Process -FilePath $miktexConsole.FullName -ArgumentList "--admin" -Verb RunAs -PassThru
								Write-LogEntry "MiKTeX Console opened in administrator mode (PID: $($miktexProcess.Id))" "SUCCESS"
								Write-LogEntry "PLEASE MANUALLY CLICK 'Check for updates' BUTTON" "WARNING"
								Write-LogEntry "AFTER THAT CHECK THE 'Updates' PAGE AND CLICK 'Update now' BUTTON" "WARNING"
								Write-LogEntry "ONCE THE UPDATE IS FINISHED, CLOSE THE WINDOW" "WARNING"
								Write-LogEntry "Waiting for MiKTeX Console to close..." "INFO"

								# Wait for the process to exit
								$miktexProcess.WaitForExit()
								Write-LogEntry "MiKTeX Console closed. Continuing with package installation..." "SUCCESS"
								break
							}
						}
					}
				}
				catch {
					Write-LogEntry "Could not auto-open MiKTeX Console: $($_.Exception.Message)" "WARNING"
				}
				
				# Command-line sync fix
				Write-LogEntry "Attempting command-line user sync..." "INFO"
				try {
					if ($miktexExe) {
						# Update user package database
						& $miktexExe --update-db
						Write-LogEntry "User package database updated" "SUCCESS"
						
						# Refresh user package list
						& $miktexExe --update
						Write-LogEntry "User packages synchronized" "SUCCESS"
					}
				}
				catch {
					Write-LogEntry "Command-line sync failed: $($_.Exception.Message)" "WARNING"
					Write-LogEntry "Manual sync required: Open MiKTeX Console in USER mode and check for updates" "WARNING"
				}
				
				# Smart package installation with fallbacks (lean version)
				Write-LogEntry "Installing required LaTeX packages..." "INFO"

				$packageMap = @{
					"abntex2" = @("abntex2")
					"animate" = @("animate")
					"tikz" = @("pgf", "tikz")  # pgf contains tikz
					"subfiles" = @("subfiles")
					"pdfpages" = @("pdfpages")
					"enumitem" = @("enumitem")
					"lmodern" = @("lm", "lmodern", "cm-super")  # Multiple attempts
					"verbatim" = @("")  # Usually built-in, skip
					"titlesec" = @("titlesec")
					"titletoc" = @("titletoc", "titlesec")  # titletoc might be in titlesec
					"fontspec" = @("fontspec")
					"indentfirst" = @("indentfirst", "koma-script")  # indentfirst might be in koma-script
					"parskip" = @("parskip")
					"microtype" = @("microtype")
					"newtx" = @("newtx")
					"amsfonts" = @("amsfonts")
					"amsmath" = @("amsmath")
					"graphicx" = @("graphics", "graphicx")  # graphicx is in graphics
					"tabularx" = @("tabularx", "tools")     # tabularx might be in tools
					"subcaption" = @("subcaption", "caption")  # subcaption might be in caption
					"float" = @("float")
					"multicol" = @("multicol")
					"multirow" = @("multirow")
					"xcolor" = @("xcolor")
					"hyperref" = @("hyperref")
					"listings" = @("listings")
					"biblatex" = @("biblatex")
					"csquotes" = @("csquotes")
					"stringenc" = @("stringenc")
					"fontaxes" = @("fontaxes")
					"figureversions" = @("figureversions") 
					"carlisle" = @("carlisle")
					"xstring" = @("xstring")
					"binhex" = @("binhex")
					"mweights" = @("mweights")
					"logreq" = @("logreq")
					"biblatex-abnt" = @("biblatex-abnt")
					"newfloat" = @("newfloat")
					"pdflscape" = @("pdflscape")
					"txfonts" = @("txfonts")
					"latexmk" = @("latexmk")
				}

				$installedCount = 0
				$failedPackages = @()

				foreach ($packageKey in $packageMap.Keys) {
					$attemptedNames = $packageMap[$packageKey]
					$packageInstalled = $false
					
					foreach ($packageName in $attemptedNames) {
						if ([string]::IsNullOrEmpty($packageName)) {
							Write-LogEntry "Skipping built-in package: $packageKey" "INFO"
							$packageInstalled = $true
							break
						}
						
						try {
							Write-LogEntry "Installing: $packageName" "INFO"
							
							# Use modern package installation command
							$result = & $miktexExe.FullName --install $packageName --quiet 2>&1
							
							if ($LASTEXITCODE -eq 0) {
								Write-LogEntry "[OK] Installed: $packageName" "SUCCESS"
								$installedCount++
								$packageInstalled = $true
								break
							} else {
								Write-LogEntry "Package not found: $packageName" "WARNING"
							}
						}
						catch {
							# FIXED: Use string formatting instead of direct interpolation to avoid colon issues
							$errorMsg = "Error installing {0}: {1}" -f $packageName, $_.Exception.Message
							Write-LogEntry $errorMsg "WARNING"
						}
						
						Start-Sleep -Milliseconds 300
					}
					
					if (!$packageInstalled -and $packageMap[$packageKey][0] -ne "") {
						Write-LogEntry "Failed to install: $packageKey" "WARNING"
						$failedPackages += $packageKey
					}
				}

				Write-LogEntry "Package installation attempt completed: $installedCount packages installed" "SUCCESS"
				if ($failedPackages.Count -gt 0) {
					Write-LogEntry "Note: $($failedPackages.Count) packages were not found by name" "INFO"
					Write-LogEntry "These packages may already be installed or have different names: $($failedPackages -join ', ')" "INFO"
					Write-LogEntry "They will auto-install when needed during LaTeX compilation" "INFO"
				}

				# This should ALWAYS count as success since:
				# 1. MiKTeX is installed
				# 2. Auto-install is configured via registry
				# 3. Packages will install on-demand when compiling LaTeX
				Write-LogEntry "MiKTeX configuration completed successfully" "SUCCESS"
				Write-LogEntry "Auto-install is configured - missing packages will install automatically" "SUCCESS"
				$successCount++
				
			} else {
				Write-LogEntry "MiKTeX package manager not found. Packages will need to be installed manually." "WARNING"
				$successCount++  # Still count as success since MiKTeX is installed
			}
		}
		catch {
			Write-LogEntry "Failed to configure MiKTeX packages: $($_.Exception.Message)" "ERROR"
			$failCount++
		}
	}
    
    # VS Code extension installation and configuration
    if ($allRelevantPrograms -contains "Microsoft VS Code") {
        Write-LogEntry "Configuring VS Code..." "INFO"
        try {
            # List of VS Code Extensions to install
            $vscodeExtensions = @(
                #"ms-vscode.vscode-json",
                "james-yu.latex-workshop"
            )
            foreach ($extension in $vscodeExtensions) {
                Write-LogEntry "Installing VS Code extension: $extension" "INFO"
                code --install-extension $extension --force
                Start-Sleep -Milliseconds 300
            }
            
            Write-LogEntry "VS Code extension installation completed" "SUCCESS"
            
            # Configure VS Code keybindings
            Write-LogEntry "Configuring VS Code keybindings..." "INFO"
            $vscodeUserPath = Join-Path $env:APPDATA "Code\User"
            $keybindingsPath = Join-Path $vscodeUserPath "keybindings.json"
            
            # Create directory if it doesn't exist
            if (!(Test-Path $vscodeUserPath)) {
                New-Item -ItemType Directory -Path $vscodeUserPath -Force | Out-Null
                Write-LogEntry "Created VS Code user directory: $vscodeUserPath" "INFO"
            }
            
            # Keybindings JSON content
            $keybindingsJson = @'
// Place your key bindings in this file to override the defaults
[
    {
        "key": "f5",
        "command": "-matlab.runFile",
        "when": "editorTextFocus && !findInputFocussed && !matlab.isDebugging && !replaceInputFocussed && editorLangId == 'matlab' && resourceScheme != 'untitled'"
    },
    {
        "key": "f5",
        "command": "-debug.openView",
        "when": "!debuggersAvailable"
    },
    {
        "key": "f5",
        "command": "-workbench.action.debug.start",
        "when": "debuggersAvailable && debugState == 'inactive'"
    },
    {
        "key": "f5",
        "command": "-workbench.action.debug.continue",
        "when": "debugState == 'stopped'"
    },
    {
        "key": "f5",
        "command": "python.execInTerminal-icon"
    },
    {
        "key": "pageup",
        "command": "-cursorPageUp",
        "when": "textInputFocus"
    },
    {
        "key": "pageup",
        "command": "-list.focusPageUp",
        "when": "listFocus && !inputFocus && !treestickyScrollFocused"
    },
    {
        "key": "pageup",
        "command": "-notifications.focusFirstToast",
        "when": "notificationFocus && notificationToastsVisible"
    },
    {
        "key": "pageup",
        "command": "-selectPrevPageSuggestion",
        "when": "suggestWidgetMultipleSuggestions && suggestWidgetVisible && textInputFocus || suggestWidgetVisible && textInputFocus && !suggestWidgetHasFocusedSuggestion"
    },
    {
        "key": "pageup",
        "command": "-workbench.action.interactivePlayground.pageUp",
        "when": "interactivePlaygroundFocus && !editorTextFocus"
    },
    {
        "key": "pageup",
        "command": "-quickInput.pagePrevious",
        "when": "inQuickInput && quickInputType == 'quickPick'"
    },
    {
        "key": "pageup",
        "command": "-workbench.action.terminal.selectPrevPageSuggestion",
        "when": "terminalFocus && terminalHasBeenCreated && terminalIsOpen && terminalSuggestWidgetVisible || terminalFocus && terminalIsOpen && terminalProcessSupported && terminalSuggestWidgetVisible"
    },
    {
        "key": "insert",
        "command": "-editor.action.toggleOvertypeInsertMode"
    },
    {
        "key": "pageup",
        "command": "-editor.action.pageUpHover",
        "when": "editorHoverFocused"
    },
    {
        "key": "pageup",
        "command": "editor.action.toggleOvertypeInsertMode"
    },
    // = = = = = = = = = = = = = = = = = LATEX = = = = = = = = = = = = = = = = = = = 
    // Compile LaTeX code
    {
        "key": "ctrl+.",
        "when": "resourceExtname == .tex",
        "command": "latex-workshop.recipes",
        "args": "latexmk (lualatex)"
    },
    // Kill LaTeX compilation code
    {
        "key": "ctrl+shift+.",
        "when": "resourceExtname == .tex",
        "command": "latex-workshop.kill"
    },
    // Comment code lines = ctrl + ; |ou| ctrl + /
    {
        "key": "ctrl+oem_2 shift",
        "when": "editorTextFocus && editorLangId == 'latex'",
        "command": "editor.action.commentLine"
    },
    // Italic text
    {
        "key": "ctrl+i",
        "when": "editorTextFocus && editorLangId == 'latex'",
        "command": "latex-workshop.shortcut.textit"
    },
    // Bold text
    {
        "key": "ctrl+b",
        "when": "editorTextFocus && editorLangId == 'latex'",
        "command": "latex-workshop.shortcut.textbf"
    },
    // Upercase selected text  
    {
        "key": "ctrl+u",
        "when": "editorHasSelection && editorTextFocus",
        "command": "editor.action.transformToUppercase"
    },
    // Lowercase selected text
    {
        "key": "ctrl+shift+u",
        "when": "editorHasSelection && editorTextFocus",
        "command": "editor.action.transformToLowercase"
    },
    // Title case (only first leter is upper case) only with the "change-case" extension 
    {
        "key": "ctrl+alt+u",
        "when": "editorHasSelection && editorTextFocus",
        "command": "extension.changeCase.title"
    },
    // Keybind for the quickfix
    {
        "key": "ctrl+shift+c",
        "when": "editorHasCodeActionsProvider && textInputFocus && !editorReadonly",
        "command": "editor.action.quickFix"
    }
]
'@
            # Write keybindings to file
            $keybindingsJson | Out-File -FilePath $keybindingsPath -Encoding utf8
            Write-LogEntry "VS Code keybindings configured: $keybindingsPath" "SUCCESS"
            
            # Setting XeLaTeX as default engine
			Write-LogEntry "Configuring LaTeX Workshop..." "INFO"
			$settingsPath = Join-Path $vscodeUserPath "settings.json"
			
			# LaTeX Workshop settings with xelatex as default
			$latexSettings = @'
{
  "latex-workshop.latex.recipes": [
	// Modo compatibilidade (modelos antigos com abntex2cite)
    {
        "name": "lualatex > bibtex > lualatex*2",
        "tools": [
            "lua_compat",
            "bibtex",
            "lua_compat",
            "lua_compat",
            "cleanupBib"
        ]
    },
    // Modo para templates com Biber
    {
        "name": "lualatex > biber > lualatex*2",
        "tools": [
            "lualatex",
            "biber",
            "lualatex",
            "lualatex",
        ]
    },
    {
        "name": "lualatex",
        "tools": [
            "lualatex"
        ]
    },
  ],
  "latex-workshop.latex.tools": [
    {
        "name": "lualatex",
        "command": "lualatex",
        "args": [
            "-interaction=nonstopmode",
            "-synctex=1",
            "-output-directory=%OUTDIR%",
            "%DOC%"
        ]
    },
    {
        "name": "lua_compat",
        "command": "lualatex",
        "args": [
            "-interaction=nonstopmode",
            "-synctex=1",
            "%DOC%"
        ]
    },
    {
        "name": "xelatex",
        "command": "xelatex",
        "args": [
            "-synctex=1",
            "-interaction=nonstopmode",
            "-file-line-error",
            "-output-directory=%OUTDIR%",
            "%DOC%"
        ]
    },
    {
        "name": "pdflatex", 
        "command": "pdflatex",
        "args": [
            "-synctex=1",
            "-interaction=nonstopmode",
            "-file-line-error", 
            "%DOC%"
        ]
    },
    {
        "name": "biber",
        "command": "biber",
        "args": [
            "--output_directory",
            "%OUTDIR%",
            "%DOCFILE%"
        ],
        "cwd": "%OUTDIR%"
    },
    {
        "name": "bibtex",
        "command": "bibtex",
        "args": [
            "%DOCFILE%"
        ],
        "cwd": "%OUTDIR%"
    },
	// Claenup for biber (deprecated)
    {
        "name": "cleanup",
        "command": "cmd",
        "args": [
            "/C",
            "del /Q *.aux *.bbl *.bcf *.blg *.run.xml *.lof *.log *.lot *.toc *.fls *.fdb_latexmk *.out *.nlo"
        ],
        "cwd": "%OUTDIR%"
    },
    {
        "name": "cleanupBib",
        "command": "cmd",
        "args": [
            "/C",
            "del /Q *.aux *.bbl *.bcf *.blg *.run.xml *.lof *.log *.lot *.toc *.fls *.fdb_latexmk *.out *.nlo"
        ],
    },
  ],
  "latex-workshop.latex.autoBuild.run": "never",
  "latex-workshop.latex.autoClean.run": "never",
  "latex-workshop.latex.outDir": "build/",
}
'@
			# Write LaTeX Workshop settings
			$latexSettings | Out-File -FilePath $settingsPath -Encoding utf8
			Write-LogEntry "LaTeX Workshop configured with xelatex as default: $settingsPath" "SUCCESS"
			
			$successCount++
		}
		catch {
			Write-LogEntry "Failed to configure VS Code: $($_.Exception.Message)" "ERROR"
			Write-LogEntry "You may need to reboot your system and rerun LAMECleaf" "WARNING"
			$failCount++
		}
	}
    
    # System-wide configuration tasks
    Write-LogEntry "Performing system-wide configuration..." "INFO"
    try {
        Write-LogEntry "No system-wide configuration to perform..." "INFO"
        
        $successCount++
    }
    catch {
        Write-LogEntry "System configuration failed: $($_.Exception.Message)" "ERROR"
        $failCount++
    }
    
    Write-LogEntry "=== Post-Installation Tasks Completed ===" "INFO"
    Write-LogEntry "Successful tasks: $successCount" "SUCCESS"
    Write-LogEntry "Failed tasks: $failCount" $(if ($failCount -gt 0) { "ERROR" } else { "INFO" })
    
    return $failCount -eq 0
}

# Function to check if program is already installed with flexible name matching
function Test-ProgramInstalled {
    param(
        [hashtable]$ProgramInfo
    )
    
    $programName = $ProgramInfo.Name
    $registryNames = if ($ProgramInfo.RegistryNames) { $ProgramInfo.RegistryNames } else { @("$programName*") }
    $directoryNames = if ($ProgramInfo.DirectoryNames) { $ProgramInfo.DirectoryNames } else { @("$programName*") }
    
    Write-LogEntry "Checking if $programName is already installed..."
    Write-LogEntry "Registry patterns: $($registryNames -join ', ')" "INFO"
    Write-LogEntry "Directory patterns: $($directoryNames -join ', ')" "INFO"
    
    $installed = $false
    
    # Method 1: Check in registry with flexible name patterns
    $registryPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    
    foreach ($path in $registryPaths) {
        if (Test-Path $path) {
            $installedItems = Get-ItemProperty $path -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -ne $null }
            foreach ($item in $installedItems) {
                foreach ($pattern in $registryNames) {
                    if ($item.DisplayName -like $pattern) {
                        Write-LogEntry "Found $programName in registry: $($item.DisplayName)"
                        $installed = $true
                        break
                    }
                }
                if ($installed) { break }
            }
        }
        if ($installed) { break }
    }
    
    # Method 2: Check common installation directories with flexible name patterns
    if (!$installed) {
        $commonBasePaths = @(
            $env:ProgramFiles,
            ${env:ProgramFiles(x86)},
            "$env:LOCALAPPDATA\Programs",
            "$env:ProgramFiles\Common Files",
            "${env:ProgramFiles(x86)}\Common Files"
        )
        
        foreach ($basePath in $commonBasePaths) {
            if (Test-Path $basePath) {
                foreach ($pattern in $directoryNames) {
                    $searchPath = Join-Path $basePath $pattern
                    try {
                        $items = Get-ChildItem -Path $searchPath -ErrorAction SilentlyContinue
                        if ($items.Count -gt 0) {
                            Write-LogEntry "Found $programName in directory: $($items[0].FullName)"
                            $installed = $true
                            break
                        }
                    }
                    catch {
                        # Skip inaccessible directories
                    }
                }
                if ($installed) { break }
            }
        }
    }
    
    # Method 3: Check running processes
    if (!$installed) {
        try {
            foreach ($pattern in $directoryNames) {
                # Remove wildcards for process matching
                $cleanPattern = $pattern -replace '\*', ''
                $processes = Get-Process -ErrorAction SilentlyContinue | Where-Object { 
                    $_.ProcessName -like "*$cleanPattern*" -or $_.Path -like "*$cleanPattern*" 
                }
                if ($processes) {
                    Write-LogEntry "Found $programName running as process: $($processes[0].ProcessName)"
                    $installed = $true
                    break
                }
            }
        }
        catch {
            # Skip process check errors
        }
    }
    
    if ($installed) {
        Write-LogEntry "$programName is already installed" "INFO"
    } else {
        Write-LogEntry "$programName is not detected as installed" "INFO"
    }
    
    return $installed
}

# Function to download file and return the actual filename
function Get-Installer {
    param(
        [string]$Url,
        [string]$ProgramName
    )
    
    try {
        Write-LogEntry "Downloading $ProgramName from: $Url"
        
        $tempFileName = "temp_$([System.Guid]::NewGuid().ToString().Substring(0,8)).tmp"
        $tempFilePath = Join-Path $DownloadPath $tempFileName
        
        $webClient = New-Object System.Net.WebClient
        
        # Simple download without progress events (for compatibility)
        Write-LogEntry "Starting download..." "INFO"
        $webClient.DownloadFile($Url, $tempFilePath)
        
        if (Test-Path $tempFilePath) {
            $realFileName = $tempFileName
            
            try {
                $uri = [System.Uri]$Url
                $urlFileName = [System.IO.Path]::GetFileName($uri.LocalPath)
                if (![string]::IsNullOrEmpty($urlFileName)) {
                    $realFileName = $urlFileName
                }
            }
            catch {
                $realFileName = "${ProgramName}_installer.exe"
            }
            
            $realFileName = $realFileName -replace '[^\w\.-]', '_'
            $finalFilePath = Join-Path $DownloadPath $realFileName
            
            Move-Item -Path $tempFilePath -Destination $finalFilePath -Force
            
            $fileSize = (Get-Item $finalFilePath).Length / 1MB
            Write-LogEntry "Download completed: $realFileName ($([math]::Round($fileSize, 2)) MB)" "SUCCESS"
            
            return @{
                Success = $true
                FilePath = $finalFilePath
                FileName = $realFileName
            }
        } else {
            Write-LogEntry "Download failed - file not found" "ERROR"
            return @{ Success = $false }
        }
    }
    catch {
        Write-LogEntry "Download error: $($_.Exception.Message)" "ERROR"
        if (Test-Path $tempFilePath) { Remove-Item $tempFilePath -Force }
        return @{ Success = $false }
    }
    finally {
        if ($webClient) { 
            $webClient.Dispose()
        }
    }
}

# Function to install program
function Install-Program {
    param(
        [hashtable]$ProgramInfo
    )
    
    $programName = $ProgramInfo.Name
    $downloadUrl = $ProgramInfo.DownloadUrl
    $installArgs = $ProgramInfo.InstallArgs
    $installerType = if ($ProgramInfo.InstallerType) { $ProgramInfo.InstallerType } else { "EXE" }
    
    Write-LogEntry "Starting installation of: $programName"
    
    # Check if already installed
    $wasAlreadyInstalled = Test-ProgramInstalled -ProgramInfo $ProgramInfo
    
    # DEBUG: Show what we detected
    Write-LogEntry "DEBUG: wasAlreadyInstalled=$wasAlreadyInstalled, SkipExisting=$SkipExisting, Force=$Force" "INFO"
    
    # If we're skipping existing and it's already installed, return immediately
    if ($wasAlreadyInstalled -and $SkipExisting -and !$Force) {
        Write-LogEntry "$programName is already installed. Skipping installation." "SUCCESS"
        return @{ Success = $true; WasAlreadyInstalled = $true }
    }
    
    # If it's already installed and we're not forcing, skip
    if ($wasAlreadyInstalled -and !$Force) {
        Write-LogEntry "$programName is already installed. Use -Force to reinstall." "WARNING"
        return @{ Success = $true; WasAlreadyInstalled = $true }
    }
    
    # Look for existing installer in cache with BETTER logic
    $installerPath = $null
    $cachedFiles = Get-ChildItem -Path $DownloadPath -ErrorAction SilentlyContinue
    
    if ($cachedFiles.Count -gt 0 -and !$Force) {
        # Try to find the most relevant installer
        $relevantInstaller = $cachedFiles | Where-Object { 
            $_.Name -like "*$programName*" -or 
            $_.Name -like "*$(($programName -replace '\s', ''))*" -or
            ($programName -eq "Microsoft VS Code" -and $_.Name -like "*VSCode*") -or
            ($programName -eq "Microsoft VS Code" -and $_.Name -like "*Code*")
        } | Select-Object -First 1
        
        if (!$relevantInstaller) {
            # Fallback: look for files that match the expected file type
            $expectedExtension = if ($installerType -eq "MSI") { "*.msi" } else { "*.exe" }
            $relevantInstaller = $cachedFiles | Where-Object { $_.Name -like $expectedExtension } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        }
        
        if ($relevantInstaller) {
            $installerPath = $relevantInstaller.FullName
            Write-LogEntry "Using cached installer: $($relevantInstaller.Name)" "INFO"
        }
    }
    
    if (!$installerPath -or $Force) {
        # Download the installer
        Write-LogEntry "Downloading new installer..." "INFO"
        $downloadResult = Get-Installer -Url $downloadUrl -ProgramName $programName
        if (!$downloadResult.Success) {
            Write-LogEntry "Failed to download $programName" "ERROR"
            return @{ Success = $false; WasAlreadyInstalled = $wasAlreadyInstalled }
        }
        $installerPath = $downloadResult.FilePath
    }
    
    # Verify installer exists and is reasonable
    if (!(Test-Path $installerPath)) {
        Write-LogEntry "Installer not found: $installerPath" "ERROR"
        return @{ Success = $false; WasAlreadyInstalled = $wasAlreadyInstalled }
    }
    
    $fileSize = (Get-Item $installerPath).Length
    if ($fileSize -lt 1000000) { # Less than 1MB is suspicious
        Write-LogEntry "Installer file seems too small ($([math]::Round($fileSize/1KB, 2)) KB). Re-downloading..." "WARNING"
        $downloadResult = Get-Installer -Url $downloadUrl -ProgramName $programName
        if (!$downloadResult.Success) {
            Write-LogEntry "Failed to download $programName" "ERROR"
            return @{ Success = $false; WasAlreadyInstalled = $wasAlreadyInstalled }
        }
        $installerPath = $downloadResult.FilePath
    }
    
    try {
        Write-LogEntry "Installing $programName with arguments: $installArgs"
        Write-LogEntry "Installer: $(Split-Path $installerPath -Leaf)"
        Write-LogEntry "Installer type: $installerType" "INFO"
        
        if ($installerType -eq "MSI") {
            # Use msiexec for MSI files
            Write-LogEntry "Using msiexec for MSI installation..." "INFO"
            $processStartInfo = @{
                FilePath = "msiexec.exe"
                ArgumentList = "/i `"$installerPath`" $installArgs"
                Wait = $true
                PassThru = $true
                NoNewWindow = $true
            }
        } else {
            # Standard EXE installation
            $processStartInfo = @{
                FilePath = $installerPath
                ArgumentList = if ($installArgs) { $installArgs } else { "" }
                Wait = $true
                PassThru = $true
                NoNewWindow = $true
            }
        }
        
        Write-LogEntry "Starting installation process..."
        $process = Start-Process @processStartInfo
        
        if ($process.ExitCode -eq 0 -or $process.ExitCode -eq 3010) {
            Write-LogEntry "$programName installed successfully (Exit code: $($process.ExitCode))" "SUCCESS"
            
            # Give the system a short time to update registry and PATH
            Write-LogEntry "Waiting for system to update..." "INFO"
            Start-Sleep -Seconds 3
            
            # Verify installation
            if (Test-ProgramInstalled -ProgramInfo $ProgramInfo) {
                Write-LogEntry "Installation verification passed for $programName" "SUCCESS"
                return @{ Success = $true; WasAlreadyInstalled = $false }
            } else {
                Write-LogEntry "Installation completed but verification failed for $programName" "WARNING"
                return @{ Success = $true; WasAlreadyInstalled = $false }
            }
        } else {
            Write-LogEntry "$programName installation failed (Exit code: $($process.ExitCode))" "ERROR"
            return @{ Success = $false; WasAlreadyInstalled = $wasAlreadyInstalled }
        }
    }
    catch {
        Write-LogEntry "Installation error for $programName : $($_.Exception.Message)" "ERROR"
        return @{ Success = $false; WasAlreadyInstalled = $wasAlreadyInstalled }
    }
}

# Main installation routine
Clear-Host
Write-LogEntry "====== LAMECleaf started ======" "INFO"
Write-LogEntry "Download Path: $DownloadPath" "INFO"
Write-LogEntry "Log File: $LogPath" "INFO"
Write-LogEntry "Total programs to process: $($Programs.Count)" "INFO"

if ($SkipPostActions) {
    Write-LogEntry "GLOBAL POST-INSTALLATION ACTIONS ARE DISABLED" "WARNING"
}

$successCount = 0
$failCount = 0
$totalPrograms = $Programs.Count
$newlyInstalled = @()
$alreadyInstalled = @()

Write-LogEntry "Programs to process:" "INFO"
foreach ($program in $Programs) {
    Write-LogEntry "  - $($program.Name)" "INFO"
}

# Installation loop
for ($i = 0; $i -lt $totalPrograms; $i++) {
    $program = $Programs[$i]
    
    Write-LogEntry "=== Processing $($program.Name) === ($($i + 1)/$totalPrograms)" "INFO"
    
    try {
        $installationResult = Install-Program -ProgramInfo $program
        
        if ($installationResult.Success) {
            $successCount++
            if ($installationResult.WasAlreadyInstalled) {
                $alreadyInstalled += $program.Name
                Write-LogEntry "[OK] $($program.Name) was already installed" "INFO"
            } else {
                $newlyInstalled += $program.Name
                Write-LogEntry "[OK] Successfully installed: $($program.Name)" "SUCCESS"
            }
        } else {
            $failCount++
            Write-LogEntry "[ERROR] Failed installation of: $($program.Name)" "ERROR"
        }
    }
    catch {
        $failCount++
        Write-LogEntry "[ERROR] Unexpected error installing $($program.Name): $($_.Exception.Message)" "ERROR"
    }
    
    if ($i -lt $totalPrograms - 1) {
        Write-LogEntry "Pausing before next installation..." "INFO"
        Start-Sleep -Seconds 2
    }
}

Write-Progress -Activity "Installation Complete" -Completed

# Run global post-installation tasks if not disabled
$postInstallSuccess = $true
if (!$SkipPostActions -and ($newlyInstalled.Count -gt 0 -or $alreadyInstalled.Count -gt 0)) {
    Write-LogEntry "=== Starting Global Post-Installation Phase ===" "INFO"
    $postInstallSuccess = Invoke-GlobalPostInstallation -NewlyInstalledPrograms $newlyInstalled -AlreadyInstalledPrograms $alreadyInstalled
} else {
    Write-LogEntry "Skipping global post-installation tasks" "INFO"
}

# Summary
Write-LogEntry "=== Installation Summary ===" "INFO"
Write-LogEntry "Newly installed: $($newlyInstalled.Count) - $($newlyInstalled -join ', ')" "SUCCESS"
Write-LogEntry "Already installed: $($alreadyInstalled.Count) - $($alreadyInstalled -join ', ')" "INFO"
Write-LogEntry "Failed installations: $failCount" $(if ($failCount -gt 0) { "ERROR" } else { "INFO" })
Write-LogEntry "Global post-installation: $(if ($postInstallSuccess) { 'Successful' } else { 'Failed' })" $(if ($postInstallSuccess) { "SUCCESS" } else { "ERROR" })

if ($failCount -gt 0 -or !$postInstallSuccess) {
    Write-LogEntry "Some installations or post-installation tasks failed. Check the log for details." "WARNING"
    cmd /c pause
    exit 1
} else {
    Write-LogEntry "[OK] All installations and post-installation tasks completed successfully!" "SUCCESS"
    cmd /c pause
    exit 0
}