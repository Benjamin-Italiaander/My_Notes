#!/usr/bin/env bash
# recipes.sh — manage Benjamin's Culinary Logbook (English + Dutch recipes)
#
#   ./recipes.sh                 rebuild the index (README.md) and every recipe's README.md
#   ./recipes.sh new "English title" ["Nederlandse titel"] [category] [emoji] [dish]
#                                create the next numbered recipe with en.md + nl.md
#                                templates, then rebuild the index
#   ./recipes.sh help
#
# Layout:
#   NNN_some_slug/en.md      English recipe   (you write this)
#   NNN_some_slug/nl.md      Dutch recipe     (you write this)
#   NNN_some_slug/photo.png  optional photo (photo.jpg / .jpeg / .webp also work);
#                            it is added below the title of en.md and nl.md
#                            automatically when they don't show it yet
#   NNN_some_slug/README.md  GENERATED landing page with links to both languages
#   README.md                intro text + GENERATED English index between the
#                            "recipe-index" markers (text outside them is kept)
#   nl.md                    Dutch version of README.md, with the Dutch index
#                            between the same markers
#
# The index lists the recipes by dish (breakfast, lunch, starter, dinner, ...).
# A recipe with more than one dish is listed under each of them.
#
# Each en.md / nl.md starts with front matter:
#   ---
#   title: "Lentils with Garam Masala"
#   date: 2016-09-22
#   description: "A simple, aromatic lentil dish with warm Indian spices."
#   emoji: "🍲"
#   category: "main"          # breakfast | main | bowls | bread | soups | desserts | snacks | drinks | ...
#   dish: ["dinner"]          # breakfast | lunch | starter | dinner | side | snack | dessert (one or more)
#   genre: "recipe"           # genre and topic: names from taxonomy.toml (in My_Notes)
#   topic: ["cooking", "vegan"]
#   ---
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

INDEX="README.md"
START="<!-- recipe-index:start -->"
END="<!-- recipe-index:end -->"

# Category slug -> heading. Unknown categories are shown as-is.
category_label() {
    case "$1" in
        breakfast) echo "🌅 Breakfast · Ontbijt" ;;
        main)     echo "🍽️ Main dishes · Hoofdgerechten" ;;
        bowls)    echo "🥗 Bowls & salads · Bowls & salades" ;;
        bread)    echo "🍞 Bread & baking · Brood & bakken" ;;
        soups)    echo "🥣 Soups · Soepen" ;;
        desserts) echo "🍰 Desserts · Desserts" ;;
        snacks)   echo "🥨 Snacks · Snacks" ;;
        drinks)   echo "🥤 Drinks · Dranken" ;;
        *)        echo "📁 ${1^}" ;;
    esac
}
# Order of categories (others follow alphabetically)
CATEGORY_ORDER="breakfast main bowls soups bread snacks desserts drinks"

# Dish slug -> heading, per language (en | nl). Unknown dishes are shown as-is.
dish_label() {  # dish_label DISH LANG
    local en nl
    case "$1" in
        breakfast) en="🌅 Breakfast";   nl="🌅 Ontbijt" ;;
        lunch)     en="🥪 Lunch";       nl="🥪 Lunch" ;;
        starter)   en="🥗 Starters";    nl="🥗 Voorgerechten" ;;
        dinner)    en="🍽️ Dinner";      nl="🍽️ Diner" ;;
        side)      en="🥔 Side dishes"; nl="🥔 Bijgerechten" ;;
        snack)     en="🥨 Snacks";      nl="🥨 Tussendoortjes" ;;
        dessert)   en="🍰 Desserts";    nl="🍰 Desserts" ;;
        other)     en="📁 Other";       nl="📁 Overig" ;;
        *)         en="📁 ${1^}";       nl="📁 ${1^}" ;;
    esac
    if [ "$2" = "nl" ]; then echo "$nl"; else echo "$en"; fi
}
# Order of dishes in the index (others follow alphabetically)
DISH_ORDER="breakfast lunch starter dinner side snack dessert"

# The dishes of a recipe: dish: "lunch" or dish: ["lunch", "dinner"] -> lunch dinner
dishes_of() {
    local v
    v="$(fm "$1/en.md" dish)"; [ -n "$v" ] || v="$(fm "$1/nl.md" dish)"
    v="$(printf '%s' "$v" | tr -d '[]"'"'" | tr ',' ' ' | tr '[:upper:]' '[:lower:]')"
    echo ${v:-other}
}

# Read a front-matter field from a markdown file (empty if missing)
fm() {
    [ -f "$1" ] || return 0
    awk -v k="$2" '
        NR == 1 && $0 != "---" { exit }
        NR > 1 && $0 == "---"  { exit }
        index($0, k ":") == 1 {
            v = substr($0, length(k) + 2); sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v)
            if (v ~ /^".*"$/ || v ~ /^\x27.*\x27$/) v = substr(v, 2, length(v) - 2)
            gsub(/\\"/, "\"", v); print v; exit
        }' "$1"
}

