#!/usr/bin/env python3
import argparse
import json
import struct
import uuid
from pathlib import Path

ACTIONS = ("thrust", "gun", "special", "left", "right")
KEY_NAMES = {
    17: "W", 30: "A", 31: "S", 32: "D", 42: "Left Shift",
    54: "Right Shift", 72: "Up Arrow", 75: "Left Arrow", 76: "Keypad 5",
    77: "Right Arrow", 82: "Keypad 0", 200: "Up Arrow", 203: "Left Arrow",
    205: "Right Arrow", 208: "Down Arrow", 29: "Left Ctrl",
}


def rng_stream(seed=0x9AD85):
    while True:
        rotated = ((seed >> 7) | (seed << 25)) & 0xFFFFFFFF
        seed = (seed - rotated) & 0xFFFFFFFF
        yield seed


def decode(data):
    if len(data) != 957:
        raise ValueError(f"dimensione inattesa: {len(data)} invece di 957 byte")
    players = []
    for player in range(2):
        base = player * 100
        actions = {}
        for index, action in enumerate(ACTIONS):
            code = struct.unpack_from("<I", data, base + index * 4)[0]
            guid_offset = base + 20 + index * 16
            guid = str(uuid.UUID(bytes_le=data[guid_offset:guid_offset + 16]))
            actions[action] = {"code": code, "key": KEY_NAMES.get(code, f"DIK_{code}"), "guid": guid}
        players.append(actions)
    random = rng_stream()
    scores = []
    names = []
    for index in range(20):
        score = struct.unpack_from("<I", data, 0xCD + index * 4)[0] ^ (next(random) & 0xFFFF)
        raw_name = bytearray(data[0x11D + index * 32:0x11D + (index + 1) * 32])
        for position in range(32):
            raw_name[position] ^= next(random) & 0xFF
        name = bytes(raw_name).split(b"\0")[0].decode("cp1252")
        scores.append(score)
        names.append(name)
    return {
        "players": players,
        "sound_enabled": data[0xC8] == 0xFF,
        "player_count": data[0xC9],
        "war_mode": data[0xCA] == 0xFF,
        "dual_head": data[0xCB] == 0xFF,
        "music_enabled": data[0xCC] == 0xFF,
        "high_scores": [
            {"table": "primary" if i < 10 else "two_player_war", "rank": i % 10 + 1,
             "score": scores[i], "name": names[i]}
            for i in range(20)
        ],
        "player_names": [
            data[0x39D:0x3AD].split(b"\0")[0].decode("cp1252"),
            data[0x3AD:0x3BD].split(b"\0")[0].decode("cp1252"),
        ],
    }


def main():
    parser = argparse.ArgumentParser(description="Decodifica head-on.cfg")
    parser.add_argument("input")
    parser.add_argument("output", nargs="?")
    args = parser.parse_args()
    result = decode(Path(args.input).read_bytes())
    text = json.dumps(result, ensure_ascii=False, indent=2) + "\n"
    if args.output:
        Path(args.output).write_text(text)
    else:
        print(text, end="")


if __name__ == "__main__":
    main()
