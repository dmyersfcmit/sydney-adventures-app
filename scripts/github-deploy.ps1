# Sydney Adventures - GitHub Deployment Trigger
param(
    [ValidateSet("staging", "production")]
    [string]$Environment = "staging",
    [switch]$Force,
    [string]$Message = ""
)

# Set execution policy for this session
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process -Force

# Color functions
function Write-ColorOutput {
    param([string]$Message, [string]$Color = "White")
    Write-Host $Message -ForegroundColor $Color
}

function Write-Success {
    param([string]$Message)
    Write-ColorOutput "[SUCCESS] $Message" "Green"
}

function Write-Warning {
    param([string]$Message)
    Write-ColorOutput "[WARNING] $Message" "Yellow"
}

function Write-Error {
    param([string]$Message)
    Write-ColorOutput "[ERROR] $Message" "Red"
}

function Write-Info {
    param([string]$Message)
    Write-ColorOutput "[INFO] $Message" "Cyan"
}

# Header
Write-ColorOutput "Sydney Adventures - GitHub Deployment Trigger" "Magenta"
Write-ColorOutput "===============================================" "Magenta"

Write-Info "Environment: $Environment"

# Check if we're in a Git repository
if (-not (Test-Path ".git")) {
    Write-Error "Not in a Git repository! Please run this from the project root."
    exit 1
}

# Check for uncommitted changes
try {
    $gitStatus = git status --porcelain
    if ($gitStatus) {
        Write-Warning "You have uncommitted changes:"
        git status --short
    }
}
catch {
    Write-Warning "Could not check Git status"
}

# Check current branch
$currentBranch = "main"
try {
    $currentBranch = git branch --show-current
    Write-Info "Current branch: $currentBranch"
}
catch {
    Write-Warning "Could not determine current branch"
}

# Confirm deployment
if (-not $Force) {
    Write-Warning "This will trigger a GitHub Actions deployment to $Environment environment."
    $confirm = Read-Host "Continue? (y/N)"
    if ($confirm -ne "y" -and $confirm -ne "Y") {
        Write-Info "Deployment cancelled."
        exit 0
    }
}

# Generate commit message
if (-not $Message) {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Message = "Deploy to $Environment - $timestamp"
}

Write-Info "Commit message: $Message"

# Commit and push changes
try {
    Write-Info "Adding changes to Git..."
    git add .
    
    Write-Info "Committing changes..."
    git commit -m $Message
    
    Write-Info "Pushing to GitHub..."
    git push origin $currentBranch
    
    Write-Success "Code pushed to GitHub successfully!"
}
catch {
    Write-Error "Failed to push changes"
    exit 1
}

# Success message
Write-ColorOutput "" "Green"
Write-ColorOutput "Deployment Triggered!" "Green"
Write-ColorOutput "========================" "Green"
Write-ColorOutput "" "Green"
Write-ColorOutput "Your code has been pushed to GitHub!" "Green"
Write-ColorOutput "" "Green"
Write-ColorOutput "Next Steps:" "Yellow"
Write-ColorOutput "1. Go to your GitHub repository" "White"
Write-ColorOutput "2. Click the Actions tab" "White"
Write-ColorOutput "3. Look for the Deploy Sydney Adventures workflow" "White"
Write-ColorOutput "4. Monitor the deployment progress" "White"

Write-Success "GitHub deployment trigger completed!" 