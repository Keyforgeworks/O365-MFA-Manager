<#
.SYNOPSIS
    Exports MFA status report for all Office 365 users

.DESCRIPTION
    Generates a comprehensive CSV report of Multi-Factor Authentication status
    for all users in the Office 365 tenant, including authentication methods
    and contact information.

.PARAMETER ReportPath
    Path where the CSV report will be saved

.EXAMPLE
    .\Get-MFAStatus.ps1
    Generates report at default location C:\Reports\MFAReport.CSV

.NOTES
    Requires: MSOnline PowerShell Module
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [string]$ReportPath = "C:\Reports\MFAReport.CSV"
)

# Connect to Microsoft Online Service
Write-Host "Connecting to Microsoft Online Service..." -ForegroundColor Cyan
Connect-MsolService

# Create report directory if it doesn't exist
$reportDir = Split-Path $ReportPath -Parent
if (-not (Test-Path $reportDir)) {
    New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
    Write-Host "Created directory: $reportDir" -ForegroundColor Green
}

Write-Host "Retrieving user MFA status..." -ForegroundColor Cyan
$Results = @()
$users = Get-MsolUser -All

$i = 0
$total = $users.Count

ForEach($user in $users){
    $i++
    Write-Progress -Activity "Processing users" -Status "$i of $total" -PercentComplete (($i / $total) * 100)

    $Results += New-Object PSObject -property @{
        UserName               = $user.DisplayName
        UserPrincipalName      = $user.UserPrincipalName
        MFAStatus              = $user.StrongAuthenticationRequirements.State
        AuthenticationMethods  = ($user.StrongAuthenticationMethods.MethodType -join ", ")
        DefaultMethod          = ($user.StrongAuthenticationMethods | Where-Object {$_.IsDefault -eq $true}).MethodType
        MFAEmail               = $user.StrongAuthenticationUserDetails.Email
        PhoneNumber            = $user.StrongAuthenticationUserDetails.PhoneNumber
        AlternativePhoneNumber = $user.StrongAuthenticationUserDetails.AlternativePhoneNumber
        IsLicensed             = $user.IsLicensed
    }
}

Write-Progress -Activity "Processing users" -Completed

# Export to CSV
Write-Host "Exporting report to: $ReportPath" -ForegroundColor Cyan
$Results | Select-Object UserName, UserPrincipalName, MFAStatus, DefaultMethod, AuthenticationMethods, MFAEmail, PhoneNumber, AlternativePhoneNumber, IsLicensed |
    Export-Csv $ReportPath -NoTypeInformation

Write-Host "`nReport generated successfully!" -ForegroundColor Green
Write-Host "Total users processed: $total" -ForegroundColor White
Write-Host "Report location: $ReportPath" -ForegroundColor White

# Display summary statistics
$mfaEnabled = ($Results | Where-Object {$_.MFAStatus -eq "Enabled"}).Count
$mfaEnforced = ($Results | Where-Object {$_.MFAStatus -eq "Enforced"}).Count
$mfaDisabled = ($Results | Where-Object {[string]::IsNullOrEmpty($_.MFAStatus)}).Count

Write-Host "`n=== MFA Summary ===" -ForegroundColor Cyan
Write-Host "Enabled:  $mfaEnabled" -ForegroundColor Yellow
Write-Host "Enforced: $mfaEnforced" -ForegroundColor Green
Write-Host "Disabled: $mfaDisabled" -ForegroundColor Red

# Open the report
$openReport = Read-Host "`nWould you like to open the report? (Y/N)"
if ($openReport -eq "Y" -or $openReport -eq "y") {
    Invoke-Item $ReportPath
}
