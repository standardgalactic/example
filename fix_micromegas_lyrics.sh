#!/usr/bin/env bash

set -euo pipefail

base="The Measure of Things Unseen"
txt="${base}.txt"
vtt="${base}.vtt"

[[ -f "$txt" && -f "$vtt" ]] || {
    echo "Missing TXT or VTT file." >&2
    exit 1
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/lyrics.txt" <<'EOF'
From Sirius came a pilgrim tall, beyond the bounds of earthly ken,
Who deemed the heavens a narrow hall, and stars the dwelling lamps of men.
Through gulfs where ancient suns expire, where neither bell nor tongue is heard,
He sought the law beneath the fire, the truth antecedent to the word.
Upon the rings of Saturn stood a scholar of diminutive frame,
Who spoke of evil and of good, and gave each ignorance a name.
“Good sir,” quoth he, “what things endure when all our instruments decay?”
“No knowledge yet hath been made sure that cannot bear its proofs away.”
O measure not the world by thee, nor deem thy little compass whole;
The mote that sails the boundless sea may harbour worlds beyond thy soul.
What neither crown nor creed may bind, what neither age nor flame may sever,
Is that which, through the death of kind, finds means to be continued ever.
They found upon a speck of stone a race that wrought with iron hands,
Each monarch claiming for his own the rivers, firmaments, and lands.
They built machines of wondrous art to reckon profit, debt, and grain,
Yet could not teach the human heart to spare its brethren needless pain.
“What mighty engines ye possess! What palaces of numbered thought! Yet still ye labour
In distress for baubles neither earned nor wrought. Ye make the servant
Swifter still, yet leave the ancient burden laid;
And call it progress when the mill grinds finer dust for richer trade.”
O measure not the world by thee, nor deem thy little compass whole;
The mote that sails the boundless sea may harbour worlds beyond thy soul.
What neither crown nor creed may bind, what neither age nor flame may sever,
Is that which, through the death of kind, finds means to be continued ever.
A doctor rose with learned mien and swore the heavens were made for man;
He spoke of things he ne'er had seen, and named his ignorance a plan.
The giant laughed till mountains shook, till oceans trembled in their bed,
Then gave the sage an empty book wherein no falsehood might be read.
For truth is not the golden seal, nor wisdom what the victors write;
The wound that doctrine cannot heal shall yet return to plague the night.
Preserve the means whereby ye err, and means whereby ye mend the same;
Let no immortal register confound the evidence with fame.
“Build thou no throne for intellect, nor gild the chains that bind the poor;
Let every engine ye perfect make less the grief that men endure.
Turn rivers through the barren lands, and draw the fire from depths below,
That knowledge, passing through thy hands, may leave a world wherein to grow.”
O measure not the world by thee, for thou art but a passing form;
A knot within eternity, a little shelter in the storm.
And when thy sun hath ceased to burn, and time hath worn away thy name,
May other minds arise to learn without inheriting thy shame.
From Sirius unto Saturn's shore, beyond the last terrestrial sea,
The pilgrim sought for evermore what might survive what ceased to be.
And in the book no word was found, no final law, no sacred key;
For wisdom hath no earthly bound, nor truth a last authority.
EOF

# Validate the original segment counts.

expected=$(wc -l < "$tmp/lyrics.txt")
actual_txt=$(awk 'NF {n++} END {print n+0}' "$txt")
actual_vtt=$(grep -c -- '-->' "$vtt")

if [[ "$expected" -ne "$actual_txt" ||
      "$expected" -ne "$actual_vtt" ]]; then
    echo "Segment count mismatch." >&2
    echo "Expected: $expected" >&2
    echo "TXT:      $actual_txt" >&2
    echo "VTT:      $actual_vtt" >&2
    exit 1
fi

# Replace subtitle text while preserving timestamps.

awk '
    NR == FNR {
        lyrics[++total] = $0
        next
    }

    /-->/ {
        print
        print lyrics[++cue]
        replacing = 1
        next
    }

    /^[[:space:]]*$/ {
        print
        replacing = 0
        next
    }

    !replacing {
        print
    }

    END {
        if (cue != total)
            exit 1
    }
' "$tmp/lyrics.txt" "$vtt" > "$tmp/corrected.vtt"

# Preserve the original files on the first run.

[[ -e "$txt.bak" ]] || cp -p -- "$txt" "$txt.bak"
[[ -e "$vtt.bak" ]] || cp -p -- "$vtt" "$vtt.bak"

# Install the corrected versions.

cat "$tmp/lyrics.txt" > "$txt"
cat "$tmp/corrected.vtt" > "$vtt"

echo "Corrected $expected lyric segments in both files."
echo "Original timestamps preserved."
echo "Original files retained as .bak backups."
