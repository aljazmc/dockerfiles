#!/bin/bash
set -e

DIR="${1:?usage: makeexe.sh <directory> <executable in the directory> <output.exe>}"
RUN="${2:?usage: makeexe.sh <directory> <executable in the directory> <output.exe>}"
OUT="${3:?usage: makeexe.sh <directory> <executable in the directory> <output.exe>}"
NSI="$(mktemp --suffix=.nsi)"

cat <<EOF > "$NSI"
Unicode true
SetCompressor /SOLID lzma
RequestExecutionLevel user
SilentInstall silent
Name "$(basename "$OUT" .exe)"
OutFile "$OUT"
!include FileFunc.nsh

Section
    InitPluginsDir
    SetOutPath "\$PLUGINSDIR\\app"
    File /r "$DIR/*"
    \${GetParameters} \$0
    ExecWait '"\$PLUGINSDIR\\app\\$RUN" \$0' \$1
    SetOutPath "\$TEMP"
    StrCpy \$2 0
    retry:
        RMDir /r "\$PLUGINSDIR\\app"
        IfFileExists "\$PLUGINSDIR\\app" 0 done
        IntOp \$2 \$2 + 1
        IntCmp \$2 50 done
        Sleep 100
        Goto retry
    done:
    SetErrorLevel \$1
SectionEnd
EOF
makensis -NOCD -V2 "$NSI"
rm "$NSI"
