; Installateur Windows de Port-Mirabelle. Compile par construire_installateur.sh (defines : SOURCE, SORTIE, VERSION)
Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!include "WinVer.nsh"
!include "FileFunc.nsh"
!include "WordFunc.nsh"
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

Var Etat    ; "" : premiere installation ; maj, meme, recul : une version est deja la
Var Avant   ; numero de la version presente
Var Titre
Var Texte
Var Fin
Var Essais

!define MUI_ICON "${ICI}/icone.ico"
!define MUI_UNICON "${ICI}/icone.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${ICI}/cote.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "${ICI}/cote.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "${ICI}/entete.bmp"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "$Titre"
!define MUI_WELCOMEPAGE_TEXT "$Texte"
!define MUI_PAGE_CUSTOMFUNCTION_SHOW Accueil
!insertmacro MUI_PAGE_WELCOME
; en mise a jour, le dossier et les raccourcis sont ceux d'avant : rien a redemander
!define MUI_PAGE_CUSTOMFUNCTION_PRE SauterSiPresent
!insertmacro MUI_PAGE_DIRECTORY
!define MUI_PAGE_CUSTOMFUNCTION_PRE SauterSiPresent
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "C’est prêt"
!define MUI_FINISHPAGE_TEXT "$Fin"
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Lancer Port-Mirabelle"
!define MUI_FINISHPAGE_RUN_FUNCTION Lancer
!insertmacro MUI_PAGE_FINISH
!define MUI_UNCONFIRMPAGE_TEXT_TOP "Le jeu va être retiré de cet ordinateur. Tes parties sont gardées."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "French"

Function Lancer
  SetOutPath "$INSTDIR\jeu"
  ExecShell "open" "$INSTDIR\jeu\Port-Mirabelle.exe"
FunctionEnd

; jeu encore ouvert : Windows refuse d'ecrire dans son programme
!macro Fermer un
Function ${un}Fermer
  StrCpy $Essais 0
  encore:
  IfFileExists "$INSTDIR\jeu\Port-Mirabelle.exe" 0 libre
  ClearErrors
  FileOpen $0 "$INSTDIR\jeu\Port-Mirabelle.exe" a
  IfErrors 0 ferme
  IntOp $Essais $Essais + 1 ; le jeu met un instant a se fermer
  ${If} $Essais < 8
    Sleep 500
    Goto encore
  ${EndIf}
  MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "Port-Mirabelle est encore ouvert. Ferme-le, puis réessaie." /SD IDCANCEL IDRETRY encore
  SetErrorLevel 2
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
  ; la nouvelle version est copiee a cote, puis echangee : une copie ratee laisse l'ancienne intacte
  ; ces dossiers ne contiennent que le jeu : les parties sont dans AppData
  RMDir /r "$INSTDIR\jeu.neuf"
  RMDir /r "$INSTDIR\jeu.ancien"
  ClearErrors
  SetOutPath "$INSTDIR\jeu.neuf"
  File /r "${SOURCE}/*"
  IfErrors rate
  SetOutPath "$INSTDIR"
  ${If} ${FileExists} "$INSTDIR\jeu\*.*"
    Call Fermer ; il a pu etre rouvert pendant la copie
    ClearErrors
    Rename "$INSTDIR\jeu" "$INSTDIR\jeu.ancien"
    IfErrors rate
  ${EndIf}
  ClearErrors
  Rename "$INSTDIR\jeu.neuf" "$INSTDIR\jeu"
  IfErrors 0 echange
  Rename "$INSTDIR\jeu.ancien" "$INSTDIR\jeu"
  rate:
    SetOutPath "$INSTDIR"
    RMDir /r "$INSTDIR\jeu.neuf"
    MessageBox MB_ICONSTOP "Les fichiers n’ont pas pu être copiés. Vérifie la place libre sur le disque, ferme le jeu, puis recommence. Si une version était déjà installée, elle est intacte." /SD IDOK
    SetErrorLevel 2
    Abort
  echange:
  RMDir /r "$INSTDIR\jeu.ancien"
  SetOutPath "$INSTDIR\jeu" ; dossier de depart du raccourci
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

Function SauterSiPresent
  ${If} $Etat != ""
    Abort
  ${EndIf}
FunctionEnd

Function Accueil
  ${If} $Etat == "maj"
    GetDlgItem $0 $HWNDPARENT 1
    SendMessage $0 ${WM_SETTEXT} 0 "STR:&Mettre à jour"
  ${ElseIf} $Etat != ""
    GetDlgItem $0 $HWNDPARENT 1
    SendMessage $0 ${WM_SETTEXT} 0 "STR:&Réinstaller"
  ${EndIf}
FunctionEnd

