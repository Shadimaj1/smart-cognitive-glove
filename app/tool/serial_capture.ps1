# Reads the ESP32's serial output for a few seconds and saves it to a file.
# Sends HELLO once so the board reports its status.
param([string]$Port = "COM5", [int]$Seconds = 8, [string]$Out = "tool\logs\11_serial_capture.log")
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("capture started $(Get-Date -Format o) on $Port")
try {
  $sp = New-Object System.IO.Ports.SerialPort $Port, 115200, None, 8, One
  $sp.DtrEnable = $false
  $sp.RtsEnable = $false
  $sp.NewLine = "`n"
  $sp.ReadTimeout = 500
  $sp.Open()
  Start-Sleep -Milliseconds 1500
  $sp.DiscardInBuffer()
  $sp.WriteLine("HELLO")
  $end = (Get-Date).AddSeconds($Seconds)
  while ((Get-Date) -lt $end) {
    try { $lines.Add($sp.ReadLine().TrimEnd("`r")) } catch [System.TimeoutException] { }
  }
  $sp.Close()
  $lines.Add("capture finished, lines=$($lines.Count - 1)")
} catch {
  $lines.Add("capture error: $($_.Exception.Message)")
}
$lines | Set-Content -Path $Out -Encoding UTF8
