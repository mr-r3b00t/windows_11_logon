# Windows 11 Logon Screen Configuration Manager
# Requires PowerShell 5.x and Administrator privileges
# Encoding: UTF-8

#Requires -Version 5.0

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Check for Administrator privileges
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# Registry paths for logon screen settings
$PersonalizationPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Personalization"
$SystemPoliciesPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
$WindowsSystemPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
$CredUIPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CredUI"
$BiometricsPath = "HKLM:\SOFTWARE\Policies\Microsoft\Biometrics"
$CloudContentPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent"
$NetworkUIPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Network Connections"

# Function to ensure registry path exists
function Ensure-RegistryPath {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}

# Function to get registry value with default
function Get-RegValue {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Default = $null
    )
    try {
        if (Test-Path $Path) {
            $value = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
            if ($null -ne $value) {
                return $value.$Name
            }
        }
    } catch {}
    return $Default
}

# Function to set registry value
function Set-RegValue {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Value,
        [string]$Type = "DWord"
    )
    Ensure-RegistryPath -Path $Path
    Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -Force
}

# Function to remove registry value
function Remove-RegValue {
    param(
        [string]$Path,
        [string]$Name
    )
    if (Test-Path $Path) {
        Remove-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
    }
}

# Configuration items definition
$ConfigItems = @(
    @{
        Name = "Lock Screen"
        Description = "Enable or disable the lock screen entirely"
        Path = $PersonalizationPath
        ValueName = "NoLockScreen"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Lock Screen"
    },
    @{
        Name = "Lock Screen Slideshow"
        Description = "Allow slideshow on the lock screen"
        Path = $PersonalizationPath
        ValueName = "NoLockScreenSlideshow"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Lock Screen"
    },
    @{
        Name = "Lock Screen Camera"
        Description = "Allow camera access from the lock screen"
        Path = $PersonalizationPath
        ValueName = "NoLockScreenCamera"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Lock Screen"
    },
    @{
        Name = "Windows Spotlight"
        Description = "Enable Windows Spotlight images on lock screen"
        Path = $CloudContentPath
        ValueName = "DisableWindowsSpotlightFeatures"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Lock Screen"
    },
    @{
        Name = "Lock Screen Tips & Tricks"
        Description = "Show tips and tricks on the lock screen"
        Path = $CloudContentPath
        ValueName = "DisableWindowsSpotlightOnActionCenter"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Lock Screen"
    },
    @{
        Name = "Shutdown Button"
        Description = "Show shutdown button on logon screen"
        Path = $SystemPoliciesPath
        ValueName = "ShutdownWithoutLogon"
        EnabledValue = 1
        DisabledValue = 0
        Category = "Logon Screen Buttons"
    },
    @{
        Name = "Last Logged-On User"
        Description = "Display last logged-on user name"
        Path = $SystemPoliciesPath
        ValueName = "DontDisplayLastUserName"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Logon Screen Buttons"
    },
    @{
        Name = "Ease of Access Button"
        Description = "Show Ease of Access button on logon screen"
        Path = $SystemPoliciesPath
        ValueName = "NoEaseOfAccessButton"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Logon Screen Buttons"
        DefaultEnabled = $true
    },
    @{
        Name = "Network Selection UI"
        Description = "Allow network selection on logon screen"
        Path = $WindowsSystemPath
        ValueName = "DontDisplayNetworkSelectionUI"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Logon Screen Buttons"
    },
    @{
        Name = "Input Indicator (Language)"
        Description = "Show input/language indicator"
        Path = $SystemPoliciesPath
        ValueName = "NoInputIndicator"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Logon Screen Buttons"
        DefaultEnabled = $true
    },
    @{
        Name = "Verbose Logon Messages"
        Description = "Display verbose status messages during logon"
        Path = $SystemPoliciesPath
        ValueName = "VerboseStatus"
        EnabledValue = 1
        DisabledValue = 0
        Category = "Logon Behavior"
    },
    @{
        Name = "Ctrl+Alt+Del Requirement"
        Description = "Require Ctrl+Alt+Del before logon"
        Path = $SystemPoliciesPath
        ValueName = "DisableCAD"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Logon Behavior"
    },
    @{
        Name = "Fast User Switching"
        Description = "Enable fast user switching"
        Path = $SystemPoliciesPath
        ValueName = "HideFastUserSwitching"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Logon Behavior"
    },
    @{
        Name = "Windows Hello PIN Sign-in"
        Description = "Allow Windows Hello PIN sign-in"
        Path = $CredUIPath
        ValueName = "DisablePasswordReveal"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Authentication"
        DefaultEnabled = $true
    },
    @{
        Name = "Biometric Logon"
        Description = "Allow biometric authentication (fingerprint, face)"
        Path = $BiometricsPath
        ValueName = "Enabled"
        EnabledValue = 1
        DisabledValue = 0
        Category = "Authentication"
        DefaultEnabled = $true
    },
    @{
        Name = "Picture Password"
        Description = "Allow picture password sign-in"
        Path = $SystemPoliciesPath
        ValueName = "BlockDomainPicturePassword"
        EnabledValue = 0
        DisabledValue = 1
        Category = "Authentication"
        DefaultEnabled = $true
    },
    @{
        Name = "Legal Notice Before Logon"
        Description = "Show legal notice/caption before logon"
        Path = $SystemPoliciesPath
        ValueName = "LegalNoticeCaption"
        Type = "String"
        Category = "Legal Notice"
        IsTextSetting = $true
    },
    @{
        Name = "Legal Notice Text"
        Description = "Legal notice message text"
        Path = $SystemPoliciesPath
        ValueName = "LegalNoticeText"
        Type = "String"
        Category = "Legal Notice"
        IsTextSetting = $true
    }
)

