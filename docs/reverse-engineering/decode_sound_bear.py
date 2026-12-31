#!/usr/bin/env python3
import argparse
import wave
from pathlib import Path


def decode_samples(data):
    accumulator = 0
    samples = bytearray()
    for value in data:
        delta = value & 0x7f
        if value & 0x80:
            accumulator -= delta
        else:
            accumulator += delta
        sample = (accumulator ^ 0x80) << 8
        samples.extend(sample.to_bytes(2, "little", signed=False))
    return samples


def main():
    parser = argparse.ArgumentParser(description="Decodifica effetti sonori BEAR di HEAD-ON in WAV")
    parser.add_argument("input")
    parser.add_argument("output")
    args = parser.parse_args()
    samples = decode_samples(Path(args.input).read_bytes())
    with wave.open(args.output, "wb") as output:
        output.setnchannels(1)
        output.setsampwidth(2)
        output.setframerate(22050)
        output.writeframes(samples)
    print(f"{args.input}: {len(samples) // 2} campioni, {len(samples) // 44100:.3f} s")


if __name__ == "__main__":
    main()
