#!/usr/bin/env python3
import argparse
import struct
from pathlib import Path

from PIL import Image

MAGIC = b"BEAR3zzzz"


def read_bear(path):
    data = Path(path).read_bytes()
    if len(data) < 16 or data[:9] != MAGIC:
        raise ValueError(f"{path}: header BEAR3 non valido")
    image_type = data[9]
    channels = data[10]
    width, height = struct.unpack_from("<HH", data, 11)
    colors = data[15] + 1
    cursor = 16
    palette = None
    if image_type == 1:
        end = cursor + colors * 3
        if end > len(data):
            raise ValueError(f"{path}: tavolozza troncata")
        palette = [tuple(data[i:i + 3]) for i in range(cursor, end, 3)]
        cursor = end
    elif image_type != 2:
        raise ValueError(f"{path}: tipo BEAR sconosciuto {image_type}")

    expected = width * height
    pixels = bytearray()
    value = 0
    remaining = 0
    while len(pixels) < expected:
        if remaining == 0:
            if cursor >= len(data):
                raise ValueError(f"{path}: flusso RLE troncato a {len(pixels)}/{expected} pixel")
            control = data[cursor]
            cursor += 1
            if control < colors:
                value = control
                remaining = 1
            else:
                remaining = control - colors + 1
        take = min(remaining, expected - len(pixels))
        pixels.extend([value] * take)
        remaining -= take

    return {
        "path": str(path),
        "type": image_type,
        "channels": channels,
        "width": width,
        "height": height,
        "colors": colors,
        "palette": palette,
        "pixels": bytes(pixels),
        "consumed": cursor,
        "trailing": len(data) - cursor,
    }


def save_png(image, output, palette_from=None, palette_offset=0):
    palette = image["palette"]
    if palette_from is not None:
        source = read_bear(palette_from)
        if source["palette"] is None:
            raise ValueError(f"{palette_from}: il file non contiene una tavolozza")
        palette = [(0, 0, 0)] * palette_offset + source["palette"]
    if palette is None:
        palette = [(i, i, i) for i in range(256)]
    if len(palette) > 256:
        raise ValueError("la tavolozza supera 256 colori")
    palette += [(0, 0, 0)] * (256 - len(palette))
    result = Image.frombytes("P", (image["width"], image["height"]), image["pixels"])
    result.putpalette([channel for rgb in palette for channel in rgb])
    result.save(output)


def main():
    parser = argparse.ArgumentParser(description="Decodifica immagini BEAR3 di HEAD-ON")
    parser.add_argument("input")
    parser.add_argument("output")
    parser.add_argument("--palette-from")
    parser.add_argument("--palette-offset", type=int, default=0)
    args = parser.parse_args()
    image = read_bear(args.input)
    save_png(image, args.output, args.palette_from, args.palette_offset)
    print(
        f"{args.input}: {image['width']}x{image['height']}, "
        f"tipo={image['type']}, colori={image['colors']}, "
        f"consumati={image['consumed']}, trailing={image['trailing']}"
    )


if __name__ == "__main__":
    main()
