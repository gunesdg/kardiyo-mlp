@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set "LOG=%~dp0build_log.txt"
echo Kardiyo MLP APK derleniyor... Bu pencere bitince kendiliginden kapanir.
echo === Derleme %date% %time% === > "%LOG%"

rem Flutter'i TAM YOLUYLA bul; "flutter" adiyla tirnak icinde cagirmak
rem flutter.bat'in kendi klasorunu yanlis hesaplamasina yol aciyor.
set "FLUTTER="
for /f "delims=" %%F in ('where flutter.bat 2^>nul') do if not defined FLUTTER set "FLUTTER=%%~fF"
if not defined FLUTTER if exist "C:\src\flutter\bin\flutter.bat" set "FLUTTER=C:\src\flutter\bin\flutter.bat"
if not defined FLUTTER (
  echo HATA: flutter.bat bulunamadi >> "%LOG%"
  goto :end
)
echo FLUTTER=%FLUTTER% >> "%LOG%"
call "%FLUTTER%" --version >> "%LOG%" 2>&1

if not exist "android\app\build.gradle" if not exist "android\app\build.gradle.kts" (
  echo === flutter create === >> "%LOG%"
  call "%FLUTTER%" create --org com.yzmt --project-name kardiyo_mlp --platforms android . >> "%LOG%" 2>&1
  powershell -NoProfile -Command "(Get-Content 'android\app\src\main\AndroidManifest.xml' -Raw) -replace 'android:label=\"kardiyo_mlp\"','android:label=\"Kardiyo MLP\"' | Set-Content -Encoding UTF8 'android\app\src\main\AndroidManifest.xml'" >> "%LOG%" 2>&1
  if exist "test\widget_test.dart" del "test\widget_test.dart"
)

echo === flutter pub get === >> "%LOG%"
call "%FLUTTER%" pub get >> "%LOG%" 2>&1

echo === flutter analyze === >> "%LOG%"
call "%FLUTTER%" analyze --no-fatal-infos --no-fatal-warnings >> "%LOG%" 2>&1

echo === flutter test === >> "%LOG%"
call "%FLUTTER%" test >> "%LOG%" 2>&1

echo === flutter build apk === >> "%LOG%"
call "%FLUTTER%" build apk --release >> "%LOG%" 2>&1
if exist "build\app\outputs\flutter-apk\app-release.apk" (
  copy /y "build\app\outputs\flutter-apk\app-release.apk" "Kardiyo-MLP.apk" >nul
  echo SONUC: APK HAZIR >> "%LOG%"
) else (
  echo SONUC: APK OLUSMADI >> "%LOG%"
)

:end
echo === Bitti %date% %time% === >> "%LOG%"
endlocal
