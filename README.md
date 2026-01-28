# Office 365 MFA Manager

A suite of PowerShell tools for managing Multi-Factor Authentication (MFA) in Office 365 / Microsoft 365 tenants.

## Overview

These scripts provide administrators with easy-to-use tools for:
- Setting MFA state (Enabled, Enforced, Disabled) for users
- Generating comprehensive MFA status reports
- Bulk MFA operations
- Auditing authentication methods

## Scripts Included

### 1. Set-MFAState.ps1
Enables, enforces, or disables MFA for Office 365 users.

**Capabilities:**
- Single user updates
- Multiple specific users
- All users (with safety confirmation)
- Three MFA states: Enabled, Enforced, Disabled

### 2. Get-MFAStatus.ps1
Generates detailed CSV reports of MFA status for all users.

**Report Includes:**
- User names and UPNs
- Current MFA status
- Configured authentication methods
- Default authentication method
- MFA contact information (email, phone numbers)
- License status

## Prerequisites

### PowerShell Module
```powershell
Install-Module -Name MSOnline -Scope CurrentUser
```

### Permissions
- Office 365 Global Administrator or User Administrator role
- Or custom role with user management permissions

## Installation

1. Clone this repository:
```powershell
git clone https://github.com/keyforgeworks/O365-MFA-Manager.git
cd O365-MFA-Manager
```

2. Connect to your Office 365 tenant:
```powershell
Connect-MsolService
```

## Usage

### Setting MFA State

#### Single User
```powershell
# Edit Set-MFAState.ps1 and update:
$user = "john.doe@company.com"
$state = "Enforced"  # Options: "Enabled", "Enforced", "Disabled"

.\Set-MFAState.ps1
```

#### Multiple Specific Users
```powershell
# Edit the Where-Object clause in Set-MFAState.ps1:
$users = Get-MsolUser | Where-Object { (`
    $_.UserPrincipalName -eq "user1@company.com" -or `
    $_.UserPrincipalName -eq "user2@company.com" -or `
    $_.UserPrincipalName -eq "user3@company.com") }

$state = "Enabled"
```

### Generating MFA Reports

#### Default Location
```powershell
.\Get-MFAStatus.ps1
# Report saved to: C:\Reports\MFAReport.CSV
```

#### Custom Location
```powershell
.\Get-MFAStatus.ps1 -ReportPath "C:\MyReports\MFA_$(Get-Date -Format 'yyyyMMdd').csv"
```

## MFA States Explained

| State | Description | User Experience |
|-------|-------------|-----------------|
| **Disabled** | MFA is not required | User logs in with password only |
| **Enabled** | MFA is required but user can skip setup once | User prompted to set up MFA on next login, can skip once |
| **Enforced** | MFA is mandatory and cannot be skipped | User must set up MFA before accessing services |

## Best Practices

### Before Enabling MFA

1. **Communicate with users** about upcoming changes
2. **Test with pilot group** before organization-wide rollout
3. **Ensure users have access** to their MFA contact information
4. **Document help desk procedures** for MFA issues
5. **Create break-glass accounts** with MFA exemption for emergencies

### Phased Rollout Approach

```powershell
# Phase 1: Enable for IT department
$users = Get-MsolUser | Where-Object {$_.Department -eq "IT"}

# Phase 2: Enabled state (allows skip once)
# Users get familiar with MFA

