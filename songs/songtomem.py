from pathlib import Path

text = Path("songs/song.txt").read_text()
with open("songs/song.mem", "w") as f:
    for ch in text:
        f.write(f"{ord(ch):08x}\n")
    f.write("ffffffff\n")
