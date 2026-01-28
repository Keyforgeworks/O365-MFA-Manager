<#
.SYNOPSIS
    Sets Multi-Factor Authentication (MFA) state for Office 365 users

.DESCRIPTION
    This script allows administrators to enable, enforce, or disable MFA for single users,
    multiple specific users, or all users in the tenant.

.EXAMPLE
    Single user - Set MFA to Enforced
    Update the $user and $state variables, then run the script

.EXAMPLE
    Multiple users - Set MFA to Enabled
    Add user emails to the Where-Object clause and set $state

.NOTES
    Requires: MSOnline PowerShell Module
    WARNING: The "all users" option is commented out by default for safety
#>

# Connect to Microsoft Online Service (if not already connected)
# Connect-MsolService

# ========================================
# SINGLE USER
# ========================================

Write-Host "`n=== Single User MFA Update ===" -ForegroundColor Cyan

# Specify user email
$user = "user@company.com"

# Set desired MFA state: "Enabled", "Enforced", or "Disabled"
$state = "Enforced"

# Get current MFA settings
$MFA = Get-MsolUser -UserPrincipalName $user | Select-Object -ExpandProperty StrongAuthenticationRequirements

# Update state
$mfa.state = $state
Set-MsolUser -UserPrincipalName $user -StrongAuthenticationRequirements $mfa

# Display results
Write-Host "`nUpdated MFA for $user" -ForegroundColor Green
Get-MsolUser -UserPrincipalName $user | Select-Object UserPrincipalName -ExpandProperty StrongAuthenticationRequirements

# ========================================
# MULTIPLE SPECIFIC USERS
# ========================================

Write-Host "`n=== Multiple Users MFA Update ===" -ForegroundColor Cyan

# Add user emails to this array
$users = Get-MsolUser | Where-Object { (`
            $_.UserPrincipalName -eq "user1@company.com" -or `
            $_.UserPrincipalName -eq "user2@company.com" -or `
            $_.UserPrincipalName -eq "user3@company.com") }

# Set desired MFA state: "Enabled", "Enforced", or "Disabled"
$state = "Enforced"

# Update all specified users
$mfaStatus = $users | Select-Object -ExpandProperty StrongAuthenticationRequirements
Foreach ($mfa in $mfaStatus) {
    $mfa.state = $state
    Foreach ($user in $users) {
        Set-MsolUser -UserPrincipalName $user.UserPrincipalName -StrongAuthenticationRequirements $mfa
        Write-Host "Updated: $($user.UserPrincipalName)" -ForegroundColor Gray
    }
}

# Display results
Write-Host "`nFinal MFA Status:" -ForegroundColor Green
Get-MsolUser | Where-Object { (`
            $_.UserPrincipalName -eq "user1@company.com" -or `
            $_.UserPrincipalName -eq "user2@company.com" -or `
            $_.UserPrincipalName -eq "user3@company.com") } |
Select-Object UserPrincipalName -ExpandProperty StrongAuthenticationRequirements


# ========================================
# ALL USERS (USE WITH EXTREME CAUTION)
# ========================================
<#
Write-Host "`n=== ALL USERS MFA Update ===" -ForegroundColor Red
Write-Host "WARNING: This will change MFA state for EVERY user in the tenant!" -ForegroundColor Red
$confirmation = Read-Host "Type 'YES' to proceed"

if ($confirmation -eq "YES") {
    # Set desired MFA state: "Enabled", "Enforced", or "Disabled"
    $state = "Enforced"

    # Uncomment the line below to enable this functionality
    # $users = Get-MsolUser

    $mfaStatus = $users | Select-Object -ExpandProperty StrongAuthenticationRequirements
    Foreach ($mfa in $mfaStatus) {
        $mfa.state = $state
        Foreach ($user in $users) {
            Set-MsolUser -UserPrincipalName $user.UserPrincipalName -StrongAuthenticationRequirements $mfa
            Write-Host "Updated: $($user.UserPrincipalName)" -ForegroundColor Gray
        }
    }

    # Display results
    Write-Host "`nFinal MFA Status for all users:" -ForegroundColor Green
    Get-MsolUser | Select-Object UserPrincipalName -ExpandProperty StrongAuthenticationRequirements
}
else {
    Write-Host "Operation cancelled" -ForegroundColor Yellow
}
#>
