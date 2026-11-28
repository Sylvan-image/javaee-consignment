# check-env.ps1 - Java EE 课程项目环境体检
# 用法: powershell -NoProfile -ExecutionPolicy Bypass -File .\check-env.ps1
# 说明: 只做只读检查, 不修改任何系统设置

$ErrorActionPreference = 'SilentlyContinue'
$script:issues = @()

function Section($title) {
    Write-Host ''
    Write-Host ('== ' + $title + ' ==') -ForegroundColor Cyan
}

function Ok($msg)   { Write-Host ('  [OK]   ' + $msg) -ForegroundColor Green }
function Warn($msg) { Write-Host ('  [WARN] ' + $msg) -ForegroundColor Yellow; $script:issues += $msg }
function Bad($msg)  { Write-Host ('  [FAIL] ' + $msg) -ForegroundColor Red;    $script:issues += $msg }
function Info($msg) { Write-Host ('         ' + $msg) -ForegroundColor Gray }

function Test-TcpPort($port) {
    $netstat = (netstat -ano 2>$null) -join "`n"
    return ($netstat -match (':' + $port + '\s+.*LISTENING'))
}

Write-Host '=============================================='
Write-Host ' Java EE 课程项目 环境体检'
Write-Host (' 时间: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
Write-Host '=============================================='

# ---------- 1. 操作系统与 PowerShell ----------
Section '1. 操作系统 / PowerShell'
Info ('OS: ' + [System.Environment]::OSVersion.VersionString)
Info ('PowerShell: ' + $PSVersionTable.PSVersion.ToString())
Info ('计算机名: ' + $env:COMPUTERNAME + '    用户: ' + $env:USERNAME)

# ---------- 2. JDK ----------
Section '2. JDK'
$javaHome = $env:JAVA_HOME
if ([string]::IsNullOrWhiteSpace($javaHome)) {
    Bad 'JAVA_HOME 未设置'
} elseif (-not (Test-Path $javaHome)) {
    Bad ('JAVA_HOME 指向的目录不存在: ' + $javaHome)
    Info '请在 系统属性 -> 环境变量 中改正为 JDK 的安装目录'
} else {
    Ok ('JAVA_HOME = ' + $javaHome)
}

$javaExe = Join-Path $javaHome 'bin\java.exe'
if (Test-Path $javaExe) {
    $verLine = (& $javaExe -version 2>&1) | Select-Object -First 1
    Info ('java -version: ' + $verLine)
    if ("$verLine" -match '"(?<v>\d+)') {
        $major = [int]$Matches['v']
        if ($major -eq 8 -or $major -eq 11 -or $major -eq 17 -or $major -eq 21) {
            Ok ('JDK 主版本 ' + $major + ' 可用于 SSM (Spring 5 + Tomcat 9)')
        } else {
            Warn ('JDK 主版本 ' + $major + ' 不在推荐范围 8/11/17/21')
        }
    }
} else {
    Bad ('找不到 java.exe: ' + $javaExe)
}

$javacCmd = Get-Command javac -ErrorAction SilentlyContinue
if ($javacCmd) {
    $jc = (& javac -version 2>&1) | Select-Object -First 1
    Info ('javac -version: ' + $jc)
    Ok 'javac 在 PATH 中 (IDEA 内编译也需要)'
} else {
    Warn 'javac 不在 PATH 中 (不影响 IDEA 内构建, 但不利于命令行验证)'
}

# ---------- 3. Maven ----------
Section '3. Maven'
$mvnCmd = Get-Command mvn -ErrorAction SilentlyContinue
if ($mvnCmd) {
    $mv = (& mvn -v 2>&1) | Select-Object -First 1
    Ok ('mvn 可用: ' + $mv)
    Info ('路径: ' + $mvnCmd.Source)
} else {
    Warn '命令行没有独立 mvn, 使用 IDEA 内置 Maven 即可 (File -> Settings -> Build Tools -> Maven)'
}

$m2 = Join-Path $env:USERPROFILE '.m2\repository'
if (Test-Path $m2) {
    Ok ('本地仓库存在: ' + $m2)
} else {
    Info ('本地仓库尚未创建 (首次构建时自动生成): ' + $m2)
}

# ---------- 4. Tomcat ----------
Section '4. Tomcat'
$catalina = $env:CATALINA_HOME
if ($catalina -and (Test-Path $catalina)) {
    Ok ('CATALINA_HOME = ' + $catalina)
    $verBat = Join-Path $catalina 'bin\version.bat'
    if (Test-Path $verBat) {
        $tver = (& cmd /c "`"$verBat`"" 2>&1) | Select-String 'Server version' | Select-Object -First 1
        Info ('version: ' + $tver)
    }
} else {
    Warn '未设置 CATALINA_HOME, 使用 IDEA 内置 Tomcat 运行即可'
    Info '检查 IDEA: Run -> Edit Configurations -> + -> Tomcat Server -> Local'
}

# ---------- 5. MySQL ----------
Section '5. MySQL'
$svc = Get-Service | Where-Object { $_.Name -like 'MySQL*' }
if ($svc) {
    foreach ($s in $svc) {
        if ($s.Status -eq 'Running') { Ok ('服务 ' + $s.Name + ' 正在运行') }
        else { Warn ('服务 ' + $s.Name + ' 状态: ' + $s.Status) }
    }
} else {
    Bad '没有找到 MySQL 服务'
}

if (Test-TcpPort 3306) { Ok '3306 端口正在监听' } else { Warn '3306 未监听 (MySQL 未启动或端口非默认)' }

$mysqlCmd = Get-Command mysql -ErrorAction SilentlyContinue
if ($mysqlCmd) {
    $mver = (& mysql --version 2>&1) | Select-Object -First 1
    Info ('客户端: ' + $mver)
} else {
    Info 'mysql 客户端不在 PATH (可用 Navicat 或 IDEA Database 面板代替)'
}

# ---------- 6. 其他工具 ----------
Section '6. 其他工具'
foreach ($t in @(@('git','--version'), @('node','-v'), @('python','--version'))) {
    $c = Get-Command $t[0] -ErrorAction SilentlyContinue
    if ($c) {
        $v = (& $t[0] $t[1] 2>&1) | Select-Object -First 1
        Info ($t[0] + ': ' + $v)
    } else {
        Info ($t[0] + ': 未安装')
    }
}

# ---------- 7. 端口占用 ----------
Section '7. 端口检查'
foreach ($p in @(8080, 3306, 50086)) {
    if (Test-TcpPort $p) { Info ("${p}: 已被占用/正在监听") } else { Info ("${p}: 空闲") }
}

# ---------- 8. 结论 ----------
Section '8. 结论'
if ($script:issues.Count -eq 0) {
    Ok '未发现阻塞问题, 可以进入下一阶段'
} else {
    Write-Host ('  [WARN] 共发现 ' + $script:issues.Count + ' 个待处理项:') -ForegroundColor Yellow
    $i = 1
    foreach ($x in $script:issues) {
        Write-Host ('    ' + $i + '. ' + $x) -ForegroundColor Yellow
        $i++
    }
}
Write-Host ''
Write-Host '版本组合红线: Spring 5.x + javax.servlet + Tomcat 9; Spring 6.x + jakarta + Tomcat 10.1+'
Write-Host '三处 JDK 主版本必须一致: IDEA Project SDK / pom compiler target / Tomcat JVM'
Write-Host ''
