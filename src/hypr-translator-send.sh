#!/usr/bin/env bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
TRANSLATOR_BIN="${HYPR_TRANSLATOR_BIN:-${SCRIPT_DIR}/hypr-translator.sh}"
INPUT_FILE="/tmp/hypr_trans_input.txt"
TRIGGER_FILE="/tmp/hypr_trans_trigger"

# 1. Capturar la selección primaria (mouse/teclado)
selected_text=$(wl-paste --primary 2>/dev/null)

# 2. Si está vacío, no hacemos nada
if [[ -z "${selected_text// }" ]]; then
    exit 0
fi

# 3. Guardar el texto y crear el archivo "trigger" (señal)
echo "$selected_text" > "$INPUT_FILE"
touch "$TRIGGER_FILE"

# 4. Verificar si la ventana del traductor ya está abierta
# Buscamos el proceso de kitty que está ejecutando nuestro traductor.
# Esto es robusto y funciona tanto con el nombre .sh como con el binario instalado.
if ! pgrep -f "kitty.*hypr-translator" > /dev/null; then
    # Si NO está abierto, lo lanzamos por primera vez en segundo plano
    kitty --class hypr-translator -o window_padding_width=15 -e "$TRANSLATOR_BIN" &
else
    # Si YA está abierto, le decimos a Hyprland que le dé el foco
    hyprctl dispatch focuswindow 'class:^(hypr-translator)$'
fi