# Function to get current status of a config item
function Get-ConfigStatus {
    param($ConfigItem)
    
    if ($ConfigItem.IsTextSetting) {
        $value = Get-RegValue -Path $ConfigItem.Path -Name $ConfigItem.ValueName -Default ""
        return @{ IsEnabled = ($value -ne ""); Value = $value }
    }
    
    $value = Get-RegValue -Path $ConfigItem.Path -Name $ConfigItem.ValueName -Default $null
    
    if ($null -eq $value) {
        # Not configured - return default
        $defaultEnabled = if ($ConfigItem.DefaultEnabled) { $true } else { $true }
        return @{ IsEnabled = $defaultEnabled; IsDefault = $true }
    }
    
    $isEnabled = ($value -eq $ConfigItem.EnabledValue)
    return @{ IsEnabled = $isEnabled; IsDefault = $false }
}

# Create main form
$form = New-Object System.Windows.Forms.Form
$form.Text = "Windows 11 Logon Screen Configuration Manager"
$form.Size = New-Object System.Drawing.Size(750, 680)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false
$form.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$form.BackColor = [System.Drawing.Color]::FromArgb(243, 243, 243)

# Admin warning label
if (-not $isAdmin) {
    $adminWarning = New-Object System.Windows.Forms.Label
    $adminWarning.Location = New-Object System.Drawing.Point(10, 10)
    $adminWarning.Size = New-Object System.Drawing.Size(710, 30)
    $adminWarning.Text = "⚠ Not running as Administrator - Changes will not be saved. Please restart as Administrator."
    $adminWarning.ForeColor = [System.Drawing.Color]::White
    $adminWarning.BackColor = [System.Drawing.Color]::FromArgb(200, 50, 50)
    $adminWarning.TextAlign = "MiddleCenter"
    $adminWarning.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
    $form.Controls.Add($adminWarning)
    $startY = 50
} else {
    $startY = 10
}

# Title label
$titleLabel = New-Object System.Windows.Forms.Label
$titleLabel.Location = New-Object System.Drawing.Point(10, $startY)
$titleLabel.Size = New-Object System.Drawing.Size(710, 30)
$titleLabel.Text = "Windows 11 Logon Screen Configuration"
$titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
$titleLabel.ForeColor = [System.Drawing.Color]::FromArgb(0, 102, 204)
$form.Controls.Add($titleLabel)

# Create panel for scrolling
$panel = New-Object System.Windows.Forms.Panel
$panel.Location = New-Object System.Drawing.Point(10, ($startY + 40))
$panel.Size = New-Object System.Drawing.Size(710, 480)
$panel.AutoScroll = $true
$panel.BorderStyle = "FixedSingle"
$panel.BackColor = [System.Drawing.Color]::White
$form.Controls.Add($panel)

# Store controls for later reference
$script:checkboxes = @{}
$script:textboxes = @{}

# Group items by category
$categories = $ConfigItems | Group-Object -Property Category

