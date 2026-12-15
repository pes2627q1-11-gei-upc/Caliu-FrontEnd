"""Genera les icones web a partir d'assets/branding/icon.png.

flutter_launcher_icons no permet posar marge a les icones «maskable» ni fer un
favicon diferent, per això les de la web es fan aquí (les d'Android, amb
flutter_launcher_icons.yaml).

Ús:  pip install pillow
     python scripts/generate-web-icons.py
"""

from pathlib import Path

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent.parent
ICON = ROOT / "assets/branding/icon.png"
FLAME = ROOT / "assets/logo-mark.png"
WEB = ROOT / "web"

CREAM = (251, 244, 228)  # #FBF4E4, el fons d'icon.png
# Alçada del logotip a les maskable. La zona segura és un cercle del 80 %.
MASKABLE_LOGO_HEIGHT = 0.65


def resize(image, size):
    return image.resize(size, Image.Resampling.LANCZOS)


def main():
    icon = Image.open(ICON).convert("RGBA")

    # Mateixa icona, però amb el crema fins a les cantonades (sense transparència).
    opaque = Image.new("RGBA", icon.size, CREAM + (255,))
    opaque.alpha_composite(icon)
    opaque = opaque.convert("RGB")

    # Només el logotip (flama i text), retallat.
    difference = ImageChops.difference(opaque, Image.new("RGB", icon.size, CREAM))
    logo = opaque.crop(difference.convert("L").point(lambda v: 255 * (v > 12)).getbbox())

    for size in (192, 512):
        resize(icon, (size, size)).save(WEB / f"icons/Icon-{size}.png")

        height = round(size * MASKABLE_LOGO_HEIGHT)
        width = round(height * logo.width / logo.height)
        maskable = Image.new("RGB", (size, size), CREAM)
        maskable.paste(
            resize(logo, (width, height)), ((size - width) // 2, (size - height) // 2)
        )
        maskable.save(WEB / f"icons/Icon-maskable-{size}.png")

    # iOS pinta de negre la transparència.
    resize(opaque, (180, 180)).save(WEB / "icons/apple-touch-icon.png")

    # Al favicon el text no es llegeix: només la flama.
    flame = Image.open(FLAME).convert("RGBA")
    flame = flame.crop(flame.getbbox())
    size = 32
    flame = resize(flame, (round(size * flame.width / flame.height), size))
    favicon = Image.new("RGBA", (size, size))
    favicon.paste(flame, ((size - flame.width) // 2, 0))
    favicon.save(WEB / "favicon.png")


if __name__ == "__main__":
    main()
