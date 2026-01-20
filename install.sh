#!/bin/bash

# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║                      ARIS MAC CLEANER v2.1 - INTERATIVO                       ║
# ║                         por Salvador Reis                                     ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
DIM='\033[2m'
NC='\033[0m'

CHECK="✓"
CROSS="✗"
ARROW="→"
BULLET="•"

clear

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}${WHITE}                    ARIS MAC CLEANER v2.1                        ${NC}${CYAN}║${NC}"
echo -e "${CYAN}║${NC}${DIM}                  $(date '+%A, %d %B %Y • %H:%M')                   ${NC}${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# ══════════════════════════════════════════════════════════════════════════════
# FASE 1: DIAGNÓSTICO
# ══════════════════════════════════════════════════════════════════════════════

echo -e "${WHITE}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${WHITE}│${NC}  ${BLUE}▶ FASE 1: DIAGNÓSTICO DO SISTEMA${NC}                               ${WHITE}│${NC}"
echo -e "${WHITE}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

DISK_TOTAL=$(df -h / | tail -1 | awk '{print $2}' | tr -d 'Gi')
DISK_FREE=$(df -h / | tail -1 | awk '{print $4}' | tr -d 'Gi')
DISK_PERCENT=$(df / | tail -1 | awk '{print $5}' | tr -d '%')
DISK_FREE_BYTES=$(df / | tail -1 | awk '{print $4}')

if [ "$DISK_PERCENT" -lt 50 ]; then
    DISK_STATUS="${GREEN}${CHECK} Excelente${NC}"
elif [ "$DISK_PERCENT" -lt 80 ]; then
    DISK_STATUS="${YELLOW}! Atenção${NC}"
else
    DISK_STATUS="${RED}${CROSS} Crítico${NC}"
fi

RAM_FREE_PERCENT=$(memory_pressure 2>/dev/null | grep 'System-wide' | awk '{print $5}' | tr -d '%')
RAM_USED_PERCENT=$((100 - RAM_FREE_PERCENT))

if [ "$RAM_USED_PERCENT" -lt 70 ]; then
    RAM_STATUS="${GREEN}${CHECK} OK${NC}"
elif [ "$RAM_USED_PERCENT" -lt 90 ]; then
    RAM_STATUS="${YELLOW}! Pressão${NC}"
else
    RAM_STATUS="${RED}${CROSS} Crítico${NC}"
fi

SWAP_USED=$(sysctl vm.swapusage 2>/dev/null | awk '{print $7}' | tr -d 'M')
SWAP_USED_INT=${SWAP_USED%.*}

if [ "$SWAP_USED_INT" -lt 2000 ]; then
    SWAP_STATUS="${GREEN}${CHECK} OK${NC}"
elif [ "$SWAP_USED_INT" -lt 8000 ]; then
    SWAP_STATUS="${YELLOW}! Alto${NC}"
else
    SWAP_STATUS="${RED}${CROSS} Crítico${NC}"
fi

CPU_IDLE=$(top -l 1 | grep "CPU usage" | awk '{print $7}' | tr -d '%')
CPU_USED=$((100 - ${CPU_IDLE%.*}))

if [ "$CPU_USED" -lt 50 ]; then
    CPU_STATUS="${GREEN}${CHECK} OK${NC}"
elif [ "$CPU_USED" -lt 80 ]; then
    CPU_STATUS="${YELLOW}! Ocupado${NC}"
else
    CPU_STATUS="${RED}${CROSS} Sobrecarregado${NC}"
fi

echo -e "  ${BULLET} ${WHITE}Disco${NC}      ${DISK_FREE}GB livres de ${DISK_TOTAL}GB    ${DISK_STATUS}"
echo -e "  ${BULLET} ${WHITE}RAM${NC}        ${RAM_USED_PERCENT}% em uso                  ${RAM_STATUS}"
echo -e "  ${BULLET} ${WHITE}Swap${NC}       ${SWAP_USED_INT}MB em uso               ${SWAP_STATUS}"
echo -e "  ${BULLET} ${WHITE}CPU${NC}        ${CPU_USED}% em uso                 ${CPU_STATUS}"
echo ""

# ══════════════════════════════════════════════════════════════════════════════
# FASE 2: ANÁLISE
# ══════════════════════════════════════════════════════════════════════════════

echo -e "${WHITE}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${WHITE}│${NC}  ${BLUE}▶ FASE 2: ANÁLISE - O QUE PODE SER LIMPO${NC}                        ${WHITE}│${NC}"
echo -e "${WHITE}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