$yPos = 10
foreach ($category in $categories) {
    # Category header
    $categoryLabel = New-Object System.Windows.Forms.Label
    $categoryLabel.Location = New-Object System.Drawing.Point(10, $yPos)
    $categoryLabel.Size = New-Object System.Drawing.Size(660, 25)
    $categoryLabel.Text = $category.Name
    $categoryLabel.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $categoryLabel.ForeColor = [System.Drawing.Color]::FromArgb(0, 102, 204)
    $categoryLabel.BackColor = [System.Drawing.Color]::FromArgb(230, 240, 250)
    $categoryLabel.Padding = New-Object System.Windows.Forms.Padding(5, 3, 0, 0)
    $panel.Controls.Add($categoryLabel)
    $yPos += 30
    
    foreach ($item in $category.Group) {
        $status = Get-ConfigStatus -ConfigItem $item
        
        if ($item.IsTextSetting) {
            # Text setting - use label and textbox
            $label = New-Object System.Windows.Forms.Label
            $label.Location = New-Object System.Drawing.Point(20, $yPos)
            $label.Size = New-Object System.Drawing.Size(200, 20)
            $label.Text = $item.Name
            $label.Font = New-Object System.Drawing.Font("Segoe UI", 9)
            $panel.Controls.Add($label)
            
            $textbox = New-Object System.Windows.Forms.TextBox
            $textbox.Location = New-Object System.Drawing.Point(230, ($yPos - 2))
            $textbox.Size = New-Object System.Drawing.Size(440, 23)
            $textbox.Text = $status.Value
            $textbox.Tag = $item
            $panel.Controls.Add($textbox)
            $script:textboxes[$item.ValueName] = $textbox
            
            $descLabel = New-Object System.Windows.Forms.Label
            $descLabel.Location = New-Object System.Drawing.Point(20, ($yPos + 22))
            $descLabel.Size = New-Object System.Drawing.Size(650, 18)
            $descLabel.Text = $item.Description
            $descLabel.ForeColor = [System.Drawing.Color]::Gray
            $descLabel.Font = New-Object System.Drawing.Font("Segoe UI", 8)
            $panel.Controls.Add($descLabel)
            
            $yPos += 50
        } else {
            # Boolean setting - use checkbox
            $checkbox = New-Object System.Windows.Forms.CheckBox
            $checkbox.Location = New-Object System.Drawing.Point(20, $yPos)
            $checkbox.Size = New-Object System.Drawing.Size(650, 22)
            $checkbox.Text = $item.Name
            $checkbox.Checked = $status.IsEnabled
            $checkbox.Tag = $item
            $checkbox.Font = New-Object System.Drawing.Font("Segoe UI", 9)
            $panel.Controls.Add($checkbox)
            $script:checkboxes[$item.ValueName] = $checkbox
            
            # Status indicator
            $statusText = if ($status.IsDefault) { " (Default)" } else { " (Configured)" }
            $statusLabel = New-Object System.Windows.Forms.Label
            $statusLabel.Location = New-Object System.Drawing.Point(20, ($yPos + 22))
            $statusLabel.Size = New-Object System.Drawing.Size(650, 18)
            $statusLabel.Text = $item.Description + $statusText
            $statusLabel.ForeColor = [System.Drawing.Color]::Gray
            $statusLabel.Font = New-Object System.Drawing.Font("Segoe UI", 8)
            $panel.Controls.Add($statusLabel)
            
            $yPos += 48
        }
    }
    $yPos += 10
}

# Button panel
$buttonPanel = New-Object System.Windows.Forms.Panel
$buttonPanel.Location = New-Object System.Drawing.Point(10, ($startY + 530))
$buttonPanel.Size = New-Object System.Drawing.Size(710, 50)
$buttonPanel.BackColor = [System.Drawing.Color]::FromArgb(243, 243, 243)
$form.Controls.Add($buttonPanel)

# Apply button
$applyButton = New-Object System.Windows.Forms.Button
$applyButton.Location = New-Object System.Drawing.Point(460, 10)
$applyButton.Size = New-Object System.Drawing.Size(110, 35)
$applyButton.Text = "Apply Changes"
$applyButton.BackColor = [System.Drawing.Color]::FromArgb(0, 102, 204)
$applyButton.ForeColor = [System.Drawing.Color]::White
$applyButton.FlatStyle = "Flat"
$applyButton.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$applyButton.Cursor = [System.Windows.Forms.Cursors]::Hand
$buttonPanel.Controls.Add($applyButton)

