"""Extract 7z archives from a Qt Installer Framework .run without executing it."""

import pathlib
import struct
import sys
import zlib


def extract_archives(installer: pathlib.Path, output: pathlib.Path) -> int:
    data = installer.read_bytes()
    signature = b"7z\xbc\xaf\x27\x1c"
    output.mkdir(parents=True, exist_ok=True)
    offset = 0
    count = 0
    while (start := data.find(signature, offset)) >= 0:
        offset = start + len(signature)
        if start + 32 > len(data):
            continue
        start_crc, next_offset, next_size, next_crc = struct.unpack_from("<IQQI", data, start + 8)
        if zlib.crc32(data[start + 12 : start + 32]) != start_crc:
            continue
        header_start = start + 32 + next_offset
        end = header_start + next_size
        if end > len(data) or zlib.crc32(data[header_start:end]) != next_crc:
            continue
        count += 1
        (output / f"{count:03}.7z").write_bytes(data[start:end])
        offset = end
    return count


if __name__ == "__main__":
    count = extract_archives(pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]))
    if not count:
        raise SystemExit("No valid embedded 7z archives; installer format may have changed")
    print(f"Extracted {count} archive(s)")
