"""Local wallpaper gallery and persistent selection."""

from contextlib import contextmanager
import fcntl
import filecmp
import json
import os
from pathlib import Path
import subprocess
import shutil
import tempfile

from PIL import Image, ImageOps


STATE = Path(os.environ.get("GOYDA_STATE_DIR", Path.home() / ".local/state/goyda-orbit"))
CURRENT = STATE / "wallpaper.png"
METADATA = STATE / "wallpaper.json"
GALLERY = Path(os.environ.get("GOYDA_WALLPAPERS", Path(__file__).resolve().parents[3] / "assets/wallpapers"))
DEFAULT = Path(os.environ.get("GOYDA_DEFAULT_WALLPAPER", GALLERY / "space-mocha.png"))
EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".bmp"}
USER_GALLERY = Path.home() / "Pictures" / "Wallpapers"
NAMES = {
    "space-mocha": "Space Mocha",
    "spaceman": "Spaceman",
    "bhole": "Event Horizon",
    "blackhole": "Black Hole",
    "tahu26": "Blue Silk",
    "Walp2": "Dusk",
    "nih_wall": "Quiet Night",
}


def display_name(path):
    return NAMES.get(path.stem, path.stem.replace("_", " ").replace("-", " "))


def gallery():
    for directory in (GALLERY, USER_GALLERY):
        if directory.is_dir():
            yield from sorted(
                path for path in directory.iterdir()
                if path.is_file() and path.suffix.lower() in EXTENSIONS
            )


def import_image(path):
    source = Path(path).expanduser().resolve(strict=True)
    with Image.open(source) as image:
        image.verify()
    if source.parent in (GALLERY.resolve(), USER_GALLERY.resolve()):
        return source
    USER_GALLERY.mkdir(parents=True, exist_ok=True)
    candidate = USER_GALLERY / source.name
    index = 2
    while candidate.exists():
        if candidate.is_file() and filecmp.cmp(source, candidate, shallow=False):
            return candidate
        candidate = USER_GALLERY / f"{source.stem}-{index}{source.suffix}"
        index += 1
    created = False
    try:
        with source.open("rb") as original, candidate.open("xb") as destination:
            created = True
            shutil.copyfileobj(original, destination)
    except OSError:
        if created:
            candidate.unlink(missing_ok=True)
        raise
    return candidate


def selection():
    try:
        saved = json.loads(METADATA.read_text())
        if isinstance(saved, dict) and isinstance(saved.get("name"), str):
            return saved
    except (OSError, ValueError):
        pass
    return {"name": display_name(DEFAULT), "source": str(DEFAULT)}


@contextmanager
def selection_lock():
    STATE.mkdir(parents=True, exist_ok=True)
    with (STATE / "wallpaper.lock").open("a") as lock:
        fcntl.flock(lock.fileno(), fcntl.LOCK_EX)
        yield


def atomic_write(path, writer):
    STATE.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=STATE, suffix=path.suffix, delete=False) as temporary:
        temporary_path = Path(temporary.name)
    try:
        writer(temporary_path)
        temporary_path.replace(path)
    finally:
        temporary_path.unlink(missing_ok=True)


def save_wallpaper(path):
    source = Path(path).expanduser().resolve(strict=True)
    with Image.open(source) as image:
        converted = ImageOps.exif_transpose(image).convert("RGB")
        atomic_write(CURRENT, lambda target: converted.save(target, format="PNG", compress_level=3))
    info = {"name": display_name(source), "source": str(source)}
    atomic_write(METADATA, lambda target: target.write_text(json.dumps(info, ensure_ascii=False)))
    return info


def ensure_wallpaper():
    with selection_lock():
        if not CURRENT.is_file() or CURRENT.stat().st_size == 0:
            save_wallpaper(DEFAULT)


def apply_wallpaper(path):
    with selection_lock():
        info = save_wallpaper(path)
    # Hyprpaper reads the same selected image on every output, including
    # monitors connected later. The service also restores it on login.
    subprocess.run(
        ["systemctl", "--user", "restart", "hyprpaper.service"],
        check=True, timeout=15,
    )
    return info
