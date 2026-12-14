# Recompila libusb100 / libuvc / libUVCCamera / libjpeg-turbo1500 desde native/jni
# y copia las .so a src/main/jniLibs. Solo hace falta si se cambia el código nativo.
#
#   powershell -ExecutionPolicy Bypass -File packages\uvccamera\android\native\build_native.ps1
#
# ndk-build no admite espacios en las rutas ("Flutter projects"), así que se
# compila en una copia dentro de %TEMP%.

$ErrorActionPreference = 'Stop'

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$jniLibs = Join-Path $here '..\src\main\jniLibs'

$ndk = $env:ANDROID_NDK_HOME
if (-not $ndk) {
    $sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
    $ndk = Get-ChildItem (Join-Path $sdk 'ndk') -Directory | Sort-Object Name | Select-Object -Last 1 -ExpandProperty FullName
}
if (-not $ndk) { throw 'No se encontró el NDK (instálalo desde el SDK Manager o define ANDROID_NDK_HOME)' }
Write-Host "NDK: $ndk"

$work = Join-Path ([System.IO.Path]::GetTempPath()) 'vtq-uvccamera-native'
if ($work -match ' ') { throw "La carpeta temporal tiene espacios: $work" }
if (Test-Path $work) { Remove-Item -Recurse -Force $work }
New-Item -ItemType Directory $work | Out-Null
Copy-Item -Recurse (Join-Path $here 'jni') (Join-Path $work 'jni')

& (Join-Path $ndk 'ndk-build.cmd') -C $work `
    "NDK_PROJECT_PATH=$work" `
    "APP_BUILD_SCRIPT=$work\jni\Android.mk" `
    "NDK_APPLICATION_MK=$work\jni\Application.mk" `
    -j 8
if ($LASTEXITCODE -ne 0) { throw "ndk-build falló ($LASTEXITCODE)" }

foreach ($abi in 'armeabi-v7a', 'arm64-v8a') {
    $dst = Join-Path $jniLibs $abi
    New-Item -ItemType Directory -Force $dst | Out-Null
    Copy-Item (Join-Path $work "libs\$abi\*.so") $dst -Force
}
Get-ChildItem -Recurse $jniLibs -Filter *.so | Select-Object FullName, Length
