$ErrorActionPreference = 'Stop'
$adb = 'C:\Users\TI\AppData\Local\Android\Sdk\platform-tools\adb.exe'
$device = '0074600250'

function Get-UiXml {
  & $adb -s $device shell uiautomator dump /sdcard/moveria_qa_ui.xml | Out-Null
  $raw = (& $adb -s $device shell cat /sdcard/moveria_qa_ui.xml) -join "`n"
  return [xml]$raw
}

function Find-Label([string]$label) {
  $document = Get-UiXml
  foreach ($node in $document.SelectNodes('//node')) {
    if ($node.GetAttribute('content-desc').StartsWith($label) -or $node.GetAttribute('text').StartsWith($label)) {
      return $node
    }
  }
  return $null
}

function Assert-Label([string]$label) {
  if ($null -eq (Find-Label $label)) { throw "Não encontrei na tela: $label" }
}

function Tap-Label([string]$label) {
  $node = Find-Label $label
  if ($null -eq $node) { throw "Não encontrei alvo tocável: $label" }
  $bounds = [regex]::Match($node.GetAttribute('bounds'), '\[(\d+),(\d+)\]\[(\d+),(\d+)\]')
  if (-not $bounds.Success) { throw "Sem coordenadas para: $label" }
  $x = [int](([int]$bounds.Groups[1].Value + [int]$bounds.Groups[3].Value) / 2)
  $y = [int](([int]$bounds.Groups[2].Value + [int]$bounds.Groups[4].Value) / 2)
  & $adb -s $device shell input tap $x $y
  Start-Sleep -Milliseconds 700
}

& $adb -s $device shell monkey -p com.example.moveria 1 | Out-Null
Start-Sleep -Seconds 2
if ($null -eq (Find-Label 'Treinos')) {
  & $adb -s $device shell input tap 50 100
  Start-Sleep -Milliseconds 500
}
Assert-Label 'Painel'
Write-Output 'PASS: painel abriu'

Tap-Label 'Treinos'
Assert-Label 'Montar treino'
Assert-Label 'Iniciar treino'
Write-Output 'PASS: módulo Treinos carregou'
Tap-Label 'Montar treino'
Assert-Label 'Montar treino'
Assert-Label 'Salvar'
Write-Output 'PASS: formulário de ficha abriu'

& $adb -s $device shell input keyevent 4
Start-Sleep -Milliseconds 700
if ($null -eq (Find-Label 'Recupera')) {
  & $adb -s $device shell input tap 50 100
  Start-Sleep -Milliseconds 500
}
Tap-Label 'Recupera'
Assert-Label 'Check-in'
Write-Output 'PASS: módulo Recuperação carregou'

if ($null -eq (Find-Label 'Corrida')) {
  & $adb -s $device shell input tap 50 100
  Start-Sleep -Milliseconds 500
}
Tap-Label 'Corrida'
if ($null -eq (Find-Label 'Dashboard')) {
  Tap-Label 'Corrida'
}
Assert-Label 'Dashboard'
Tap-Label 'Dashboard'
Assert-Label 'Iniciar'
Write-Output 'PASS: módulo Corrida carregou'

$fatal = & $adb -s $device logcat -d -t 1500 | Select-String 'FATAL EXCEPTION|E/flutter'
if ($fatal) { throw "Logcat contém erro fatal:`n$($fatal | Select-Object -Last 12)" }
Write-Output 'PASS: nenhum erro fatal nos últimos registros do logcat'
