# KERNEL-LEVEL FORENSIC BYPASS - FIXED VERSION
# WARNING: This is advanced and may cause system instability

function Invoke-CompleteForensicBypass {
    Write-Host "[=== COMPLETE FORENSIC BYPASS ===]" -ForegroundColor Red
    
    # Phase 1: Pre-execution environment hardening
    Write-Host "[+] Phase 1: Kernel-level bypass..." -ForegroundColor Yellow
    Invoke-KernelLevelBypass
    
    # Phase 2: Direct execution (memory execution won't work for Chrome)
    Write-Host "[+] Phase 2: Direct execution..." -ForegroundColor Yellow
    $success = Invoke-DirectStealthExecution -FilePath "D:\chrome.exe"
    
    # Phase 3: Post-execution evidence elimination
    Write-Host "[+] Phase 3: Evidence removal..." -ForegroundColor Yellow
    Invoke-CompleteEvidenceRemoval
    
    return $success
}

function Invoke-KernelLevelBypass {
    Write-Host "  [+] Disabling forensic tracking..." -ForegroundColor Cyan
    
    # Disable file system logging at kernel level
    Invoke-USNJournalBypass
    Invoke-BamDamBypass
    Invoke-EventLogBypass
    Invoke-PrefetchBypass
}

function Invoke-USNJournalBypass {
    # Disable USN Journal for current volume
    try {
        Write-Host "    [+] Disabling USN Journal..." -ForegroundColor Gray
        & fsutil usn deletejournal /D D: 2>$null
    } catch { }
}

function Invoke-BamDamBypass {
    # Disable Background Activity Monitor
    try {
        Write-Host "    [+] Disabling Bam/Dam..." -ForegroundColor Gray
        
        # Stop and disable services
        Stop-Service -Name "Bam" -Force -ErrorAction SilentlyContinue
        Set-Service -Name "Bam" -StartupType Disabled -ErrorAction SilentlyContinue
        
        # Registry modifications to disable tracking
        Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings" -Name "*" -Force -ErrorAction SilentlyContinue
        Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\dam\State\UserSettings" -Name "*" -Force -ErrorAction SilentlyContinue
        
        # Disable activity tracking
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 0 -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -Value 0 -ErrorAction SilentlyContinue
    } catch { }
}

function Invoke-EventLogBypass {
    # Comprehensive event log manipulation
    try {
        Write-Host "    [+] Clearing event logs..." -ForegroundColor Gray
        
        # Clear all relevant logs
        $logsToClear = @("Security", "System", "Application", "Windows PowerShell", "Microsoft-Windows-PowerShell/Operational")
        foreach ($log in $logsToClear) {
            try { 
                wevtutil cl $log 2>$null
            } catch { }
        }
        
        # Disable future logging
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger" -Name "Start" -Value 0 -ErrorAction SilentlyContinue
    } catch { }
}

function Invoke-PrefetchBypass {
    # Complete prefetch bypass
    try {
        Write-Host "    [+] Disabling prefetch..." -ForegroundColor Gray
        
        # Disable prefetch entirely
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" -Name "EnablePrefetcher" -Value 0 -ErrorAction SilentlyContinue
        
        # Clear existing prefetch files
        Remove-Item "C:\Windows\Prefetch\*" -Force -ErrorAction SilentlyContinue
    } catch { }
}