recipe_dirs() { find . -maxdepth 1 -type d -regex '\./[0-9][0-9][0-9]_.*' | sed 's|^\./||' | sort; }

photo_of() {
    local d="$1" f
    for f in photo.png photo.jpg photo.jpeg photo.webp; do
        [ -f "$d/$f" ] && { echo "$f"; return 0; }
    done
    return 0
}

yaml_str() { printf '"%s"' "$(printf '%s' "$1" | sed 's/"/\\"/g')"; }

# ---------------------------------------------------------------- index
build_index() {
    local tmp rows d num en nl emoji cat photo
    tmp="$(mktemp)"; rows="$(mktemp)"
    [ -f "$INDEX" ] || printf -- '---\ntitle: "Culinary Notes By Benjamin"\n---\n\n# 📖 Benjamin’s Culinary Logbook\n\n' > "$INDEX"

    for d in $(recipe_dirs); do
        num="${d%%_*}"
        en="$(fm "$d/en.md" title)"
        nl="$(fm "$d/nl.md" title)"
        emoji="$(fm "$d/en.md" emoji)"; [ -n "$emoji" ] || emoji="$(fm "$d/nl.md" emoji)"
        cat="$(fm "$d/en.md" category)"; [ -n "$cat" ] || cat="$(fm "$d/nl.md" category)"
        [ -n "$cat" ] || cat="other"
        photo="$(photo_of "$d")"
        [ -n "$photo" ] && embed_photo "$d" "$photo"
        [ -f "$d/en.md" ] || echo "⚠️  $d: no English version (en.md)" >&2
        [ -f "$d/nl.md" ] || echo "⚠️  $d: no Dutch version (nl.md)" >&2

        write_recipe_readme "$d" "$en" "$nl" "$emoji" "$photo" \
            "$(fm "$d/en.md" date)" "$(fm "$d/en.md" description)" "$(dishes_of "$d")"
        local dish
        for dish in $(dishes_of "$d"); do
            printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$dish" "$num" "$d" "$emoji" "$en" "$nl" \
                "$(fm "$d/en.md" description)" "$(fm "$d/nl.md" description)" >> "$rows"
        done
    done

    # --- one index per language: English in README.md, Dutch in nl.md
    local lang page
    for lang in en nl; do
        page="$INDEX"; [ "$lang" = "nl" ] && page="nl.md"
        [ -f "$page" ] || continue
        index_block "$lang" "$rows" > "$tmp"
        put_block "$page" "$tmp"
    done
    rm -f "$tmp" "$rows"
    echo "Index updated: $(recipe_dirs | wc -l | tr -d ' ') recipes → $PWD/$INDEX"
}

index_block() {  # index_block LANG ROWS — the index in one language
    local lang="$1" rows="$2" c order seen=" " n file title desc
    n="$(recipe_dirs | wc -l | tr -d ' ')"
    echo "$START"
    echo "<!-- Generated by recipes.sh — do not edit between these markers. -->"
    echo
    if [ "$lang" = "nl" ]; then
        echo "## 📚 Recepten per gerecht"
        echo
        echo "$n recepten. Een recept dat bij meer gerechten past, staat er vaker in."
    else
        echo "## 📚 Recipes by dish"
        echo
        echo "$n recipes. A recipe that fits more than one dish is listed under each of them."
    fi
    order="$DISH_ORDER $(cut -f1 "$rows" | sort -u | grep -vx other | tr '\n' ' ') other"
    for c in $order; do
        case "$seen" in *" $c "*) continue ;; esac
        seen="$seen$c "
        grep -q "^$c	" "$rows" || continue
        echo
        echo "### $(dish_label "$c" "$lang")"
        echo
        while IFS=$'\t' read -r _ num d emoji en nl den dnl; do
            if [ "$lang" = "nl" ]; then file="$d/nl.md"; title="$nl"; desc="$dnl"
            else file="$d/en.md"; title="$en"; desc="$den"; fi
            [ -f "$file" ] || continue
            printf -- '- %s [%s](%s)%s\n' "$emoji" "${title:-$d}" "$file" "${desc:+ — $desc}"
        done < <(awk -F'\t' -v c="$c" '$1 == c' "$rows" | sort -t$'\t' -k2,2)
    done
    echo
    echo "$END"
}

put_block() {  # put_block PAGE BLOCK_FILE — replace the text between the markers (or append)
    local page="$1" f="$2"
    if grep -qF "$START" "$page"; then
        awk -v s="$START" -v e="$END" -v f="$f" '
            $0 == s { while ((getline l < f) > 0) print l; close(f); skip = 1; next }
            $0 == e { skip = 0; next }
            !skip' "$page" > "$page.new" && mv "$page.new" "$page"
    else
        { cat "$page"; echo; cat "$f"; } > "$page.new" && mv "$page.new" "$page"
    fi
}