# Arrays para guardar items
declare -a ITEM_NAMES
declare -a ITEM_PATHS
declare -a ITEM_SIZES
declare -a ITEM_SELECTED
ITEM_COUNT=0
TOTAL_SIZE=0

add_item() {
    local path="$1"
    local name="$2"
    local expanded_path="${path/#\~/$HOME}"

    if [ -d "$expanded_path" ] || [ -f "$expanded_path" ]; then
        local size=$(du -sm "$expanded_path" 2>/dev/null | awk '{print $1}')
        if [ ! -z "$size" ] && [ "$size" -gt 0 ]; then
            ITEM_NAMES[$ITEM_COUNT]="$name"
            ITEM_PATHS[$ITEM_COUNT]="$expanded_path"
            ITEM_SIZES[$ITEM_COUNT]="$size"
            ITEM_SELECTED[$ITEM_COUNT]=1
            TOTAL_SIZE=$((TOTAL_SIZE + size))
            ITEM_COUNT=$((ITEM_COUNT + 1))
        fi
    fi
}

add_item "~/Library/Caches/Google" "Google/Chrome Cache"
add_item "~/Library/Caches/com.spotify.client" "Spotify Cache"
add_item "~/Library/Caches/CocoaPods" "CocoaPods Cache"
add_item "~/Library/Caches/Homebrew" "Homebrew Cache"
add_item "~/Library/Caches/typescript" "TypeScript Cache"
add_item "~/Library/Caches/node-gyp" "Node-gyp Cache"
add_item "~/Library/Caches/pip" "Pip Cache"
add_item "~/Library/Caches/yarn" "Yarn Cache"
add_item "~/Library/Caches/pnpm" "pnpm Cache"
add_item "~/.npm" "npm Cache"
add_item "~/Library/Application Support/Code/User/workspaceStorage" "VS Code Workspace"
add_item "~/Library/Developer/Xcode/DerivedData" "Xcode DerivedData"
add_item "~/Library/Application Support/Google/GoogleUpdater/crx_cache" "Google Updater"
add_item "~/Library/Application Support/Google/Chrome/component_crx_cache" "Chrome Components"
add_item "~/Library/Logs" "System Logs"

# Claude versões antigas
if [ -d ~/.local/share/claude/versions/ ]; then
    CLAUDE_COUNT=$(cd ~/.local/share/claude/versions/ && ls -t | tail -n +2 | wc -l | tr -d ' ')
    if [ "$CLAUDE_COUNT" -gt 0 ]; then
        CLAUDE_SIZE=$(cd ~/.local/share/claude/versions/ && ls -t | tail -n +2 | xargs du -sm 2>/dev/null | awk '{sum+=$1} END {print sum}')
        if [ ! -z "$CLAUDE_SIZE" ] && [ "$CLAUDE_SIZE" -gt 0 ]; then
            ITEM_NAMES[$ITEM_COUNT]="Claude (${CLAUDE_COUNT} versões antigas)"
            ITEM_PATHS[$ITEM_COUNT]="CLAUDE_VERSIONS"
            ITEM_SIZES[$ITEM_COUNT]="$CLAUDE_SIZE"
            ITEM_SELECTED[$ITEM_COUNT]=1
            TOTAL_SIZE=$((TOTAL_SIZE + CLAUDE_SIZE))
            ITEM_COUNT=$((ITEM_COUNT + 1))
        fi
    fi
fi

# Downloads antigos
DMG_COUNT=$(find ~/Downloads -name "*.dmg" -mtime +7 2>/dev/null | wc -l | tr -d ' ')
ZIP_COUNT=$(find ~/Downloads -name "*.zip" -mtime +30 2>/dev/null | wc -l | tr -d ' ')
if [ "$DMG_COUNT" -gt 0 ] || [ "$ZIP_COUNT" -gt 0 ]; then
    DL_SIZE=$(find ~/Downloads \( -name "*.dmg" -mtime +7 -o -name "*.zip" -mtime +30 \) -exec du -sm {} \; 2>/dev/null | awk '{sum+=$1} END {print sum}')
    if [ ! -z "$DL_SIZE" ] && [ "$DL_SIZE" -gt 0 ]; then
        ITEM_NAMES[$ITEM_COUNT]="Downloads antigos (${DMG_COUNT} dmg, ${ZIP_COUNT} zip)"
        ITEM_PATHS[$ITEM_COUNT]="OLD_DOWNLOADS"
        ITEM_SIZES[$ITEM_COUNT]="$DL_SIZE"
        ITEM_SELECTED[$ITEM_COUNT]=1
        TOTAL_SIZE=$((TOTAL_SIZE + DL_SIZE))
        ITEM_COUNT=$((ITEM_COUNT + 1))
    fi
