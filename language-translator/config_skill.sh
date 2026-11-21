#!/bin/bash

SKILL_REPO="https://github.com/anhtransoarigvietnam/flutter_skill"
SKILLS_DIR="skill"
CONFIG_FILE="./antigravity.json"
AGENTS_SKILLS_DIR=".agents/skills"
CLAUDE_RULES_DIR=".claude/rules"

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

# ==========================================
# PARSE ARGUMENTS
# ==========================================
TARGET="all"
if [ "$1" = "--antigravity" ]; then
    TARGET="antigravity"
elif [ "$1" = "--claude" ]; then
    TARGET="claude"
fi

echo "Configuring Flutter Skills..."
echo "Target: $TARGET"

# ==========================================
# AUTO INIT / UPDATE SUBMODULE
# ==========================================
if [ ! -d "$SKILLS_DIR" ] || [ -z "$(ls -A "$SKILLS_DIR" 2>/dev/null)" ]; then
    echo "Initializing git submodule..."
    git submodule update --init --recursive
else
    echo "Updating skills repository..."
    git submodule update --remote "$SKILLS_DIR" 2>/dev/null || git -C "$SKILLS_DIR" pull origin main
fi

# Check if skills directory is empty
if [ ! -d "$SKILLS_DIR" ] || [ -z "$(ls -A "$SKILLS_DIR" 2>/dev/null)" ]; then
    echo -e "${RED}Error: Skills directory ($SKILLS_DIR) is empty. Please run 'git submodule add $SKILL_REPO $SKILLS_DIR' first.${NC}"
    exit 1
fi


# ==========================================
# 1. ANTIGRAVITY WORKSPACE SKILLS (.agents/skills/)
# ==========================================
setup_antigravity() {
    echo ""
    echo "Setting up Antigravity Workspace Skills at $AGENTS_SKILLS_DIR..."
    
    # Antigravity đọc trực tiếp từ .agents/skills/{skill_name}/SKILL.md
    rm -rf "$AGENTS_SKILLS_DIR"
    mkdir -p "$AGENTS_SKILLS_DIR"

    # Tạo file antigravity.json dự phòng
    echo '{
  "settings": {
    "agent_mode": "advanced",
    "progressive_context": true
  }
}' > "$CONFIG_FILE"

    for file in "$SKILLS_DIR"/skill_*.md; do
        if [ -f "$file" ]; then
            base_name=$(basename "$file" .md)
            skill_dir_name=$(echo "$base_name" | sed 's/skill_[0-9]*_//' | tr '_' '-')
            human_name=$(echo "$base_name" | sed 's/skill_[0-9]*_//' | tr '_' ' ')

            summary=$(head -n 1 "$file" | grep -i "^Summary:" | sed 's/^Summary: *//I')
            if [ -z "$summary" ]; then
                summary="Instructions and rules for $human_name"
            fi

            target_dir="$AGENTS_SKILLS_DIR/$skill_dir_name"
            mkdir -p "$target_dir"

            {
                echo "---"
                echo "name: \"$human_name\""
                echo "description: \"$summary\""
                echo "---"
                cat "$file"
            } > "$target_dir/SKILL.md"

            echo "Configured Antigravity skill: $human_name"
        fi
    done

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}[Antigravity] Workspace skills generated at: $AGENTS_SKILLS_DIR${NC}"
    else
        echo -e "${RED}[Antigravity] Failed to generate workspace skills.${NC}"
        exit 1
    fi
}

# ==========================================
# 2. CLAUDE CODE (.claude/rules/)
# ==========================================
setup_claude() {
    echo ""
    echo "Setting up Claude Code rules at $CLAUDE_RULES_DIR..."
    mkdir -p "$CLAUDE_RULES_DIR"

    cat > "./CLAUDE.md" << 'CLAUDEMD'
# Flutter Project

Skills are loaded automatically from `.claude/rules/` based on the files you are editing.
Run `/memory` to see which skills are currently active.
CLAUDEMD

    declare -A SKILL_PATHS
    SKILL_PATHS["skill_01_project_structure"]=""
    SKILL_PATHS["skill_02_bloc_cubit"]="**/*_bloc.dart\n  - **/*_cubit.dart\n  - **/*_state.dart\n  - **/*_event.dart"
    SKILL_PATHS["skill_03_data_layer"]="**/*_repository.dart\n  - **/*_repository_impl.dart\n  - **/*_datasource.dart\n  - **/*_model.dart\n  - **/*_entity.dart"
    SKILL_PATHS["skill_04_routing"]="**/*router*\n  - **/*route*\n  - **/*routes*"
    SKILL_PATHS["skill_05_widget_ui"]="**/*_page.dart\n  - **/*_screen.dart\n  - **/*_widget.dart\n  - **/widgets/**\n  - **/pages/**\n  - **/screens/**"
    SKILL_PATHS["skill_06_theme"]="**/*theme*\n  - **/*color*\n  - **/*style*\n  - **/theme/**"
    SKILL_PATHS["skill_07_testing"]="**/*_test.dart\n  - **/test/**"

    for file in "$SKILLS_DIR"/skill_*.md; do
        if [ -f "$file" ]; then
            base_name=$(basename "$file" .md)
            human_name=$(echo "$base_name" | sed 's/skill_[0-9]*_//' | tr '_' ' ')
            out_file="$CLAUDE_RULES_DIR/$base_name.md"
            paths="${SKILL_PATHS[$base_name]}"

            {
                echo "---"
                echo "description: Flutter $human_name skill"
                if [ -n "$paths" ]; then
                    echo "paths:"
                    echo -e "  - $paths"
                fi
                echo "---"
                cat "$file"
            } > "$out_file"

            echo "Configured Claude skill: $human_name"
        fi
    done

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}[Claude] Rules generated at: $CLAUDE_RULES_DIR${NC}"
        echo -e "${GREEN}[Claude] CLAUDE.md created at project root${NC}"
    else
        echo -e "${RED}[Claude] Failed to generate rules.${NC}"
        exit 1
    fi
}

# ==========================================
# 3. RUN
# ==========================================
case "$TARGET" in
    antigravity)
        setup_antigravity
        ;;
    claude)
        setup_claude
        ;;
    all)
        setup_antigravity
        setup_claude
        ;;
esac

echo ""
echo -e "${GREEN}Done! Run 'agy' and type '/skills' to verify skills in Antigravity CLI.${NC}"