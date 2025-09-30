# Sydney Adventures - AWS Deployment Script
# PowerShell script to deploy React app to AWS S3 and CloudFront

param(
    [string]$Environment = "production",
    [string]$S3Bucket = "",
    [string]$CloudFrontDistributionId = "",
    [switch]$SkipBuild,
    [switch]$DryRun,
    [switch]$Force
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
🚀 Sydney Adventures - AWS Deployment
=====================================
Deploying to AWS ($Environment environment)...
"@ "Magenta"

# Check if AWS CLI is installed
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

if (-not (Test-CommandExists "aws")) {
    Write-Error "AWS CLI is not installed!"
    Write-Info "Please install AWS CLI from https://aws.amazon.com/cli/"
    Write-Info "Or run: winget install Amazon.AWSCLI"
    exit 1
}

# Check AWS credentials
Write-Info "Checking AWS credentials..."
try {
    $awsIdentity = aws sts get-caller-identity --output json | ConvertFrom-Json
    Write-Success "AWS credentials configured for: $($awsIdentity.Arn)"
}
catch {
    Write-Error "AWS credentials not configured!"
    Write-Info "Run: aws configure"
    Write-Info "Or set environment variables:"
    Write-Info "  `$env:AWS_ACCESS_KEY_ID = 'your-access-key'"
    Write-Info "  `$env:AWS_SECRET_ACCESS_KEY = 'your-secret-key'"
    Write-Info "  `$env:AWS_REGION = 'ap-southeast-2'"
    exit 1
}

# Load environment variables
Write-Info "Loading environment configuration..."

if (Test-Path ".env") {
    Get-Content ".env" | ForEach-Object {
        if ($_ -match "^([^#][^=]+)=(.*)$") {
            $name = $matches[1].Trim()
            $value = $matches[2].Trim()
            [Environment]::SetEnvironmentVariable($name, $value, "Process")
        }
    }
    Write-Success "Environment variables loaded from .env"
}

# Get deployment configuration
if (-not $S3Bucket) {
    $S3Bucket = $env:REACT_APP_S3_BUCKET
    if (-not $S3Bucket) {
        # Set default bucket based on environment
        $S3Bucket = if ($Environment -eq "production") { "sydney-adventures-prod" } else { "sydney-adventures-staging" }
        Write-Warning "S3 bucket not specified, using default: $S3Bucket"
    }
}

if (-not $CloudFrontDistributionId) {
    $CloudFrontDistributionId = $env:REACT_APP_CLOUDFRONT_DISTRIBUTION_ID
}

Write-Info "Deployment Configuration:"
Write-Info "  Environment: $Environment"
Write-Info "  S3 Bucket: $S3Bucket"
if ($CloudFrontDistributionId) {
    Write-Info "  CloudFront Distribution: $CloudFrontDistributionId"
}
Write-Info "  Dry Run: $DryRun"

# Confirm deployment
if (-not $Force -and -not $DryRun) {
    Write-Warning "This will deploy to $Environment environment."
    $confirm = Read-Host "Continue? (y/N)"
    if ($confirm -ne "y" -and $confirm -ne "Y") {
        Write-Info "Deployment cancelled."
        exit 0
    }
}

# Build the application
if (-not $SkipBuild) {
    Write-Info "Building React application..."
    
    # Set production environment
    $env:NODE_ENV = "production"
    $env:REACT_APP_ENV = $Environment
    
    try {
        npm run build
        Write-Success "Build completed successfully!"
    }
    catch {
        Write-Error "Build failed: $_"
        exit 1
    }
    
    # Verify build directory exists
    if (-not (Test-Path "build")) {
        Write-Error "Build directory not found!"
        exit 1
    }
    
    # Get build size
    $buildSize = (Get-ChildItem "build" -Recurse | Measure-Object -Property Length -Sum).Sum
    $buildSizeMB = [math]::Round($buildSize / 1MB, 2)
    Write-Info "Build size: $buildSizeMB MB"
}
else {
    Write-Warning "Skipping build step"
    if (-not (Test-Path "build")) {
        Write-Error "Build directory not found! Run without -SkipBuild first."
        exit 1
    }
}

# Check if S3 bucket exists
Write-Info "Checking S3 bucket: $S3Bucket"
try {
    aws s3 ls "s3://$S3Bucket" --region ap-southeast-2 | Out-Null
    Write-Success "S3 bucket exists and is accessible"
}
catch {
    Write-Error "Cannot access S3 bucket: $S3Bucket"
    Write-Info "Make sure the bucket exists and you have permissions"
    exit 1
}

# Deploy to S3
Write-Info "Deploying to S3..."

if ($DryRun) {
    Write-Warning "DRY RUN - No files will be uploaded"
    aws s3 sync build/ "s3://$S3Bucket" --delete --dryrun --region ap-southeast-2
}
else {
    try {
        # Upload files with appropriate cache headers
        Write-Info "Uploading static assets..."
        
        # Upload static files (CSS, JS, images) with long cache
        aws s3 sync build/static/ "s3://$S3Bucket/static/" `
            --delete `
            --cache-control "public, max-age=31536000, immutable" `
            --region ap-southeast-2
        
        # Upload HTML files with short cache
        aws s3 sync build/ "s3://$S3Bucket/" `
            --exclude "static/*" `
            --cache-control "public, max-age=0, must-revalidate" `
            --region ap-southeast-2
        
        # Set correct content type for HTML files
        aws s3 cp build/index.html "s3://$S3Bucket/index.html" `
            --content-type "text/html" `
            --cache-control "public, max-age=0, must-revalidate" `
            --region ap-southeast-2
        
        Write-Success "Files uploaded to S3 successfully!"
    }
    catch {
        Write-Error "S3 upload failed: $_"
        exit 1
    }
}

# Configure S3 bucket for static website hosting
Write-Info "Configuring S3 bucket for static website hosting..."

$websiteConfig = @"
{
    "IndexDocument": {
        "Suffix": "index.html"
    },
    "ErrorDocument": {
        "Key": "index.html"
    }
}
"@

if (-not $DryRun) {
    try {
        $websiteConfig | aws s3api put-bucket-website --bucket $S3Bucket --website-configuration file:///dev/stdin --region ap-southeast-2
        Write-Success "S3 website configuration updated"
    }
    catch {
        Write-Warning "Could not update S3 website configuration: $_"
    }
}

# Update CloudFront distribution
if ($CloudFrontDistributionId -and -not $DryRun) {
    Write-Info "Invalidating CloudFront cache..."
    
    try {
        $invalidationResult = aws cloudfront create-invalidation `
            --distribution-id $CloudFrontDistributionId `
            --paths "/*" `
            --region ap-southeast-2 `
            --output json | ConvertFrom-Json
        
        $invalidationId = $invalidationResult.Invalidation.Id
        Write-Success "CloudFront invalidation created: $invalidationId"
        Write-Info "Cache invalidation may take 5-15 minutes to complete"
    }
    catch {
        Write-Warning "CloudFront invalidation failed: $_"
        Write-Info "You may need to manually invalidate the cache in AWS Console"
    }
}

# Generate deployment report
Write-Info "Generating deployment report..."

$deploymentTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$buildFiles = Get-ChildItem "build" -Recurse -File
$totalFiles = $buildFiles.Count
$totalSize = ($buildFiles | Measure-Object -Property Length -Sum).Sum
$totalSizeMB = [math]::Round($totalSize / 1MB, 2)

$report = @"
Sydney Adventures - Deployment Report
====================================
Deployment Time: $deploymentTime
Environment: $Environment
S3 Bucket: $S3Bucket
CloudFront Distribution: $CloudFrontDistributionId

Build Statistics:
- Total Files: $totalFiles
- Total Size: $totalSizeMB MB
- Build Directory: build/

Deployment Status: $(if ($DryRun) { "DRY RUN" } else { "COMPLETED" })

URLs:
- S3 Website: http://$S3Bucket.s3-website-ap-southeast-2.amazonaws.com
$(if ($env:REACT_APP_CLOUDFRONT_DOMAIN) { "- CloudFront: https://$($env:REACT_APP_CLOUDFRONT_DOMAIN)" })
- Custom Domain: https://sydneyadventures.com.au
"@

Write-ColorOutput $report "Green"

# Save report to file
$reportFile = "deployment-report-$Environment-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
$report | Out-File -FilePath $reportFile -Encoding UTF8
Write-Success "Deployment report saved to: $reportFile"

# Final success message
if (-not $DryRun) {
    Write-ColorOutput @"

🎉 Deployment Complete!
=======================

Your Sydney Adventures website has been deployed successfully!

Next steps:
1. Test the website at the URLs above
2. Update DNS records if using a custom domain
3. Monitor CloudWatch logs for any issues
4. Set up monitoring and alerts

The website should be live within a few minutes.
"@ "Green"
}
else {
    Write-ColorOutput @"

📋 Dry Run Complete!
====================

The deployment would have uploaded $totalFiles files ($totalSizeMB MB) to S3.
Run without -DryRun to perform the actual deployment.
"@ "Yellow"
}

Write-Info "Deployment script completed." 