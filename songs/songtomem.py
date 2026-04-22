from pathlib import Path

NUM_SONGS = 3
SONG_FILES = [Path(f"songs/song{i}.txt") for i in range(NUM_SONGS)]

texts = []
for p in SONG_FILES:
    texts.append(p.read_text() if p.exists() else "")

header_size = NUM_SONGS
offsets = []
body = []
pos = header_size

for text in texts:
    offsets.append(pos)
    for ch in text:
        body.append(f"{ord(ch):08x}")
        pos += 1
    body.append("00000000")  # per-song terminator (0 triggers done)
    pos += 1

with open("songs/song.mem", "w") as f:
    for off in offsets:
        f.write(f"{off:08x}\n")
    for w in body:
        f.write(f"{w}\n")
