# Sydney Adventures - Windows Development Setup Script
# PowerShell script to set up the development environment on Windows

param(
    [switch]$SkipNodeCheck,
    [switch]$SkipGitCheck,
    [switch]$Force,
    [string]$NodeVersion = "18.0.0"
)

# Set execution policy for this session
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process -Force

# Color functions for better output
function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Write-Success {
    param([string]$Message)
    Write-ColorOutput "✅ $Message" "Green"
}

function Write-Warning {
    param([string]$Message)
    Write-ColorOutput "⚠️  $Message" "Yellow"
}

function Write-Error {
    param([string]$Message)
    Write-ColorOutput "❌ $Message" "Red"
}

function Write-Info {
    param([string]$Message)
    Write-ColorOutput "ℹ️  $Message" "Cyan"
}

# Header
Write-ColorOutput @"
🚌 Sydney Adventures - Development Setup
========================================
Setting up Windows development environment...
"@ "Magenta"

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    Write-Warning "Running without administrator privileges. Some features may be limited."
}

# Function to check if a command exists
function Test-CommandExists {
    param([string]$Command)
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

# Check Node.js installation
if (-not $SkipNodeCheck) {
    Write-Info "Checking Node.js installation..."
    
    if (Test-CommandExists "node") {
        $nodeVersion = node --version
        Write-Success "Node.js is installed: $nodeVersion"
        
        # Check if version is sufficient
        $currentVersion = $nodeVersion -replace "v", ""
        $requiredVersion = $NodeVersion
        
        if ([version]$currentVersion -lt [version]$requiredVersion) {
            Write-Warning "Node.js version $currentVersion is below recommended $requiredVersion"
            Write-Info "Please update Node.js from https://nodejs.org/"
        }
    }
    else {
        Write-Error "Node.js is not installed!"
        Write-Info "Please install Node.js from https://nodejs.org/"
        Write-Info "Recommended version: $NodeVersion or higher"
        
        if (-not $Force) {
            exit 1
        }
    }
    
    # Check npm
    if (Test-CommandExists "npm") {
        $npmVersion = npm --version
        Write-Success "npm is installed: v$npmVersion"
    }
    else {
        Write-Error "npm is not available!"
        exit 1
    }
}

# Check Git installation
if (-not $SkipGitCheck) {
    Write-Info "Checking Git installation..."
    
    if (Test-CommandExists "git") {
        $gitVersion = git --version
        Write-Success "Git is installed: $gitVersion"
    }
    else {
        Write-Error "Git is not installed!"
        Write-Info "Please install Git from https://git-scm.com/download/win"
        
        if (-not $Force) {
            exit 1
        }
    }
}

# Check if we're in the correct directory
$currentDir = Get-Location
$projectName = "sydney-adventures-app"

Write-Info "Current directory: $currentDir"

# Check if package.json exists
if (Test-Path "package.json") {
    Write-Success "Found package.json - we're in a Node.js project"
}
else {
    Write-Warning "No package.json found. Are you in the correct directory?"
    
    # Try to find the project directory
    if (Test-Path "..\package.json") {
        Write-Info "Found package.json in parent directory. Changing directory..."
        Set-Location ".."
    }
    elseif (Test-Path "$projectName\package.json") {
        Write-Info "Found package.json in $projectName directory. Changing directory..."
        Set-Location $projectName
    }
    else {
        Write-Error "Cannot find package.json. Please run this script from the project root."
        exit 1
    }
}

# Install dependencies
Write-Info "Installing npm dependencies..."
try {
    npm install
    Write-Success "Dependencies installed successfully!"
}
catch {
    Write-Error "Failed to install dependencies: $_"
    exit 1
}

# Create necessary directories
Write-Info "Creating project directories..."

$directories = @(
    "src\components\Header",
    "src\components\Layout", 
    "src\components\Pages\Home",
    "src\components\Pages\Services",
    "src\components\Pages\Booking",
    "src\components\Pages\Contact",
    "src\components\Pages\Gallery",
    "src\components\UI\Button",
    "src\components\UI\Card",
    "src\components\UI\Form",
    "src\components\UI\Modal",
    "src\components\Common\Footer",
    "src\components\Common\Loading",
    "src\hooks",
    "src\services",
    "src\styles",
    "src\utils",
    "src\types",
    "public\assets\images",
    "public\assets\icons",
    "docs",
    "scripts"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Success "Created directory: $dir"
    }
}

# Copy banner image if it exists in parent directory
$bannerSource = "..\combined_banner_fixed.gif"
$bannerDest = "public\assets\images\combined_banner_fixed.gif"

if (Test-Path $bannerSource) {
    Copy-Item $bannerSource $bannerDest -Force
    Write-Success "Copied banner image to public assets"
}
else {
    Write-Warning "Banner image not found at $bannerSource"
}