# Refresh button
$refreshButton = New-Object System.Windows.Forms.Button
$refreshButton.Location = New-Object System.Drawing.Point(340, 10)
$refreshButton.Size = New-Object System.Drawing.Size(110, 35)
$refreshButton.Text = "Refresh"
$refreshButton.BackColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
$refreshButton.ForeColor = [System.Drawing.Color]::White
$refreshButton.FlatStyle = "Flat"
$refreshButton.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$refreshButton.Cursor = [System.Windows.Forms.Cursors]::Hand
$buttonPanel.Controls.Add($refreshButton)

# Reset to Default button
$resetButton = New-Object System.Windows.Forms.Button
$resetButton.Location = New-Object System.Drawing.Point(220, 10)
$resetButton.Size = New-Object System.Drawing.Size(110, 35)
$resetButton.Text = "Reset Defaults"
$resetButton.BackColor = [System.Drawing.Color]::FromArgb(180, 80, 80)
$resetButton.ForeColor = [System.Drawing.Color]::White
$resetButton.FlatStyle = "Flat"
$resetButton.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$resetButton.Cursor = [System.Windows.Forms.Cursors]::Hand
$buttonPanel.Controls.Add($resetButton)

# Export button
$exportButton = New-Object System.Windows.Forms.Button
$exportButton.Location = New-Object System.Drawing.Point(10, 10)
$exportButton.Size = New-Object System.Drawing.Size(100, 35)
$exportButton.Text = "Export Config"
$exportButton.BackColor = [System.Drawing.Color]::FromArgb(80, 140, 80)
$exportButton.ForeColor = [System.Drawing.Color]::White
$exportButton.FlatStyle = "Flat"
$exportButton.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$exportButton.Cursor = [System.Windows.Forms.Cursors]::Hand
$buttonPanel.Controls.Add($exportButton)

# Import button
$importButton = New-Object System.Windows.Forms.Button
$importButton.Location = New-Object System.Drawing.Point(115, 10)
$importButton.Size = New-Object System.Drawing.Size(100, 35)
$importButton.Text = "Import Config"
$importButton.BackColor = [System.Drawing.Color]::FromArgb(80, 140, 80)
$importButton.ForeColor = [System.Drawing.Color]::White
$importButton.FlatStyle = "Flat"
$importButton.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$importButton.Cursor = [System.Windows.Forms.Cursors]::Hand
$buttonPanel.Controls.Add($importButton)

# Close button
$closeButton = New-Object System.Windows.Forms.Button
$closeButton.Location = New-Object System.Drawing.Point(580, 10)
$closeButton.Size = New-Object System.Drawing.Size(110, 35)
$closeButton.Text = "Close"
$closeButton.BackColor = [System.Drawing.Color]::FromArgb(150, 150, 150)
$closeButton.ForeColor = [System.Drawing.Color]::White
$closeButton.FlatStyle = "Flat"
$closeButton.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$closeButton.Cursor = [System.Windows.Forms.Cursors]::Hand
$buttonPanel.Controls.Add($closeButton)

# Status bar
$statusBar = New-Object System.Windows.Forms.StatusStrip
$statusLabel = New-Object System.Windows.Forms.ToolStripStatusLabel
$statusLabel.Text = "Ready - $(if($isAdmin){'Running as Administrator'}else{'Read-Only Mode'})"
$statusBar.Items.Add($statusLabel) | Out-Null
$form.Controls.Add($statusBar)

# Apply button click event
$applyButton.Add_Click({
    if (-not $isAdmin) {
        [System.Windows.Forms.MessageBox]::Show(
            "Administrator privileges are required to apply changes.`nPlease restart the application as Administrator.",
            "Access Denied",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        )
        return
    }
    
    $changesApplied = 0
    
    foreach ($item in $ConfigItems) {
        if ($item.IsTextSetting) {
            $textbox = $script:textboxes[$item.ValueName]
            if ($textbox) {
                $newValue = $textbox.Text.Trim()
                Ensure-RegistryPath -Path $item.Path
                Set-ItemProperty -Path $item.Path -Name $item.ValueName -Value $newValue -Type String -Force
                $changesApplied++
            }
        } else {
            $checkbox = $script:checkboxes[$item.ValueName]
            if ($checkbox) {
                $value = if ($checkbox.Checked) { $item.EnabledValue } else { $item.DisabledValue }
                Set-RegValue -Path $item.Path -Name $item.ValueName -Value $value
                $changesApplied++
            }
        }
    }
    
    $statusLabel.Text = "Applied $changesApplied configuration changes"
    [System.Windows.Forms.MessageBox]::Show(
        "Configuration changes have been applied successfully.`n`nSome changes may require a sign-out or restart to take effect.",
        "Changes Applied",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    )
})

