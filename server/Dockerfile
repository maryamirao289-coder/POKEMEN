# Use the same Alpine image as the edge for its bundled HTTPS and ZIP tools.
FROM caddy:2.11.9-alpine AS engine
ARG GODOT_VERSION=4.7.1
ARG GODOT_SHA256=c7ff14fd28472c8d4f193043de30278dcf7e5241a1dcf7566b02e27addaa33ba
RUN url="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-stable/Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip" \
 && (wget -q -T 120 -O /tmp/engine.zip "$url" || wget -T 120 -O /tmp/engine.zip "$url") \
 && echo "${GODOT_SHA256}  /tmp/engine.zip" | sha256sum -c - \
 && unzip -p /tmp/engine.zip "Godot_v${GODOT_VERSION}-stable_linux.x86_64" > /usr/local/bin/godot \
 && chmod 755 /usr/local/bin/godot

FROM debian:bookworm-slim
RUN apt-get -o Acquire::Retries=3 update && apt-get -o Acquire::Retries=3 install -y --no-install-recommends libfontconfig1 \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --uid 10001 --create-home --shell /usr/sbin/nologin windbell \
 && install -d -o windbell -g windbell -m 0700 /var/lib/windbell
COPY --from=engine /usr/local/bin/godot /usr/local/bin/godot
WORKDIR /game
COPY project.godot ./
COPY data/balance.json data/
COPY systems/catalog.gd systems/combat.gd systems/trial.gd systems/league_rules.gd systems/league_coach.gd systems/league_match.gd systems/league_selection.gd systems/
COPY systems/online/wire.gd systems/online/ladder.gd systems/online/contest.gd systems/online/hub.gd systems/online/server.gd systems/online/
COPY server/headless.gd server/season.sh server/
ENV WINDBELL_RANK_DIR=/var/lib/windbell XDG_DATA_HOME=/tmp/data XDG_CONFIG_HOME=/tmp/config XDG_CACHE_HOME=/tmp/cache
USER 10001:10001
# Check the actual dependency closure, including every GDScript preload.
# Keep the test ledger out of the persistent volume's initial contents.
RUN WINDBELL_RANK_DIR=/tmp/smoke godot --headless --path /game --script server/headless.gd --quit-after 3 > /tmp/boot.log 2>&1 \
 && cat /tmp/boot.log && grep -q "Windbell arena ready" /tmp/boot.log && ! grep -Eq "(ERROR|paused)" /tmp/boot.log
ENTRYPOINT ["godot","--headless","--path","/game","--script","server/headless.gd"]
