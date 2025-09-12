@echo off
echo ================================
echo   Flutter Wireless Connect Tool
echo ================================
echo.

:: Telefon IP adresini sor
set /p PHONE_IP=Telefonunun Wi-Fi IP adresini gir (örn: 192.168.1.45):

echo.
echo [1] Telefonu TCP/IP moduna aliniyor...
adb tcpip 5555

echo.
echo [2] USB kablosunu cikar ve Enter'a bas.
pause >nul

echo.
echo [3] Telefona baglaniyor: %PHONE_IP%:5555
adb connect %PHONE_IP%:5555

echo.
echo [4] Flutter cihazlarini listeliyoruz...
flutter devices

echo.
echo Baglanti islemi tamamlandi!
pause
