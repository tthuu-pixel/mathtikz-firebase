; Bộ cài MATHTIKZ cho Windows.
; Không chứa mã web: tạo biểu tượng mở https://tthuu-pixel.github.io/mathtikz-firebase/
; trong cửa sổ ứng dụng riêng của Edge (hoặc Chrome), dùng chung hồ sơ trình duyệt
; nên đăng nhập Google và "Đồng bộ kho-tikz" chạy như trên web, web cập nhật là app cập nhật theo.
; Build: makensis cai-dat-windows/mathtikz.nsi  ->  cai-dat-windows/MATHTIKZ-Setup.exe

Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"

!define TEN "MATHTIKZ"
!define PHIEN_BAN "1.1.0"
!define DIA_CHI "https://tthuu-pixel.github.io/mathtikz-firebase/"
!define KHOA_GO "Software\Microsoft\Windows\CurrentVersion\Uninstall\MATHTIKZ"

Name "${TEN}"
OutFile "MATHTIKZ-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\MATHTIKZ"
RequestExecutionLevel user
SetCompressor /SOLID lzma
BrandingText "${TEN} ${PHIEN_BAN}"

VIProductVersion "${PHIEN_BAN}.0"
VIAddVersionKey "ProductName" "${TEN}"
VIAddVersionKey "FileDescription" "Cài đặt ${TEN} - Dữ liệu Hình TikZ"
VIAddVersionKey "FileVersion" "${PHIEN_BAN}"
VIAddVersionKey "ProductVersion" "${PHIEN_BAN}"
VIAddVersionKey "LegalCopyright" "${TEN}"

!define MUI_ICON "mathtikz.ico"
!define MUI_UNICON "mathtikz.ico"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Mở ${TEN} ngay"
!define MUI_FINISHPAGE_RUN_FUNCTION MoUngDung

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Vietnamese"

Var TrinhDuyet

; Tìm Edge, rồi Chrome (đường dẫn đăng ký trong App Paths hoặc thư mục cài mặc định).
Function TimTrinhDuyet
  StrCpy $TrinhDuyet ""
  ReadRegStr $0 HKLM "Software\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe" ""
  ${If} $0 == ""
    ReadRegStr $0 HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe" ""
  ${EndIf}
  ${If} $0 == ""
  ${AndIf} ${FileExists} "$PROGRAMFILES32\Microsoft\Edge\Application\msedge.exe"
    StrCpy $0 "$PROGRAMFILES32\Microsoft\Edge\Application\msedge.exe"
  ${EndIf}
  ${If} $0 == ""
  ${AndIf} ${FileExists} "$PROGRAMFILES64\Microsoft\Edge\Application\msedge.exe"
    StrCpy $0 "$PROGRAMFILES64\Microsoft\Edge\Application\msedge.exe"
  ${EndIf}
  ${If} $0 == ""
    ReadRegStr $0 HKLM "Software\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe" ""
  ${EndIf}
  ${If} $0 == ""
    ReadRegStr $0 HKCU "Software\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe" ""
  ${EndIf}
  ${If} $0 != ""
  ${AndIf} ${FileExists} $0
    StrCpy $TrinhDuyet $0
  ${EndIf}
FunctionEnd

!macro TaoLoiTat DUONG
  ${If} $TrinhDuyet != ""
    CreateShortCut "${DUONG}" "$TrinhDuyet" '--app="${DIA_CHI}"' "$INSTDIR\mathtikz.ico" 0 SW_SHOWNORMAL "" "${TEN} - Dữ liệu Hình TikZ"
  ${Else}
    ; Không có Edge/Chrome: mở bằng trình duyệt mặc định.
    CreateShortCut "${DUONG}" "$WINDIR\explorer.exe" '"${DIA_CHI}"' "$INSTDIR\mathtikz.ico" 0 SW_SHOWNORMAL "" "${TEN} - Dữ liệu Hình TikZ"
  ${EndIf}
!macroend

Function MoUngDung
  ExecShell "" "$INSTDIR\${TEN}.lnk"
FunctionEnd

Section "Cài đặt"
  SetOutPath "$INSTDIR"
  File "mathtikz.ico"
  Call TimTrinhDuyet
  !insertmacro TaoLoiTat "$INSTDIR\${TEN}.lnk"
  !insertmacro TaoLoiTat "$DESKTOP\${TEN}.lnk"
  CreateDirectory "$SMPROGRAMS\${TEN}"
  !insertmacro TaoLoiTat "$SMPROGRAMS\${TEN}\${TEN}.lnk"
  CreateShortCut "$SMPROGRAMS\${TEN}\Gỡ cài đặt ${TEN}.lnk" "$INSTDIR\go-cai-dat.exe"
  WriteUninstaller "$INSTDIR\go-cai-dat.exe"
  WriteRegStr HKCU "${KHOA_GO}" "DisplayName" "${TEN}"
  WriteRegStr HKCU "${KHOA_GO}" "DisplayVersion" "${PHIEN_BAN}"
  WriteRegStr HKCU "${KHOA_GO}" "Publisher" "${TEN}"
  WriteRegStr HKCU "${KHOA_GO}" "DisplayIcon" "$INSTDIR\mathtikz.ico"
  WriteRegStr HKCU "${KHOA_GO}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${KHOA_GO}" "UninstallString" '"$INSTDIR\go-cai-dat.exe"'
  WriteRegDWORD HKCU "${KHOA_GO}" "NoModify" 1
  WriteRegDWORD HKCU "${KHOA_GO}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\${TEN}.lnk"
  Delete "$SMPROGRAMS\${TEN}\${TEN}.lnk"
  Delete "$SMPROGRAMS\${TEN}\Gỡ cài đặt ${TEN}.lnk"
  RMDir "$SMPROGRAMS\${TEN}"
  Delete "$INSTDIR\${TEN}.lnk"
  Delete "$INSTDIR\mathtikz.ico"
  Delete "$INSTDIR\go-cai-dat.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${KHOA_GO}"
SectionEnd
