[CmdletBinding()]
param(
  [string]$Title = "Codex task completed",
  [string]$Message = "The current task is complete. Please check the final response."
)

$ErrorActionPreference = "Stop"

function Escape-Xml {
  param([string]$Text)
  if ($null -eq $Text) { return "" }
  return [System.Security.SecurityElement]::Escape($Text)
}

function Send-Toast {
  param(
    [string]$ToastTitle,
    [string]$ToastMessage
  )

  Add-Type -AssemblyName System.Runtime.WindowsRuntime | Out-Null

  $template = @"
<toast>
  <visual>
    <binding template='ToastGeneric'>
      <text>$(Escape-Xml $ToastTitle)</text>
      <text>$(Escape-Xml $ToastMessage)</text>
    </binding>
  </visual>
</toast>
"@

  $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
  $xml.LoadXml($template)

  $toastType = [Windows.UI.Notifications.ToastNotification, Windows.UI.Notifications, ContentType = WindowsRuntime]
  $toast = [Activator]::CreateInstance($toastType, $xml)

  $notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("Codex")
  $notifier.Show($toast)
}

function Send-BalloonTip {
  param(
    [string]$BalloonTitle,
    [string]$BalloonMessage
  )

  Add-Type -AssemblyName System.Windows.Forms | Out-Null
  Add-Type -AssemblyName System.Drawing | Out-Null

  $notifyIcon = New-Object System.Windows.Forms.NotifyIcon
  try {
    $notifyIcon.Icon = [System.Drawing.SystemIcons]::Information
    $notifyIcon.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Info
    $notifyIcon.BalloonTipTitle = $BalloonTitle
    $notifyIcon.BalloonTipText = $BalloonMessage
    $notifyIcon.Text = "Codex"
    $notifyIcon.Visible = $true
    $notifyIcon.ShowBalloonTip(5000)
    Start-Sleep -Milliseconds 1200
  }
  finally {
    $notifyIcon.Dispose()
  }
}

function Send-Popup {
  param(
    [string]$PopupTitle,
    [string]$PopupMessage
  )

  $shell = New-Object -ComObject WScript.Shell
  $null = $shell.Popup($PopupMessage, 5, $PopupTitle, 64)
}

function Play-FallbackSound {
  Add-Type -AssemblyName System.Windows.Extensions | Out-Null
  [System.Media.SystemSounds]::Asterisk.Play()
}

try {
  if ($null -eq $Title) {
    $trimmedTitle = ""
  } else {
    $trimmedTitle = $Title.Trim()
  }

  if ($null -eq $Message) {
    $trimmedMessage = ""
  } else {
    $trimmedMessage = $Message.Trim()
  }

  if ([string]::IsNullOrWhiteSpace($trimmedTitle)) {
    $trimmedTitle = "Codex task completed"
  }
  if ([string]::IsNullOrWhiteSpace($trimmedMessage)) {
    $trimmedMessage = "The current task is complete. Please check the final response."
  }

  if ($trimmedMessage.Length -gt 240) {
    $trimmedMessage = $trimmedMessage.Substring(0, 240)
  }

  $errors = New-Object System.Collections.Generic.List[string]

  foreach ($attempt in @(
    @{ Name = "toast"; Script = { Send-Toast -ToastTitle $trimmedTitle -ToastMessage $trimmedMessage } },
    @{ Name = "balloon"; Script = { Send-BalloonTip -BalloonTitle $trimmedTitle -BalloonMessage $trimmedMessage } },
    @{ Name = "popup"; Script = { Send-Popup -PopupTitle $trimmedTitle -PopupMessage $trimmedMessage } },
    @{ Name = "sound"; Script = { Play-FallbackSound } }
  )) {
    try {
      & $attempt.Script
      Write-Output ("Notification sent via " + $attempt.Name + ".")
      exit 0
    }
    catch {
      $errors.Add($attempt.Name + ": " + $_.Exception.Message)
    }
  }

  Write-Error ("Notification failed. Attempts: " + ($errors -join " | "))
  exit 1
}
catch {
  Write-Error ("Notification failed before attempts: " + $_.Exception.Message)
  exit 1
}