; une version est-elle deja installee ? Le programme doit etre la : une cle seule est un reste
Function Reconnaitre
  StrCpy $Etat ""
  StrCpy $Titre "Bienvenue à Port-Mirabelle"
  StrCpy $Texte "Cet assistant installe le jeu sur ton ordinateur.$\r$\n$\r$\nClique sur Suivant pour continuer."
  StrCpy $Fin "Port-Mirabelle est installé. Tu le trouveras dans le menu Démarrer."
  ReadRegStr $Avant HKCU "${CLE}" "DisplayVersion"
  ; un arret en plein echange a pu laisser l'ancienne version de cote : on la remet
  ${IfNot} ${FileExists} "$INSTDIR\jeu\Port-Mirabelle.exe"
  ${AndIf} ${FileExists} "$INSTDIR\jeu.ancien\Port-Mirabelle.exe"
    RMDir /r "$INSTDIR\jeu"
    Rename "$INSTDIR\jeu.ancien" "$INSTDIR\jeu"
  ${EndIf}
  ${If} $Avant == ""
  ${OrIfNot} ${FileExists} "$INSTDIR\jeu\Port-Mirabelle.exe"
    Return
  ${EndIf}
  ${VersionCompare} "${VERSION}" "$Avant" $0
  ${If} $0 == 1
    StrCpy $Etat "maj"
    StrCpy $Titre "Mise à jour de Port-Mirabelle"
    StrCpy $Texte "La version $Avant est installée. Elle va passer à la version ${VERSION}.$\r$\n$\r$\nTes parties, ton personnage et tes réglages sont gardés.$\r$\n$\r$\nSi le jeu est ouvert, sauvegarde et ferme-le, puis clique sur Mettre à jour."
    StrCpy $Fin "Port-Mirabelle est à jour, en version ${VERSION}. Tes parties t’attendent."
  ${ElseIf} $0 == 0
    StrCpy $Etat "meme"
    StrCpy $Titre "Port-Mirabelle est déjà à jour"
    StrCpy $Texte "La version ${VERSION} est déjà installée.$\r$\n$\r$\nTu peux la réinstaller si le jeu ne démarre plus ou se comporte mal. Tes parties sont gardées."
    StrCpy $Fin "Port-Mirabelle est réinstallé, en version ${VERSION}."
  ${Else}
    StrCpy $Etat "recul"
    StrCpy $Titre "Une version plus récente est installée"
    StrCpy $Texte "La version $Avant est installée, et cet installateur contient la version ${VERSION}, plus ancienne.$\r$\n$\r$\nUne partie commencée avec la version récente pourrait mal se relire. Mieux vaut annuler, sauf si tu sais pourquoi tu reviens en arrière."
    StrCpy $Fin "Port-Mirabelle est revenu à la version ${VERSION}."
  ${EndIf}
  ${IfNot} ${FileExists} "$DESKTOP\Port-Mirabelle.lnk" ; retire du bureau : on ne l'y remet pas
    SectionSetFlags ${SecBureau} 0
  ${EndIf}
FunctionEnd

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "Port-Mirabelle demande un Windows 64 bits."
    Abort
  ${EndIf}
  ${IfNot} ${AtLeastWin10}
    MessageBox MB_ICONSTOP "Port-Mirabelle demande Windows 10 ou plus récent."
    Abort
  ${EndIf}
  System::Call 'kernel32::CreateMutexW(p 0, i 0, w "Port-Mirabelle-Installation") p .r1 ?e'
  Pop $0
  ${If} $0 = 183 ; deux installateurs ecriraient l'un sur l'autre
    MessageBox MB_ICONSTOP "L’installation de Port-Mirabelle est déjà ouverte." /SD IDOK
    Abort
  ${EndIf}
  Call Reconnaitre
  ${If} $Etat == "recul" ; sans fenetre, personne ne peut confirmer un retour en arriere
  ${AndIf} ${Silent}
    SetErrorLevel 3
    Abort
  ${EndIf}
FunctionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecJeu} "Le jeu complet, avec les voix et la musique."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecBureau} "Pour lancer le jeu depuis le bureau."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Section "Uninstall"
  Call un.Fermer
  SetOutPath "$TEMP"
  RMDir /r "$INSTDIR\jeu"
  RMDir /r "$INSTDIR\jeu.neuf"
  RMDir /r "$INSTDIR\jeu.ancien"
  Delete "$INSTDIR\Désinstaller.exe"
  RMDir "$INSTDIR" ; seulement s'il est vide
  Delete "$SMPROGRAMS\Port-Mirabelle.lnk"
  Delete "$DESKTOP\Port-Mirabelle.lnk"
  DeleteRegKey HKCU "${CLE}"
  DeleteRegKey HKCU "Software\Port-Mirabelle"
SectionEnd
