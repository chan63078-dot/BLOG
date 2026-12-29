# 발행 실패를 Windows 알림으로 띄운다. run.ps1이 실패했을 때 부른다. (한글 때문에 UTF-8 BOM 유지)
$reason = '원인을 기록하지 못했습니다. logs 폴더를 확인하세요.'
$log = Get-ChildItem "$PSScriptRoot\..\logs\20*.log" | Sort-Object Name | Select-Object -Last 1
if ($log) {
  # 마지막 기록이 ❌가 아니면 이번 실행의 원인이 아니므로 쓰지 않는다
  $last = Get-Content $log.FullName -Encoding UTF8 | Where-Object { $_ -match '^\[\d{4}\. ' } | Select-Object -Last 1
  if ($last -match '실패: (.+)$' -and $last.Contains('❌')) { $reason = $Matches[1] }
}
if ($reason -match 'authenticate') { $reason = 'claude 로그인이 만료됐습니다. 토큰을 새로 발급받으세요 (claude setup-token).' }
if ($reason.Length -gt 200) { $reason = $reason.Substring(0, 200) }

$text = [Security.SecurityElement]::Escape($reason)
[void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
[void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType = WindowsRuntime]
$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
# reminder: 닫기를 누를 때까지 화면에 남는다
$xml.LoadXml("<toast scenario=`"reminder`"><visual><binding template=`"ToastGeneric`"><text>블로그 글이 올라가지 않았습니다</text><text>$text</text></binding></visual><actions><action content=`"닫기`" arguments=`"dismiss`" activationType=`"system`"/></actions></toast>")
$app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
$notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app)
$notifier.Show([Windows.UI.Notifications.ToastNotification]::new($xml))
"알림: $reason (설정: $($notifier.Setting))"
