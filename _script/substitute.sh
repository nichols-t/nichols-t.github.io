#! /usr/bin/env bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
TEMPLATES="$SCRIPT_DIR/../_template"
CONTENTS_DIR="$SCRIPT_DIR/../_content"

function template() {
    cat "$TEMPLATES/$1"
}

# TEMPLATES: Add new templates here. Must also prepend new envs to the envsubst
# call below
HEAD="$(template head.html)"
HEADER="$(template header.html)"
FOOTER="$(template footer.html)"

# FRONTMATTER: Properties to use for content pages to display a preview on the
# main pages
FRONTMATTER_TITLE="title:"
FRONTMATTER_SUMMARY="summary:"
FRONTMATTER_IMAGE="image:"

# PAGES: Add new pages here. Folders for sub-pages are handled below.
declare -a PAGES=(
    "index.html"
    "about.html"
    "arts-and-crafts.html"
    "writings.html"
)
# CONTENT: Sub-pages with articles, etc.
declare -a CONTENT_TYPE_DIRS=(
    arts-and-crafts
    writings
)

function get_frontmatter() {
    local content="$1"
    local key="$2"
    head -n5 $content | grep "$key" | sed "s/$key//"
}

function make_arts_summary() {
    local link_target="$1"
    local content="$2"
    local title="$(get_frontmatter "$content" $FRONTMATTER_TITLE)"
    local summary="$(get_frontmatter "$content" "$FRONTMATTER_SUMMARY")"
    local image="$(get_frontmatter "$content" "$FRONTMATTER_IMAGE")"

    read -r -d '' this_summary << EOM
<div class="project-preview">
    <a href=content/$link_target><h2>$title</h2></a>
    ${summary:+<p>$summary</p>}
    ${image:+<picture><img src="$image"></picture>}
</div>
EOM

    echo "$this_summary"
}

function make_writing_summary() {
    local link_target="$1"
    local content="$2"
    local title="$(get_frontmatter "$content" "$FRONTMATTER_TITLE")"
    local summary="$(get_frontmatter "$content" "$FRONTMATTER_SUMMARY")"

    read -r -d '' this_summary << EOM
<section>
    <a href=content/$link_target><h2>$title</h2></a>
    <p>$summary</p>
</section>
EOM

    echo "$this_summary"
}

function make_content_summary() {
    # Content type which we use to decide where to read files/where links point
    local CONTENT_TYPE="$1"
    # Determines how to produce an HTML snippet for the summary entry for this content
    # page on its content type's main page (i.e. article title/summary)
    local make_summary_fn="$2"
    local content_folder="$CONTENTS_DIR/$CONTENT_TYPE"
    local contents=""
    for content in "$content_folder"/*; do 
        if [ -f "$content" ]; then
            read -r -d '' contents << EOM
$contents
$($make_summary_fn "$CONTENT_TYPE"/$(basename "$content") "$content")
EOM
        fi 
    done

    echo "$contents"
}

# Fill out env vars in the given page template
function subsitute() {
    local template="$1"
    local final="$2"
    HEAD="$HEAD" \
    HEADER="$HEADER" \
    FOOTER="$FOOTER" \
    WRITINGS_DIRECTORY="$(make_content_summary writings make_writing_summary)" \
    ARTS_DIRECTORY="$(make_content_summary arts-and-crafts make_arts_summary)" \
    envsubst -i "$template" -o "$final"

}

for page in "${PAGES[@]}"; do
    subsitute "$CONTENTS_DIR/$page" "$page"
done

for content_type in "${CONTENT_TYPE_DIRS[@]}"; do
    content_folder="$CONTENTS_DIR/$content_type"

    rm -rf content/"$content_type"
    mkdir content/"$content_type"
    for content in "$content_folder"/*; do
        if [ -f "$content" ]; then            
            CONTENT_IN_GRID="$(cat "$content")" \
            TITLE="$(get_frontmatter "$content" $FRONTMATTER_TITLE)" \
                subsitute "$TEMPLATES"/content.html content/"$content_type"/"$(basename "$content")"
        fi
    done
done