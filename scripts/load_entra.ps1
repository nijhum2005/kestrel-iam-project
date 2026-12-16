# Kestrel Logistics - Day 4: create groups and load the 100 employees into Entra ID
$ErrorActionPreference = "Stop"
Set-Location C:\Kestrel
New-Item -ItemType Directory -Force -Path "private","public" | Out-Null

if (-not (Get-MgContext)) {
    Connect-MgGraph -Scopes "User.ReadWrite.All","Group.ReadWrite.All","Organization.Read.All" -NoWelcome
}
$domain = (Get-MgOrganization).VerifiedDomains | Where-Object { $_.IsDefault } | Select-Object -First 1 -ExpandProperty Name
$publicDomain = "kestrel-lab.onmicrosoft.com"
$today = Get-Date -Format "dd/MM/yyyy"

function New-TempPassword([int]$extra = 12) {
    $upper = "ABCDEFGHJKLMNPQRSTUVWXYZ"; $lower = "abcdefghijkmnopqrstuvwxyz"
    $digits = "23456789"; $symbols = "!@#%&*?"
    $all = $upper + $lower + $digits + $symbols
    $pw = @($upper[(Get-Random -Maximum $upper.Length)], $lower[(Get-Random -Maximum $lower.Length)], $digits[(Get-Random -Maximum $digits.Length)], $symbols[(Get-Random -Maximum $symbols.Length)])
    1..$extra | ForEach-Object { $pw += $all[(Get-Random -Maximum $all.Length)] }
    -join ($pw | Sort-Object { Get-Random })
}

$groupIds = @{}
function Get-OrCreateGroup([string]$name, [string]$description) {
    if ($groupIds.ContainsKey($name)) { return $groupIds[$name] }
    $g = Get-MgGroup -Filter "displayName eq '$name'" | Select-Object -First 1
    if (-not $g) {
        $g = New-MgGroup -DisplayName $name -Description $description -MailEnabled:$false -MailNickname $name -SecurityEnabled:$true
        Write-Host "  created group $name"
    }
    $groupIds[$name] = $g.Id
    return $g.Id
}

function Add-ToGroup([string]$groupId, [string]$userId) {
    for ($i = 1; $i -le 6; $i++) {
        try { New-MgGroupMember -GroupId $groupId -DirectoryObjectId $userId; return }
        catch {
            if ($_.Exception.Message -match "already exist") { return }
            Start-Sleep -Seconds 3
        }
    }
    throw "Could not add user $userId to group $groupId"
}

# Access rules from the Role Baseline tab (CRM, Payroll, HR Records only)
$rules = @(
    "Sales Rep|CRM|User", "Sales Manager|CRM|Admin", "CS Agent|CRM|Read", "CS Team Lead|CRM|User", "IT Admin|CRM|Admin", "IT Helpdesk|CRM|Read",
    "AP Clerk|Payroll|User", "Finance Analyst|Payroll|Read", "Finance Manager|Payroll|Admin", "HR Officer|Payroll|Read", "HR Manager|Payroll|User",
    "HR Officer|HRRecords|User", "HR Manager|HRRecords|Admin"
)
$roleAccess = @{}
foreach ($r in $rules) {
    $p = $r.Split("|")
    if (-not $roleAccess.ContainsKey($p[0])) { $roleAccess[$p[0]] = @() }
    $roleAccess[$p[0]] += "SYS-$($p[1])-$($p[2])"
}

$hr = Import-Csv "C:\Kestrel\hr_users.csv"

Write-Host "Creating groups..."
$null = Get-OrCreateGroup "ALL-Staff" "Every Kestrel employee"
$null = Get-OrCreateGroup "OKTA-Pilot" "Users in the 10-person Okta pilot"
foreach ($d in ($hr.Department | Sort-Object -Unique)) { $null = Get-OrCreateGroup ("DEPT-" + ($d -replace ' ', '-')) "Department: $d" }
foreach ($r in ($hr.Role | Sort-Object -Unique)) { $null = Get-OrCreateGroup ("ROLE-" + ($r -replace ' ', '-')) "Job role: $r" }
foreach ($sg in ($roleAccess.Values | ForEach-Object { $_ } | Sort-Object -Unique)) { $null = Get-OrCreateGroup $sg "System access group (see Role Baseline)" }

$private = @(); $public = @(); $changes = @(); $idByName = @{}
$count = 0; $created = 0; $existed = 0

foreach ($p in $hr) {
    $count++
    $parts = $p.Name.Split(" ", 2)
    $nick = ($p.Name.ToLower() -replace '[^a-z ]', '') -replace ' ', '.'
    $upn = "$nick@$domain"
    $u = Get-MgUser -Filter "userPrincipalName eq '$upn'"
    if ($u) { $pw = "(already existed)"; $existed++ }
    else {
        $pw = New-TempPassword
        $u = New-MgUser -AccountEnabled:$true -DisplayName $p.Name -GivenName $parts[0] -Surname $parts[1] `
            -MailNickname $nick -UserPrincipalName $upn -Department $p.Department -JobTitle $p.Role `
            -EmployeeId $p.UserID -CompanyName "Kestrel Logistics" -UsageLocation "AU" `
            -PasswordProfile @{ Password = $pw; ForceChangePasswordNextSignIn = $true }
        $created++
    }
    $idByName[$p.Name] = $u.Id

    $wanted = @("ALL-Staff", ("DEPT-" + ($p.Department -replace ' ', '-')), ("ROLE-" + ($p.Role -replace ' ', '-')))
    if ($roleAccess.ContainsKey($p.Role)) { $wanted += $roleAccess[$p.Role] }
    if ($p."Okta pilot" -eq "Y") { $wanted += "OKTA-Pilot" }
    foreach ($gname in $wanted) { Add-ToGroup $groupIds[$gname] $u.Id }

    $private += [pscustomobject]@{ UserID = $p.UserID; Name = $p.Name; UserPrincipalName = $upn; TempPassword = $pw }
    $public  += [pscustomobject]@{ UserID = $p.UserID; Name = $p.Name; Department = $p.Department; Role = $p.Role; "Entra account" = "$nick@$publicDomain" }
    $changes += [pscustomobject][ordered]@{
        "CHG ID" = ("CHG-{0:D3}" -f $count); "Date" = $today; "Type" = "Joiner (day-one load)"; "User" = "$($p.UserID) $($p.Name)"
        "Platform" = "Entra ID"; "Before" = "No account"; "After" = ("Account created; groups: " + ($wanted -join ", "))
        "Requested by" = "HR file (hr_users.csv)"; "Approved by" = "IAM analyst"; "Method" = "Script (load_entra.ps1)"
        "Evidence" = "EV-008"; "Related finding" = ""
    }
    Write-Host ("[{0}/{1}] {2}" -f $count, $hr.Count, $p.Name)
}

Write-Host "Setting managers..."
foreach ($p in $hr) {
    if ($p.Manager -and $idByName.ContainsKey($p.Manager)) {
        $ref = @{ "@odata.id" = "https://graph.microsoft.com/v1.0/users/$($idByName[$p.Manager])" }
        Set-MgUserManagerByRef -UserId $idByName[$p.Name] -BodyParameter $ref
    }
}

$private | Export-Csv "private\entra_accounts_PRIVATE.csv" -NoTypeInformation -Encoding UTF8
$public  | Export-Csv "public\entra_users_public.csv" -NoTypeInformation -Encoding UTF8
$changes | Export-Csv "change_log_joiners.csv" -NoTypeInformation -Encoding UTF8

Write-Host ""
Write-Host "DONE. Users created: $created. Already existed: $existed. Groups: $($groupIds.Count)"