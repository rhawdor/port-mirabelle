; Installateur Windows de Port-Mirabelle. Compile par construire_installateur.sh (defines : SOURCE, SORTIE, VERSION)
Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!include "WinVer.nsh"
!include "FileFunc.nsh"
!define NOM "Port-Mirabelle"
!define CLE "Software\Microsoft\Windows\CurrentVersion\Uninstall\Port-Mirabelle"
Name "${NOM}"
OutFile "${SORTIE}"
RequestExecutionLevel user ; installation pour la personne connectee, sans mot de passe administrateur
InstallDir "$LOCALAPPDATA\Programs\Port-Mirabelle"
InstallDirRegKey HKCU "Software\Port-Mirabelle" "Dossier"
SetCompressor /SOLID lzma
SetCompressorDictSize 32
BrandingText "${NOM} ${VERSION}"
ManifestDPIAware true
VIProductVersion "${VERSION}.0.0"
VIAddVersionKey /LANG=1036 "ProductName" "${NOM}"
VIAddVersionKey /LANG=1036 "FileDescription" "Installation de ${NOM}"
VIAddVersionKey /LANG=1036 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=1036 "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=1036 "LegalCopyright" "${NOM}"

!define MUI_ICON "${ICI}/icone.ico"
!define MUI_UNICON "${ICI}/icone.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${ICI}/cote.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "${ICI}/cote.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "${ICI}/entete.bmp"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Bienvenue à Port-Mirabelle"
!define MUI_WELCOMEPAGE_TEXT "Cet assistant installe le jeu sur ton ordinateur.$\r$\n$\r$\nSi une version précédente est installée, ferme-la d’abord : elle sera remplacée et tes parties seront gardées.$\r$\n$\r$\nClique sur Suivant pour continuer."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "C’est prêt"
!define MUI_FINISHPAGE_TEXT "Port-Mirabelle est installé. Tu le trouveras dans le menu Démarrer."
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Lancer Port-Mirabelle"
!define MUI_FINISHPAGE_RUN_FUNCTION Lancer
!insertmacro MUI_PAGE_FINISH
!define MUI_UNCONFIRMPAGE_TEXT_TOP "Le jeu va être retiré de cet ordinateur. Tes parties sont gardées."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "French"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "Port-Mirabelle demande un Windows 64 bits."
    Abort
  ${EndIf}
  ${IfNot} ${AtLeastWin10}
    MessageBox MB_ICONSTOP "Port-Mirabelle demande Windows 10 ou plus récent."
    Abort
  ${EndIf}
FunctionEnd

Function Lancer
  SetOutPath "$INSTDIR\jeu"
  ExecShell "open" "$INSTDIR\jeu\Port-Mirabelle.exe"
FunctionEnd

; jeu encore ouvert : Windows refuse d'ecrire dans son programme
!macro Fermer un
Function ${un}Fermer
  encore:
  IfFileExists "$INSTDIR\jeu\Port-Mirabelle.exe" 0 libre
  ClearErrors
  FileOpen $0 "$INSTDIR\jeu\Port-Mirabelle.exe" a
  IfErrors 0 ferme
  MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "Port-Mirabelle est encore ouvert. Ferme-le, puis réessaie." /SD IDCANCEL IDRETRY encore
  Abort
  ferme:
  FileClose $0
  libre:
FunctionEnd
!macroend
!insertmacro Fermer ""
!insertmacro Fermer "un."

Section "Le jeu" SecJeu
  SectionIn RO
  Call Fermer
  RMDir /r "$INSTDIR\jeu" ; ne contient que le jeu : les parties sont dans AppData
  SetOutPath "$INSTDIR\jeu"
  File /r "${SOURCE}/*"
  IfErrors 0 +3
    MessageBox MB_ICONSTOP "Certains fichiers n’ont pas pu être copiés. Vérifie la place libre sur le disque, puis recommence."
    Abort
  CreateDirectory "$SMPROGRAMS"
  CreateShortcut "$SMPROGRAMS\Port-Mirabelle.lnk" "$INSTDIR\jeu\Port-Mirabelle.exe" "" "$INSTDIR\jeu\icone.ico" 0
  WriteUninstaller "$INSTDIR\Désinstaller.exe"
  WriteRegStr HKCU "Software\Port-Mirabelle" "Dossier" "$INSTDIR"
  WriteRegStr HKCU "${CLE}" "DisplayName" "Port-Mirabelle"
  WriteRegStr HKCU "${CLE}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${CLE}" "DisplayIcon" "$INSTDIR\jeu\icone.ico"
  WriteRegStr HKCU "${CLE}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${CLE}" "UninstallString" '"$INSTDIR\Désinstaller.exe"'
  WriteRegStr HKCU "${CLE}" "QuietUninstallString" '"$INSTDIR\Désinstaller.exe" /S'
  WriteRegDWORD HKCU "${CLE}" "NoModify" 1
  WriteRegDWORD HKCU "${CLE}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${CLE}" "EstimatedSize" "$0"
SectionEnd

Section "Raccourci sur le bureau" SecBureau
  SetOutPath "$INSTDIR\jeu" ; dossier de depart du raccourci
  CreateShortcut "$DESKTOP\Port-Mirabelle.lnk" "$INSTDIR\jeu\Port-Mirabelle.exe" "" "$INSTDIR\jeu\icone.ico" 0
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecJeu} "Le jeu complet, avec les voix et la musique."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecBureau} "Pour lancer le jeu depuis le bureau."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Section "Uninstall"
  Call un.Fermer
  SetOutPath "$TEMP"
  RMDir /r "$INSTDIR\jeu"
  Delete "$INSTDIR\Désinstaller.exe"
  RMDir "$INSTDIR" ; seulement s'il est vide
  Delete "$SMPROGRAMS\Port-Mirabelle.lnk"
  Delete "$DESKTOP\Port-Mirabelle.lnk"
  DeleteRegKey HKCU "${CLE}"
  DeleteRegKey HKCU "Software\Port-Mirabelle"
SectionEnd
