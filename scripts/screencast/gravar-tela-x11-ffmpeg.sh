#!/bin/bash

# Verifica se os comandos necessários estão disponíveis
for cmd in ffmpeg zenity xrandr; do
    if ! command -v "$cmd" &>/dev/null; then
        zenity --error --text="O comando '$cmd' não está instalado."
        exit 1
    fi
done

# Verifica se está no X11
if [ "$XDG_SESSION_TYPE" != "x11" ]; then
    zenity --error --text="Esse script só funciona no X11.\nSessão atual: $XDG_SESSION_TYPE"
    exit 1
fi

# Pede o nome do arquivo
ARQUIVO=$(zenity --entry \
    --title="Gravar Tela (X11)" \
    --text="Digite o nome do arquivo (sem extensão):" \
    --entry-text="gravacao")

# Sai se estiver vazio ou cancelado
[ -z "$ARQUIVO" ] && exit

# Resolução fixa (mais estável nesse hardware)
RESOLUCAO="1366x768"

# Aviso antes de começar
zenity --info \
    --title="Gravação iniciando" \
    --text="A gravação vai começar agora.\n\nPressione Ctrl+C no terminal para encerrar."

# Gravação
ffmpeg \
  -video_size "$RESOLUCAO" \
  -framerate 15 \
  -f x11grab -i "$DISPLAY" \
  -f pulse -i default \
  -af "bass=g=9:frequency=80, treble=g=2" \
  -c:v libx264 \
    -preset ultrafast \
    -crf 28 \
    -pix_fmt yuv420p \
    -g 15 \
    -movflags +faststart \
  -c:a libmp3lame -b:a 128k \
  -r 15 \
  "${ARQUIVO}.mkv"

