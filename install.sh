#!/usr/bin/env bash
set -euo pipefail

# Colores para una salida bonita en la terminal (estilo HyDE)
GREEN="\e[1;32m"
BLUE="\e[1;34m"
YELLOW="\e[1;33m"
CYAN="\e[1;36m"
RED="\e[1;31m"
ENDCOLOR="\e[0m"

# Resolver la raíz del repositorio de forma relativa al propio install.sh
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
if [[ -f "${SCRIPT_DIR}/src/hypr-translator.sh" ]]; then
    REPO_ROOT="$SCRIPT_DIR"
elif [[ -f "${SCRIPT_DIR}/hypr-translator.sh" ]]; then
    REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd -P)"
else
    echo -e "${RED}❌ Error: No se encontró src/hypr-translator.sh relativo a ${SCRIPT_DIR}${ENDCOLOR}"
    exit 1
fi

SRC_DIR="${REPO_ROOT}/src"
BIN_DIR="${HOME}/.local/bin"

echo -e "${BLUE}🚀 Iniciando la instalación de hypr-translator (repo: ${REPO_ROOT})...${ENDCOLOR}"
echo ""

# ==============================================================================
# 1. Crear el directorio de binarios locales si no existe
# ==============================================================================
mkdir -p "$BIN_DIR"

# ==============================================================================
# 2. Copiar los scripts y dar permisos
# ==============================================================================
echo -e "${CYAN}📁 Copiando scripts desde ${SRC_DIR} a ${BIN_DIR}...${ENDCOLOR}"

if [[ ! -f "${SRC_DIR}/hypr-translator.sh" ]]; then
    echo -e "${RED}❌ Error: No se encontró ${SRC_DIR}/hypr-translator.sh${ENDCOLOR}"
    exit 1
fi

if [[ ! -f "${SRC_DIR}/hypr-translator-send.sh" ]]; then
    echo -e "${RED}❌ Error: No se encontró ${SRC_DIR}/hypr-translator-send.sh${ENDCOLOR}"
    exit 1
fi

cp "${SRC_DIR}/hypr-translator.sh" "${BIN_DIR}/hypr-translator"
cp "${SRC_DIR}/hypr-translator-send.sh" "${BIN_DIR}/hypr-translator-send"

# Apuntar el binario instalado a su par en ~/.local/bin (si no se sobrescribe HYPR_TRANSLATOR_BIN)
sed -i "s|TRANSLATOR_BIN=\"\${HYPR_TRANSLATOR_BIN:-\${SCRIPT_DIR}/hypr-translator.sh}\"|TRANSLATOR_BIN=\"\${HYPR_TRANSLATOR_BIN:-${BIN_DIR}/hypr-translator}\"|" \
    "${BIN_DIR}/hypr-translator-send"

chmod +x "${BIN_DIR}/hypr-translator" "${BIN_DIR}/hypr-translator-send"

echo -e "${GREEN}✅ Scripts instalados en ${BIN_DIR}${ENDCOLOR}"
echo ""

# ==============================================================================
# 3. Configuración de Window Rules (Lua - Sintaxis oficial Hyprland)
# ==============================================================================
HYPR_WINDOWRULES="${HOME}/.config/hypr/window_rules.lua"

if [[ -f "$HYPR_WINDOWRULES" ]]; then
    if grep -q "hypr-translator" "$HYPR_WINDOWRULES"; then
        echo -e "${YELLOW}⚠️  Ya se detectó configuración previa en window_rules.lua. No se modificará.${ENDCOLOR}"
    else
        echo -e "${CYAN}📝 Añadiendo reglas de ventana a window_rules.lua...${ENDCOLOR}"

        cat << 'EOF' >> "$HYPR_WINDOWRULES"

-- =========================================================================
-- REGLAS DE VENTANA - HYPRLAND TRANSLATOR
-- Sintaxis oficial: https://wiki.hypr.land/configuring/core/rules/window-rules/
-- =========================================================================

hl.window_rule({
    name              = "hypr-translator",
    match             = { class = "hypr-translator" },
    size              = { 650, 400 },
    move              = { "100%-w-20", "20" },
    no_initial_focus  = true,
    no_anim           = true,
})

-- ----------------------------------------
EOF
        echo -e "${GREEN}✅ Window Rules inyectadas con éxito en window_rules.lua${ENDCOLOR}"
    fi
else
    echo -e "${YELLOW}⚠️  No se encontró window_rules.lua en ${HOME}/.config/hypr/${ENDCOLOR}"
    echo -e "${YELLOW}   Puedes agregar las reglas manualmente o crear el archivo.${ENDCOLOR}"
fi

echo ""

# ==============================================================================
# 4. Configuración de Keybindings (Lua)
# ==============================================================================
HYPR_KEYBINDINGS="${HOME}/.config/hypr/keybindings.lua"

if [[ -f "$HYPR_KEYBINDINGS" ]]; then
    if grep -q "hypr-translator" "$HYPR_KEYBINDINGS"; then
        echo -e "${YELLOW}⚠️  Ya se detectó configuración previa en keybindings.lua. No se modificará.${ENDCOLOR}"
    else
        echo -e "${CYAN}📝 Añadiendo atajos de teclado a keybindings.lua...${ENDCOLOR}"

        cat << 'EOF' >> "$HYPR_KEYBINDINGS"

-- =========================================================================
-- ATAJOS DE TECLADO - HYPRLAND TRANSLATOR
-- =========================================================================

-- 1. Abrir el traductor manualmente en modo espera (Opcional)
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd("kitty --class hypr-translator -o window_padding_width=15 -e $HOME/.local/bin/hypr-translator"))

-- 2. ENVIAR la selección actual al traductor y enfocarlo (¡Atajo principal!)
hl.bind(mainMod .. " + semicolon", hl.dsp.exec_cmd("$HOME/.local/bin/hypr-translator-send"))

-- 3. Atajo para reproducir audio de la última traducción
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("$HOME/.local/bin/hypr-translator --play"))

-- ----------------------------------------
EOF
        echo -e "${GREEN}✅ Keybindings inyectados con éxito en keybindings.lua${ENDCOLOR}"
    fi
else
    echo -e "${YELLOW}⚠️  No se encontró keybindings.lua en ${HOME}/.config/hypr/${ENDCOLOR}"
    echo -e "${YELLOW}   Puedes agregar los atajos manualmente o crear el archivo.${ENDCOLOR}"
fi

echo ""
echo -e "${GREEN}🎉 ¡Instalación completada!${ENDCOLOR}"
echo ""
echo -e "${CYAN}📋 Resumen:${ENDCOLOR}"
echo -e "  • Repositorio origen: ${GREEN}${REPO_ROOT}${ENDCOLOR}"
echo -e "  • Scripts instalados en: ${GREEN}${BIN_DIR}${ENDCOLOR}"
echo -e "  • Atajo principal: ${GREEN}Super + ;${ENDCOLOR} (enviar selección al traductor)"
echo -e "  • Atajo audio: ${GREEN}Super + Shift + L${ENDCOLOR} (reproducir última traducción)"
echo -e "  • Atajo manual: ${GREEN}Super + Alt + T${ENDCOLOR} (abrir traductor en modo espera)"
echo ""
echo -e "${YELLOW}⚠️  Recuerda recargar Hyprland (Super + Shift + C) para aplicar los cambios.${ENDCOLOR}"