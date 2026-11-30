# Uploads the built site to alwaysdata and restarts the Node site.
# Settings live in deploy.env (see deploy.env.example). Secrets for the
# running app stay in the alwaysdata site environment, not in this file.

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

function Read-DeployEnv([string]$Path) {
  $map = @{}
  foreach ($line in [IO.File]::ReadAllLines($Path)) {
    $trimmed = $line.Trim()
    if (-not $trimmed -or $trimmed.StartsWith("#")) { continue }
    $eq = $trimmed.IndexOf("=")
    if ($eq -lt 1) { continue }
    $key = $trimmed.Substring(0, $eq).Trim()
    $value = $trimmed.Substring($eq + 1).Trim()
    if (
      ($value.StartsWith('"') -and $value.EndsWith('"')) -or
      ($value.StartsWith("'") -and $value.EndsWith("'"))
    ) {
      $value = $value.Substring(1, $value.Length - 2)
    }
    $map[$key] = $value
  }
  return $map
}

function Require-Tool([string]$Name) {
  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "$Name was not found. Install OpenSSH Client (ssh, scp) and curl."
  }
}

$envFile = Join-Path $root "deploy.env"
if (-not (Test-Path $envFile)) {
  throw "Missing deploy.env. Copy deploy.env.example and set ALWAYSDATA_ACCOUNT."
}

$cfg = Read-DeployEnv $envFile
$account = $cfg["ALWAYSDATA_ACCOUNT"]
if ($account -notmatch "^[a-z0-9][a-z0-9-]{0,62}$") {
  throw "ALWAYSDATA_ACCOUNT is missing or is not a valid alwaysdata account name."
}

$siteId = $cfg["ALWAYSDATA_SITE_ID"]
$apiKey = $cfg["ALWAYSDATA_API_KEY"]
if ($siteId -and $siteId -notmatch "^\d+$") {
  throw "ALWAYSDATA_SITE_ID must be the numeric site id from the alwaysdata admin."
}

Require-Tool "ssh.exe"
Require-Tool "scp.exe"
Require-Tool "tar.exe"
Require-Tool "curl.exe"

Write-Host "Building"
& npm run build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$staging = Join-Path ([IO.Path]::GetTempPath()) ("enlightening-sk-deploy-" + [guid]::NewGuid().ToString("n"))
$archive = Join-Path ([IO.Path]::GetTempPath()) ("enlightening-sk-deploy-" + [guid]::NewGuid().ToString("n") + ".tgz")
New-Item -ItemType Directory -Path $staging | Out-Null

try {
  Copy-Item package.json, package-lock.json, index.html, robots.txt, sitemap.xml, CNAME -Destination $staging
  Copy-Item dist, software, privacy, sql -Destination $staging -Recurse

  & tar.exe -czf $archive -C $staging .
  if ($LASTEXITCODE -ne 0) { throw "tar failed with exit code $LASTEXITCODE" }

  $sshTarget = "$account@ssh-$account.alwaysdata.net"
  Write-Host "Uploading to $sshTarget"
  & scp.exe -o StrictHostKeyChecking=accept-new $archive "${sshTarget}:enlightening-sk-deploy.tgz"
  if ($LASTEXITCODE -ne 0) { throw "scp failed with exit code $LASTEXITCODE" }

  $remote = "mkdir -p ~/enlightening-sk && tar -xzf ~/enlightening-sk-deploy.tgz -C ~/enlightening-sk && rm -f ~/enlightening-sk-deploy.tgz && cd ~/enlightening-sk && NODEJS_VERSION=22 npm ci --omit=dev"
  Write-Host "Installing production dependencies on the server"
  & ssh.exe -o StrictHostKeyChecking=accept-new $sshTarget $remote
  if ($LASTEXITCODE -ne 0) { throw "ssh failed with exit code $LASTEXITCODE" }
}
finally {
  if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
  if (Test-Path $archive) { Remove-Item $archive -Force }
}

if ($apiKey -and $siteId) {
  Write-Host "Restarting site $siteId"
  $code = & curl.exe -sS -o NUL -w "%{http_code}" -X POST --basic --user "${apiKey} account=${account}:" "https://api.alwaysdata.com/v1/site/$siteId/restart/"
  if ($code -ne "204" -and $code -ne "200") {
    throw "Site restart failed with HTTP $code. The files are already on the server."
  }
}
else {
  Write-Host "Uploaded. Restart the Node site in the alwaysdata admin, or set ALWAYSDATA_SITE_ID and ALWAYSDATA_API_KEY in deploy.env."
}

Write-Host "Done. Site command: node /home/$account/enlightening-sk/dist/server.js"
