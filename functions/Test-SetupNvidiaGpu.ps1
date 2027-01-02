function Test-SetupNvidiaGpu {
    [bool]@(Get-CimInstance -ClassName Win32_VideoController | Where-Object { $_.Name -match 'NVIDIA|GeForce' }).Count
}