function Invoke-DirectStealthExecution {
    param([string]$FilePath)
    
    try {
        Write-Host "  [+] Launching Chrome with stealth..." -ForegroundColor Cyan
        
        # Method 1: WMI process creation (more stealthy)
        try {
            Write-Host "    [+] Attempting WMI launch..." -ForegroundColor Gray
            $process = [WmiClass]"\\localhost\root\cimv2:Win32_Process"
            $result = $process.Create($FilePath)
            if ($result.ReturnValue -eq 0) {
                Write-Host "    [✓] Chrome launched via WMI" -ForegroundColor Green
                Start-Sleep -Seconds 3
                return $true
            }
        } catch { }
        
        # Method 2: Standard process start with no window briefly
        Write-Host "    [+] Attempting direct launch..." -ForegroundColor Gray
        $process = Start-Process -FilePath $FilePath -WindowStyle Normal -PassThru
        if ($process -ne $null -and !$process.HasExited) {
            Write-Host "    [✓] Chrome launched directly" -ForegroundColor Green
            Start-Sleep -Seconds 3
            return $true
        }
        
        return $false
    }
    catch {
        Write-Host "    [-] Execution failed: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

function Invoke-CompleteEvidenceRemoval {
    Write-Host "  [+] Removing forensic evidence..." -ForegroundColor Cyan
    
    # Phase 1: File system evidence removal
    Invoke-FileSystemEvidenceRemoval
    
    # Phase 2: Registry evidence removal  
    Invoke-RegistryEvidenceRemoval
    
    # Phase 3: Memory evidence removal
    Invoke-MemoryEvidenceRemoval
    
    # Phase 4: Advanced forensic removal
    Invoke-AdvancedForensicRemoval
}

function Invoke-FileSystemEvidenceRemoval {
    # Wipe file system artifacts
    try {
        Write-Host "    [+] Cleaning file system artifacts..." -ForegroundColor Gray
        
        $pathsToClean = @(
            "$env:TEMP\*",
            "$env:USERPROFILE\AppData\Local\Temp\*",
            "$env:USERPROFILE\AppData\Roaming\Microsoft\Windows\Recent\*",
            "$env:USERPROFILE\AppData\Local\Microsoft\Windows\WebCache\*"
        )
        
        foreach ($path in $pathsToClean) {
            try {
                if (Test-Path $path) {
                    Remove-Item $path -Recurse -Force -ErrorAction SilentlyContinue
                }
            } catch { }
        }
        
        # Clear recycle bin
        Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    } catch { }
}

function Invoke-RegistryEvidenceRemoval {
    # Remove all registry traces
    try {
        Write-Host "    [+] Cleaning registry artifacts..." -ForegroundColor Gray
        
        $registryPaths = @(
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU",
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\RecentDocs",
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\TypedPaths"
        )
        
        foreach ($path in $registryPaths) {
            try {
                if (Test-Path $path) {
                    Remove-ItemProperty -Path $path -Name "*" -Force -ErrorAction SilentlyContinue
                }
            } catch { }
        }
    } catch { }
}

function Invoke-MemoryEvidenceRemoval {
    # Clear memory artifacts
    try {
        Write-Host "    [+] Cleaning memory artifacts..." -ForegroundColor Gray
        
        # Clear PowerShell history
        Remove-Item (Get-PSReadlineOption).HistorySavePath -Force -ErrorAction SilentlyContinue
        Clear-History
        
        # Force garbage collection
        [System.GC]::Collect()
        [System.GC]::WaitForPendingFinalizers()
        [System.GC]::Collect()
        
        # Clear clipboard
        Set-Clipboard -Value ""
    } catch { }
}

function Invoke-AdvancedForensicRemoval {
    # Advanced forensic artifact removal
    try {
        Write-Host "    [+] Advanced forensic cleanup..." -ForegroundColor Gray
        
        # Clear volume shadow copies if admin
        try {
            & vssadmin delete shadows /all /quiet 2>$null
        } catch { }
        
        # Clear DNS cache
        try {
            & ipconfig /flushdns 2>$null
        } catch { }
        
        # Clear recent files from registry
        try {
            Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\RunMRU" -Name "*" -ErrorAction SilentlyContinue
        } catch { }
    } catch { }
}

# MAIN EXECUTION WITH COMPLETE BYPASS
function Start-CompleteForensicBypass {
    Write-Host "=== COMPLETE WINDOWS FORENSIC BYPASS ===" -ForegroundColor Red
    Write-Host "WARNING: This uses advanced techniques that may affect system stability" -ForegroundColor Yellow
    
    $chromePath = "D:\chrome.exe"
    
    if (-not (Test-Path $chromePath)) {
        Write-Host "[-] Chrome.exe not found at D:\chrome.exe" -ForegroundColor Red
        Write-Host "[!] Please verify the file exists on your D: drive" -ForegroundColor Yellow
        return $false
    }
    
    Write-Host "[+] Chrome executable verified: $chromePath" -ForegroundColor Green
    
    Write-Host "[+] Initiating complete forensic bypass..." -ForegroundColor Green
    return Invoke-CompleteForensicBypass
}

# Execute with better error handling
try {
    Write-Host "`n=== STARTING FORENSIC BYPASS ===" -ForegroundColor Cyan
    $success = Start-CompleteForensicBypass
    if ($success) {
        Write-Host "`n[SUCCESS] Complete forensic bypass executed!" -ForegroundColor Green
        Write-Host "[INFO] Chrome should be running with minimal forensic traces" -ForegroundColor Cyan
    } else {
        Write-Host "`n[FAILED] Bypass incomplete or Chrome failed to launch" -ForegroundColor Red
    }
}
catch {
    Write-Host "`n[ERROR] Execution failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nScript execution finished." -ForegroundColor Gray