# Phase 3: Move to Enforced after 2 weeks
# MFA becomes mandatory
```

### Security Recommendations

- **Start with "Enabled"** to give users time to set up
- **Move to "Enforced"** after grace period
- **Exclude service accounts** carefully
- **Use Conditional Access Policies** for more granular control (Azure AD P1/P2)
- **Monitor MFA reports regularly** to ensure compliance

## Report Analysis

The CSV report includes these columns:

| Column | Description |
|--------|-------------|
| UserName | Display name |
| UserPrincipalName | Login email |
| MFAStatus | Enabled, Enforced, or blank (disabled) |
| DefaultMethod | Primary authentication method |
| AuthenticationMethods | All configured methods (comma-separated) |
| MFAEmail | Email for MFA notifications |
| PhoneNumber | Primary MFA phone |
| AlternativePhoneNumber | Backup MFA phone |
| IsLicensed | Whether user has assigned licenses |

### Common Authentication Methods

- `PhoneAppOTP` - Authenticator app code
- `PhoneAppNotification` - Authenticator app push notification
- `OneWaySMS` - SMS text message code
- `TwoWayVoiceMobile` - Phone call to mobile
- `TwoWayVoiceOffice` - Phone call to office phone

## Troubleshooting

### "Connect-MsolService is not recognized"
```powershell
Install-Module MSOnline -Scope CurrentUser -Force
Import-Module MSOnline
```

### "Insufficient permissions"
- Verify you have Global Admin or User Admin role
- Check if your account has MFA restrictions
- Try reconnecting: `Connect-MsolService`

### Users Not Receiving MFA Prompts
- Check MFA status is "Enabled" or "Enforced"
- Verify user has authentication methods configured
- Check Conditional Access policies aren't interfering
- Ensure user is signing in to modern auth endpoints

### Report Shows Blank MFA Status
- Blank = MFA is disabled for that user
- This is expected for service accounts
- May indicate users who need MFA enabled

## Safety Features

### Built-in Protections

1. **"All Users" option is commented out** in Set-MFAState.ps1
2. **Confirmation prompt** required for bulk operations
3. **Progress indicators** show operation status
4. **Error handling** prevents partial updates
5. **Summary statistics** confirm changes

## Advanced Usage

### Export Users Without MFA
```powershell
Connect-MsolService
$users = Get-MsolUser -All | Where-Object {
    $_.StrongAuthenticationRequirements.State -eq $null
}
$users | Export-Csv "C:\Reports\Users_Without_MFA.csv" -NoTypeInformation
```

### Check Specific User's MFA Methods
```powershell
$user = Get-MsolUser -UserPrincipalName "user@company.com"
$user.StrongAuthenticationMethods | Format-Table MethodType, IsDefault
```

### Exclude Service Accounts
```powershell
$users = Get-MsolUser -All | Where-Object {
    $_.UserType -eq "Member" -and
    -not $_.DisplayName.StartsWith("SVC_")
}
```

## Compliance Considerations

- **Audit MFA changes** regularly for compliance
- **Document MFA policies** in security procedures
- **Keep reports** for compliance audits
- **Review exceptions** (accounts without MFA) quarterly
- **Test MFA recovery procedures** periodically

## Migration Notes

### Moving from MSOnline to Microsoft Graph

Microsoft is deprecating MSOnline module. Future versions of these scripts will use Microsoft Graph PowerShell:

```powershell
# Graph equivalent (future)
Install-Module Microsoft.Graph -Scope CurrentUser
Connect-MgGraph -Scopes "UserAuthenticationMethod.ReadWrite.All"
```

## Related Microsoft Documentation

- [Enable MFA for Office 365](https://docs.microsoft.com/en-us/microsoft-365/admin/security-and-compliance/set-up-multi-factor-authentication)
- [MSOnline Module Reference](https://docs.microsoft.com/en-us/powershell/module/msonline/)
- [Conditional Access](https://docs.microsoft.com/en-us/azure/active-directory/conditional-access/)

## Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Test thoroughly with non-production tenants
4. Submit a pull request

## Version History

- **v1.0** - Initial release
  - Set MFA state for single/multiple users
  - Comprehensive MFA status reporting
  - Safety features and confirmations

## License

MIT License - See LICENSE file for details


## Support

For issues or questions, please open an issue on GitHub.

## Disclaimer

These scripts modify user authentication settings. Always test in a non-production environment first and maintain break-glass admin accounts.
