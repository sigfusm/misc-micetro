# This script will remove all existing change event hooks and optionally install new ones that point to the eventHookOutput.ps1 script.
# The eventHookOutput.ps1 script will output the event data to an XML file in the logs directory. The filename will be in the 
# format of "yyyyMMdd_HHmmss-objectName.xml".


$objectWithEventHooks = @("DNSServer", "DHCPServer", "DNSZone", "Range", "IPAddress", "DNSRecord", 
        "Device", "Interface", "ChangeRequest", "CloudNetwork","CloudAccountSubscription")

$input = Read-Host "Running this script will remove all existing change event hooks and optionally install new ones. Are you sure? (y/N)"

if ($input -match '^(y|yes)$') {
    Write-Host "Proceeding..."
} else {
    Write-Host "Aborting..."
    return
}

$input = Read-Host "Do you want to install new change event hooks? (y/N)"

if ($input -match '^(y|yes)$') {
    $installHooks = $true
} else {
    $installHooks = $false
}



$username = "administrator"
$password = Read-Host "Enter password for the administrator account" -AsSecureString

$plainPassword = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
)

$uri  = "http://127.0.0.1/mmws/api/v2/command/SetExternalDataSources"
$pair   = "{0}:{1}" -f $username, $plainPassword
$bytes  = [System.Text.Encoding]::ASCII.GetBytes($pair)
$basic  = [Convert]::ToBase64String($bytes)
$headers = @{ 
    Accept = 'application/json' 
    Authorization = "Basic $basic" 
}

# Remove existing event hooks
Write-Host "Removing existing event hooks..."
foreach ($object in $objectWithEventHooks) {
    $body = @{
            externalDataSources = @(
                @{
                    objType  = "$object"
                    value    = ""
                }
            )
            saveComment = ""
    } | ConvertTo-Json -Depth 4
    write-host "Installing event hook for $object"
    Invoke-RestMethod -Method Post -Uri $uri -Headers $headers -Body $body
}

if (-not $installHooks) {
    Write-Host "Event hooks removed. Exiting..."
    return
}

foreach ($object in $objectWithEventHooks) {
    $body = @{
            externalDataSources = @(
                @{
                    objType  = "$object"
                    type     = "Properties"
                    protocol = "XML"
                    value    = "scripts/eventHookOutput.ps1"
                }
            )
            saveComment = ""
    } | ConvertTo-Json -Depth 4

    

    write-host "Installing event hook for $object"
    Invoke-RestMethod -Method Post -Uri $uri -Headers $headers -Body $body
}