embed_photo() {  # embed_photo DIR PHOTO — show the photo below the title, if not done yet
    local d="$1" photo="$2" f title
    for f in "$d/en.md" "$d/nl.md"; do
        [ -f "$f" ] || continue
        grep -q "](photo\." "$f" && continue
        title="$(fm "$f" title)"
        awk -v img="![${title//&/\\&}]($photo)" '
            !done && /^# / { print; print ""; print img; done = 1; next }
            { print }' "$f" > "$f.new" && mv "$f.new" "$f"
        echo "Added $photo to $f"
    done
}

link() {  # link FILE EMOJI TITLE MISSING_TEXT
    if [ -f "$1" ]; then printf '%s [%s](%s)' "$2" "${3:-$1}" "$1"
    else printf '_%s_' "$4"; fi
}

write_recipe_readme() {  # DIR EN NL EMOJI PHOTO DATE DESCRIPTION DISHES
    local d="$1" en="$2" nl="$3" emoji="$4" photo="$5" date="${6:-}" desc="${7:-}" dishes="${8:-}" main
    main="${en:-$nl}"
    {
        echo "---"
        echo "title: $(yaml_str "${emoji:+$emoji }$main")"
        [ -n "$date" ] && echo "date: $date"
        echo "description: $(yaml_str "${desc:-$main, in English and Dutch.}")"
        echo "linkTitle: $(yaml_str "$main")"
        [ -n "$dishes" ] && [ "$dishes" != "other" ] && echo "dish: [$(printf '"%s", ' $dishes | sed 's/, $//')]"
        echo "---"
        echo "<!-- Generated by recipes.sh — edit en.md / nl.md instead of this file. -->"
        echo
        echo "# ${emoji:+$emoji }$main"
        [ -n "$nl" ] && [ "$nl" != "$main" ] && { echo; echo "*🇳🇱 $nl*"; }
        echo
        if [ -f "$d/en.md" ]; then echo "- 🇬🇧 **[Read the recipe in English](en.md)**"; fi
        if [ -f "$d/nl.md" ]; then echo "- 🇳🇱 **[Lees het recept in het Nederlands](nl.md)**"; fi
        [ -n "$photo" ] && { echo; echo "![$main]($photo)"; }
        echo
        echo "[← All recipes / Alle recepten](../README.md)"
    } > "$d/README.md"
}

# ---------------------------------------------------------------- new
slugify() {
    printf '%s' "$1" | iconv -f utf-8 -t ascii//TRANSLIT 2>/dev/null \
        | tr '[:upper:]' '[:lower:]' | sed -E 's/&/and/g; s/[^a-z0-9]+/_/g; s/^_+|_+$//g' | cut -c1-50
}

new_recipe() {
    local en="${1:-}" nl="${2:-}" cat="${3:-main}" emoji="${4:-🍽️}" dish="${5:-dinner}" last num d
    [ -n "$en" ] || { echo "Usage: $0 new \"English title\" [\"Nederlandse titel\"] [category] [emoji] [dish]" >&2; exit 1; }
    [ -n "$nl" ] || nl="$en"
    last="$(recipe_dirs | tail -1 | cut -c1-3)"
    num="$(printf '%03d' $((10#${last:-0} + 1)))"
    d="${num}_$(slugify "$en")"
    mkdir "$d"

    cat > "$d/en.md" <<EOF
---
title: $(yaml_str "$en")
date: $(date +%F)
description: "One sentence about this recipe."
emoji: $(yaml_str "$emoji")
category: $(yaml_str "$cat")
dish: [$(yaml_str "$dish")]
genre: "recipe"
topic: ["cooking"]
---

# $emoji $en

![$en](photo.png)

**Servings:** 4
**Prep time:** … minutes
**Cook time:** … minutes

---

## 🥗 Ingredients

- …

---

## 🔪 Instructions

1. …

---

## 💡 Tips

- …
EOF

    cat > "$d/nl.md" <<EOF
---
title: $(yaml_str "$nl")
date: $(date +%F)
description: "Eén zin over dit recept."
emoji: $(yaml_str "$emoji")
category: $(yaml_str "$cat")
dish: [$(yaml_str "$dish")]
genre: "recipe"
topic: ["cooking"]
---

# $emoji $nl

![$nl](photo.png)

**Porties:** 4
**Bereidingstijd:** … minuten
**Kooktijd:** … minuten

---

## 🥗 Ingrediënten

- …

---

## 🔪 Bereidingswijze

1. …

---

## 💡 Tips

- …
EOF
    echo "Created $d/ (en.md + nl.md). Add a photo as $d/photo.png (optional)."
    build_index
}

case "${1:-index}" in
    index)        build_index ;;
    new)          shift; new_recipe "$@" ;;
    -h|--help|help) sed -n '2,/^set -euo/p' "$0" | sed '$d' ;;
    *)            echo "Unknown command '$1'. Try: $0 help" >&2; exit 1 ;;
esac