fi

if [ "$ITEM_COUNT" -eq 0 ]; then
    echo -e "  ${GREEN}${CHECK}${NC} Sistema já está limpo! Nada para remover."
    echo ""
    exit 0
fi

# Mostrar items encontrados
echo -e "  ${WHITE}Encontrados $ITEM_COUNT items (${TOTAL_SIZE} MB total):${NC}"
echo ""

for i in $(seq 0 $((ITEM_COUNT - 1))); do
    printf "  ${CYAN}[%2d]${NC} %-35s ${DIM}%6s MB${NC}\n" "$((i + 1))" "${ITEM_NAMES[$i]}" "${ITEM_SIZES[$i]}"
done

echo ""
echo -e "  ${ARROW} ${WHITE}Total:${NC} ${GREEN}~$((TOTAL_SIZE / 1024)) GB${NC} ${DIM}(${TOTAL_SIZE} MB)${NC}"
echo ""

# ══════════════════════════════════════════════════════════════════════════════
# FASE 3: SELEÇÃO
# ══════════════════════════════════════════════════════════════════════════════

echo -e "${WHITE}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${WHITE}│${NC}  ${BLUE}▶ FASE 3: SELECIONA O QUE QUERES LIMPAR${NC}                         ${WHITE}│${NC}"
echo -e "${WHITE}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""
echo -e "  ${DIM}Opções:${NC}"
echo -e "    ${CYAN}a${NC} = Limpar tudo"
echo -e "    ${CYAN}n${NC} = Cancelar"
echo -e "    ${CYAN}1,3,5${NC} = Limpar apenas os items 1, 3 e 5"
echo -e "    ${CYAN}1-5${NC} = Limpar items de 1 a 5"
echo -e "    ${CYAN}1-5,8,10${NC} = Combinação"
echo ""
echo -ne "  ${WHITE}Escolha ${NC}${DIM}[a/n/números]${NC}${WHITE}:${NC} "
read -r CHOICE

if [ "$CHOICE" = "n" ] || [ "$CHOICE" = "N" ]; then
    echo ""
    echo -e "  ${YELLOW}Cancelado pelo utilizador${NC}"
    echo ""
    exit 0
fi

# Processar seleção
if [ "$CHOICE" != "a" ] && [ "$CHOICE" != "A" ]; then
    # Desselecionar todos primeiro
    for i in $(seq 0 $((ITEM_COUNT - 1))); do
        ITEM_SELECTED[$i]=0
    done

    # Processar input do utilizador
    IFS=',' read -ra PARTS <<< "$CHOICE"
    for part in "${PARTS[@]}"; do
        if [[ "$part" == *"-"* ]]; then
            # Range (ex: 1-5)
            START=$(echo "$part" | cut -d'-' -f1)
            END=$(echo "$part" | cut -d'-' -f2)
            for j in $(seq $START $END); do
                idx=$((j - 1))
                if [ $idx -ge 0 ] && [ $idx -lt $ITEM_COUNT ]; then
                    ITEM_SELECTED[$idx]=1
                fi
            done
        else
            # Número individual
            idx=$((part - 1))
            if [ $idx -ge 0 ] && [ $idx -lt $ITEM_COUNT ]; then
                ITEM_SELECTED[$idx]=1
            fi
        fi
    done
fi

# ══════════════════════════════════════════════════════════════════════════════
# FASE 4: LIMPEZA
# ══════════════════════════════════════════════════════════════════════════════

echo ""
echo -e "${WHITE}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${WHITE}│${NC}  ${BLUE}▶ FASE 4: LIMPEZA EM PROGRESSO${NC}                                 ${WHITE}│${NC}"
echo -e "${WHITE}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

CLEANED_SIZE=0

