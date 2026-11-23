"""Chapter timecodes for a recorded demo, from the recorder's index.json.

python3 chapters.py <framesdir>/index.json [labels.tsv]

Prints one line per step: the video time where the demo's data-mark first changes
to that step, as m:ss, then the mark (or its label). labels.tsv: "<mark>\t<label>"
per line, for marks you want to rename (e.g. "inbox\tВсе диалоги в одном окне").
Video time equals stage time: encode.swift resamples stage milliseconds 1:1.
"""
import json
import sys


def main(argv):
    idx = json.load(open(argv[0], encoding="utf-8"))
    labels = {}
    if len(argv) > 1:
        for line in open(argv[1], encoding="utf-8"):
            if "\t" in line:
                k, v = line.rstrip("\n").split("\t", 1)
                labels[k] = v
    last = None
    for f in idx:
        m = f.get("m")
        if not m or m == last:
            continue
        last = m
        s = int(f["t"] // 1000)
        print(f"{s // 60}:{s % 60:02d} {labels.get(m, m)}")
    end = idx[-1]["t"] / 1000
    print(f"# loop length {end:.1f} s")


if __name__ == "__main__":
    main(sys.argv[1:])