# Copy CSS files if they exist in parent directory
$cssSource = "..\sydney-adventures-global.css"
$cssDest = "src\styles\globals.css"

if (Test-Path $cssSource) {
    Copy-Item $cssSource $cssDest -Force
    Write-Success "Copied global CSS to src/styles"
}
else {
    Write-Warning "Global CSS not found at $cssSource"
}

# Create .env.example file
Write-Info "Creating environment configuration..."

$envExample = @"
# Sydney Adventures - Environment Configuration
# Copy this file to .env and fill in your values

# App Configuration
REACT_APP_NAME=Sydney Adventures
REACT_APP_VERSION=1.0.0
REACT_APP_PHONE=0408660395
REACT_APP_EMAIL=info@sydneyadventures.com.au

# AWS Configuration (Production)
REACT_APP_AWS_REGION=ap-southeast-2
REACT_APP_S3_BUCKET=sydney-adventures-app
REACT_APP_CLOUDFRONT_DOMAIN=your-domain.cloudfront.net

# API Configuration
REACT_APP_API_BASE_URL=https://api.sydneyadventures.com.au
REACT_APP_BOOKING_ENDPOINT=/api/bookings
REACT_APP_CONTACT_ENDPOINT=/api/contact

# Feature Flags
REACT_APP_ENABLE_BOOKING=true
REACT_APP_ENABLE_PAYMENTS=false
REACT_APP_ENABLE_ANALYTICS=true

# Development
REACT_APP_DEBUG=true
GENERATE_SOURCEMAP=true
"@

$envExample | Out-File -FilePath ".env.example" -Encoding UTF8
Write-Success "Created .env.example file"

# Create local .env file if it doesn't exist
if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Success "Created local .env file"
}

# Install additional development dependencies
Write-Info "Installing additional development dependencies..."

$devDependencies = @(
    "@types/react",
    "@types/react-dom", 
    "@types/node",
    "typescript",
    "prettier",
    "eslint-config-prettier",
    "eslint-plugin-prettier"
)

try {
    $devDepsString = $devDependencies -join " "
    npm install --save-dev $devDepsString
    Write-Success "Development dependencies installed!"
}
catch {
    Write-Warning "Some development dependencies may have failed to install: $_"
}

# Create VS Code settings
Write-Info "Creating VS Code configuration..."

$vscodeDir = ".vscode"
if (-not (Test-Path $vscodeDir)) {
    New-Item -ItemType Directory -Path $vscodeDir -Force | Out-Null
}

$vscodeSettings = @"
{
  "editor.formatOnSave": true,
  "editor.defaultFormatter": "esbenp.prettier-vscode",
  "editor.codeActionsOnSave": {
    "source.fixAll.eslint": true
  },
  "emmet.includeLanguages": {
    "javascript": "javascriptreact",
    "typescript": "typescriptreact"
  },
  "files.associations": {
    "*.css": "css",
    "*.scss": "scss"
  },
  "typescript.preferences.importModuleSpecifier": "relative"
}
"@

$vscodeSettings | Out-File -FilePath "$vscodeDir\settings.json" -Encoding UTF8
Write-Success "Created VS Code settings"

# Create launch configuration for debugging
$launchConfig = @"
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Launch React App",
      "type": "node",
      "request": "launch",
      "cwd": "`${workspaceFolder}",
      "runtimeExecutable": "npm",
      "runtimeArgs": ["start"],
      "port": 3000,
      "webRoot": "`${workspaceFolder}/src",
      "sourceMapPathOverrides": {
        "webpack:///src/*": "`${webRoot}/*"
      }
    }
  ]
}
"@

$launchConfig | Out-File -FilePath "$vscodeDir\launch.json" -Encoding UTF8
Write-Success "Created VS Code launch configuration"

# Test the setup
Write-Info "Testing the setup..."

try {
    # Check if we can run npm scripts
    $packageJson = Get-Content "package.json" | ConvertFrom-Json
    
    if ($packageJson.scripts.start) {
        Write-Success "npm start script is available"
    }
    
    if ($packageJson.scripts.build) {
        Write-Success "npm build script is available"
    }
    
    if ($packageJson.scripts.test) {
        Write-Success "npm test script is available"
    }
}
catch {
    Write-Warning "Could not verify npm scripts: $_"
}

# Final summary
Write-ColorOutput @"

🎉 Setup Complete!
==================

Your Sydney Adventures development environment is ready!

Next steps:
1. Start the development server:
   npm start

2. Open your browser to:
   http://localhost:3000

3. Start coding in VS Code:
   code .

4. Available commands:
   npm start          - Start development server
   npm run build      - Build for production
   npm test           - Run tests
   npm run lint       - Lint code
   npm run format     - Format code

Happy coding! 🚌✨
"@ "Green"

# Pause to let user read the output
Write-Info "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown") 