for i in $(seq 0 $((ITEM_COUNT - 1))); do
    if [ "${ITEM_SELECTED[$i]}" -eq 1 ]; then
        path="${ITEM_PATHS[$i]}"
        name="${ITEM_NAMES[$i]}"
        size="${ITEM_SIZES[$i]}"

        if [ "$path" = "CLAUDE_VERSIONS" ]; then
            # Caso especial: Claude versões antigas
            cd ~/.local/share/claude/versions/
            ls -t | tail -n +2 | xargs rm -rf 2>/dev/null
            echo -e "  ${GREEN}${CHECK}${NC} $name"
            CLEANED_SIZE=$((CLEANED_SIZE + size))
        elif [ "$path" = "OLD_DOWNLOADS" ]; then
            # Caso especial: Downloads antigos
            find ~/Downloads -name "*.dmg" -mtime +7 -delete 2>/dev/null
            find ~/Downloads -name "*.zip" -mtime +30 -delete 2>/dev/null
            echo -e "  ${GREEN}${CHECK}${NC} $name"
            CLEANED_SIZE=$((CLEANED_SIZE + size))
        elif [ -d "$path" ] || [ -f "$path" ]; then
            rm -rf "$path" 2>/dev/null
            echo -e "  ${GREEN}${CHECK}${NC} $name"
            CLEANED_SIZE=$((CLEANED_SIZE + size))
        fi
    fi
done

# npm cache (se npm estiver instalado)
if command -v npm &> /dev/null; then
    npm cache clean --force 2>/dev/null
fi

echo ""

# ══════════════════════════════════════════════════════════════════════════════
# FASE 5: RESULTADO
# ══════════════════════════════════════════════════════════════════════════════

DISK_FREE_AFTER=$(df / | tail -1 | awk '{print $4}')
FREED=$(( (DISK_FREE_AFTER - DISK_FREE_BYTES) / 1024 / 1024 ))
DISK_FREE_GB_AFTER=$(df -h / | tail -1 | awk '{print $4}')
DISK_PERCENT_AFTER=$(df / | tail -1 | awk '{print $5}' | tr -d '%')

HEALTH_SCORE=100
[ "$DISK_PERCENT_AFTER" -gt 80 ] && HEALTH_SCORE=$((HEALTH_SCORE - 30))
[ "$DISK_PERCENT_AFTER" -gt 60 ] && HEALTH_SCORE=$((HEALTH_SCORE - 10))
[ "$RAM_USED_PERCENT" -gt 90 ] && HEALTH_SCORE=$((HEALTH_SCORE - 30))
[ "$RAM_USED_PERCENT" -gt 70 ] && HEALTH_SCORE=$((HEALTH_SCORE - 10))
[ "$SWAP_USED_INT" -gt 8000 ] && HEALTH_SCORE=$((HEALTH_SCORE - 20))
[ "$SWAP_USED_INT" -gt 4000 ] && HEALTH_SCORE=$((HEALTH_SCORE - 10))

if [ "$HEALTH_SCORE" -ge 80 ]; then
    HEALTH_COLOR=$GREEN
    HEALTH_TEXT="Excelente"
elif [ "$HEALTH_SCORE" -ge 60 ]; then
    HEALTH_COLOR=$YELLOW
    HEALTH_TEXT="Bom"
else
    HEALTH_COLOR=$RED
    HEALTH_TEXT="Atenção"
fi

echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}${WHITE}                         RELATÓRIO FINAL                          ${NC}${CYAN}║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC}                                                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${WHITE}Disco${NC}                                                         ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${ARROW} Disponível: ${GREEN}${DISK_FREE_GB_AFTER}${NC}                                       ${CYAN}║${NC}"
if [ "$FREED" -gt 0 ]; then
echo -e "${CYAN}║${NC}   ${ARROW} Libertado:  ${GREEN}+${FREED} GB${NC} ${DIM}(~${CLEANED_SIZE} MB)${NC}                           ${CYAN}║${NC}"
fi
echo -e "${CYAN}║${NC}                                                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${WHITE}Health Score${NC}                                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${ARROW} ${HEALTH_COLOR}${HEALTH_SCORE}/100 - ${HEALTH_TEXT}${NC}                                       ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}                                                                  ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

if [ "$SWAP_USED_INT" -gt 5000 ] || [ "$RAM_USED_PERCENT" -gt 85 ]; then
    echo -e "${YELLOW}⚠ Recomendação: Reinicia o Mac para limpar memória${NC}"
    echo ""
fi

echo -e "${GREEN}✓ Pronto para trabalhar!${NC}"
echo ""
echo -e "${DIM}por Salvador Reis • github.com/salvadorreis${NC}"
echo ""