# Refresh button click event
$refreshButton.Add_Click({
    foreach ($item in $ConfigItems) {
        $status = Get-ConfigStatus -ConfigItem $item
        
        if ($item.IsTextSetting) {
            $textbox = $script:textboxes[$item.ValueName]
            if ($textbox) {
                $textbox.Text = $status.Value
            }
        } else {
            $checkbox = $script:checkboxes[$item.ValueName]
            if ($checkbox) {
                $checkbox.Checked = $status.IsEnabled
            }
        }
    }
    $statusLabel.Text = "Configuration refreshed from registry"
})

# Reset button click event
$resetButton.Add_Click({
    if (-not $isAdmin) {
        [System.Windows.Forms.MessageBox]::Show(
            "Administrator privileges are required to reset defaults.`nPlease restart the application as Administrator.",
            "Access Denied",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        )
        return
    }
    
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Are you sure you want to reset all logon screen settings to Windows defaults?`n`nThis will remove all custom configurations.",
        "Confirm Reset",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    
    if ($result -eq [System.Windows.Forms.DialogResult]::Yes) {
        foreach ($item in $ConfigItems) {
            Remove-RegValue -Path $item.Path -Name $item.ValueName
        }
        
        # Refresh the UI
        $refreshButton.PerformClick()
        
        $statusLabel.Text = "All settings reset to defaults"
        [System.Windows.Forms.MessageBox]::Show(
            "All logon screen settings have been reset to Windows defaults.`n`nYou may need to sign out or restart for changes to take effect.",
            "Reset Complete",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        )
    }
})

# Export button click event
$exportButton.Add_Click({
    $saveDialog = New-Object System.Windows.Forms.SaveFileDialog
    $saveDialog.Filter = "JSON Files (*.json)|*.json|All Files (*.*)|*.*"
    $saveDialog.DefaultExt = "json"
    $saveDialog.FileName = "LogonScreenConfig_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"
    
    if ($saveDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $exportData = @{}
        
        foreach ($item in $ConfigItems) {
            if ($item.IsTextSetting) {
                $textbox = $script:textboxes[$item.ValueName]
                if ($textbox) {
                    $exportData[$item.ValueName] = $textbox.Text
                }
            } else {
                $checkbox = $script:checkboxes[$item.ValueName]
                if ($checkbox) {
                    $exportData[$item.ValueName] = $checkbox.Checked
                }
            }
        }
        
        $exportData | ConvertTo-Json -Depth 10 | Out-File -FilePath $saveDialog.FileName -Encoding UTF8
        $statusLabel.Text = "Configuration exported to: $($saveDialog.FileName)"
    }
})

# Import button click event
$importButton.Add_Click({
    $openDialog = New-Object System.Windows.Forms.OpenFileDialog
    $openDialog.Filter = "JSON Files (*.json)|*.json|All Files (*.*)|*.*"
    
    if ($openDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $importData = Get-Content -Path $openDialog.FileName -Raw | ConvertFrom-Json
            
            foreach ($item in $ConfigItems) {
                $value = $importData.($item.ValueName)
                if ($null -ne $value) {
                    if ($item.IsTextSetting) {
                        $textbox = $script:textboxes[$item.ValueName]
                        if ($textbox) {
                            $textbox.Text = $value
                        }
                    } else {
                        $checkbox = $script:checkboxes[$item.ValueName]
                        if ($checkbox) {
                            $checkbox.Checked = [bool]$value
                        }
                    }
                }
            }
            
            $statusLabel.Text = "Configuration imported (click Apply to save changes)"
            [System.Windows.Forms.MessageBox]::Show(
                "Configuration has been imported.`n`nClick 'Apply Changes' to save these settings to the registry.",
                "Import Complete",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Information
            )
        } catch {
            [System.Windows.Forms.MessageBox]::Show(
                "Failed to import configuration file.`n`nError: $($_.Exception.Message)",
                "Import Error",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Error
            )
        }
    }
})

# Close button click event
$closeButton.Add_Click({
    $form.Close()
})

# Show the form
[void]$form.ShowDialog()
