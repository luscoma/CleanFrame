#!/bin/bash
# Package and sign on the build box (CT 105) with tizen-app (signs as tizensign).
# Stages app/ into a Tizen project folder so build-web only sees runtime files.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd); STAGE="$ROOT/.local/stage"
rm -rf "$STAGE"; mkdir -p "$STAGE"
rsync -a --exclude=".DS_Store" "$ROOT/app/" "$STAGE/"
cat > "$STAGE/.project" <<P
<?xml version="1.0" encoding="UTF-8"?>
<projectDescription><name>Home</name><comment></comment><projects></projects>
<buildSpec><buildCommand><name>json.validator.builder</name><arguments></arguments></buildCommand></buildSpec>
<natures><nature>org.tizen.web.project.builder.WebNature</nature></natures></projectDescription>
P
printf "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<tproject xmlns=\"http://www.tizen.org/tproject\"><platforms><platform><name>tv-samsung-8.0</name></platform></platforms><package><blacklist/></package></tproject>\n" > "$STAGE/.tproject"
tizen-app package "$STAGE" "$ROOT/dist"
