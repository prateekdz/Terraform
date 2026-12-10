param([Parameter(Mandatory=$true)][string]$BucketName)
if (-not (Test-Path "site")) { throw "Create a 'site' directory with index.html and 404.html." }
aws s3 cp ./site "s3://$BucketName" --recursive
if ($LASTEXITCODE -ne 0) { throw "AWS CLI upload failed with exit code $LASTEXITCODE." }
