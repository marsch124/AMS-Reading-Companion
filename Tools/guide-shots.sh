#!/bin/bash
# Takes the raw pictures for How it works on ONE own iPhone simulator, by day and by night, with made-up books.
#   Tools/guide-shots.sh <simulator id> <folder>      → <folder>/day/<name>.png and <folder>/night/<name>.png
# Then Tools/guide-pictures.py <folder> cuts them into App/Resources/Assets.xcassets/guide-<name>.imageset.
set -e
ID="${1:?simulator id}"; OUT="${2:?folder}"; APP=com.schabbauer.AMSReadingCompanion
SHOTS=(
  "shelves|"
  "book|-show Salt"
  "stars|-show Dunes -stars"
  "finished|-finished"
  "search|-search -query tide"
  "filter|-filter"
  "shelfpage|-shelf unread"
  "notes|-notes"
  "newnote|-newnote"
  "year|-year"
  "author|-page author"
  "series|-page series"
  "add|-add"
  "settings|-settings"
  "shelveschoice|-settings -page shelves"
  "changes|-page changes"
  "guide|-settings -page guide"
)
xcrun simctl status_bar "$ID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 >/dev/null 2>&1 || true
for look in light dark; do
  dir="$OUT/$([ $look = light ] && echo day || echo night)"; mkdir -p "$dir"
  xcrun simctl ui "$ID" appearance $look
  # A busy Mac takes a while to redraw in the new look: settle first, so no picture is caught half-way.
  sleep "${SETTLE:-30}"
  for entry in "${SHOTS[@]}"; do
    name="${entry%%|*}"; args="${entry#*|}"
    [ -n "$ONLY" ] && [[ " $ONLY " != *" $name "* ]] && continue
    # shellcheck disable=SC2086
    xcrun simctl launch --terminate-running-process "$ID" $APP $args -sampleData >/dev/null
    sleep "${WAIT:-6}"
    xcrun simctl io "$ID" screenshot "$dir/$name.png" >/dev/null 2>&1
    echo "$look $name"
  done
done
xcrun simctl terminate "$ID" $APP >/dev/null 2>&1 || true
