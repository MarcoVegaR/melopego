#!/usr/bin/env python3
"""Render the first-pass Google Play icon and feature graphic.

Requires Pillow. Uses the existing MeloPego mark and system DejaVu Sans fonts.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageFilter


ROOT = Path(__file__).resolve().parents[3]
OUTPUT = Path(__file__).resolve().parents[1] / "assets"
SCALE = 2

BACKGROUND = "#EDE9FE"
INK = "#38206A"
PRIMARY = "#7C3AED"
ACCENT = "#A78BFA"
WHITE = "#FFFFFF"
MUTED = "#62596D"
FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_DIR / name), size * SCALE)


def rounded_card(
    canvas: Image.Image,
    box: tuple[int, int, int, int],
    *,
    radius: int,
    fill: str,
    shadow: bool = True,
) -> None:
    x1, y1, x2, y2 = (round(value * SCALE) for value in box)
    r = radius * SCALE
    if shadow:
        layer = Image.new("RGBA", canvas.size)
        draw = ImageDraw.Draw(layer)
        draw.rounded_rectangle(
            (x1, y1 + 8 * SCALE, x2, y2 + 8 * SCALE),
            radius=r,
            fill=(31, 18, 58, 44),
        )
        layer = layer.filter(ImageFilter.GaussianBlur(12 * SCALE))
        canvas.alpha_composite(layer)
    ImageDraw.Draw(canvas).rounded_rectangle((x1, y1, x2, y2), radius=r, fill=fill)


def text(
    draw: ImageDraw.ImageDraw,
    position: tuple[int, int],
    value: str,
    size: int,
    fill: str,
    *,
    bold: bool = False,
) -> None:
    draw.text(
        (position[0] * SCALE, position[1] * SCALE),
        value,
        font=font("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf", size),
        fill=fill,
    )


def render_icon() -> None:
    source = Image.open(ROOT / "assets/branding/melopego.png").convert("RGBA")
    mark = source.resize((512, 512), Image.Resampling.LANCZOS)
    mark.save(OUTPUT / "play-icon-512.png", optimize=True)


def render_feature_graphic() -> None:
    size = (1024 * SCALE, 500 * SCALE)
    canvas = Image.new("RGBA", size, BACKGROUND)
    draw = ImageDraw.Draw(canvas)

    # A deep Violet field gives the copy contrast; the curved edge echoes the
    # orbital motion in the existing mark without repeating the launcher icon.
    draw.ellipse(
        (-430 * SCALE, -380 * SCALE, 715 * SCALE, 900 * SCALE),
        fill=INK,
    )
    draw.arc(
        (505 * SCALE, 10 * SCALE, 1055 * SCALE, 560 * SCALE),
        start=204,
        end=337,
        fill=ACCENT,
        width=3 * SCALE,
    )
    draw.arc(
        (545 * SCALE, 42 * SCALE, 1015 * SCALE, 512 * SCALE),
        start=204,
        end=337,
        fill="#C4B5FD",
        width=2 * SCALE,
    )

    # Deliberately plain, useful Spanish copy rather than a promotional claim.
    text(draw, (62, 72), "MeloPego", 25, "#D8CCFF", bold=True)
    draw.rounded_rectangle(
        (62 * SCALE, 120 * SCALE, 103 * SCALE, 125 * SCALE),
        radius=2 * SCALE,
        fill=ACCENT,
    )
    text(draw, (62, 151), "Tus datos,", 49, WHITE, bold=True)
    text(draw, (62, 211), "siempre a mano.", 43, WHITE, bold=True)
    text(draw, (64, 295), "Guarda una vez.", 21, "#E9E2FF")
    text(draw, (64, 327), "Comparte cuando quieras.", 21, "#E9E2FF")

    # Back card: an address example.
    back = Image.new("RGBA", (350 * SCALE, 172 * SCALE))
    rounded_card(back, (0, 0, 350, 172), radius=22, fill="#F5F1FF")
    back_draw = ImageDraw.Draw(back)
    text(back_draw, (25, 22), "DIRECCIÓN", 13, PRIMARY, bold=True)
    text(back_draw, (25, 57), "Casa", 22, INK, bold=True)
    text(back_draw, (25, 96), "Calle de muestra, 123", 15, MUTED)
    text(back_draw, (25, 124), "Caracas", 15, MUTED)
    back = back.rotate(8, resample=Image.Resampling.BICUBIC, expand=True)
    canvas.alpha_composite(back, (1170, 24))

    # Front card: a masked, fictional account card that communicates storage
    # and copy actions without naming a bank or suggesting payment processing.
    front = Image.new("RGBA", (390 * SCALE, 235 * SCALE))
    rounded_card(front, (0, 0, 390, 235), radius=23, fill=WHITE)
    front_draw = ImageDraw.Draw(front)
    text(front_draw, (26, 23), "DATOS BANCARIOS", 13, PRIMARY, bold=True)
    text(front_draw, (26, 60), "Cuenta familiar", 21, INK, bold=True)
    text(front_draw, (26, 103), "Banco de muestra", 15, MUTED)
    front_draw.rounded_rectangle(
        (26 * SCALE, 143 * SCALE, 222 * SCALE, 191 * SCALE),
        radius=13 * SCALE,
        fill=BACKGROUND,
    )
    text(front_draw, (41, 155), "•••• 0147", 17, INK, bold=True)
    front_draw.rounded_rectangle(
        (254 * SCALE, 143 * SCALE, 364 * SCALE, 191 * SCALE),
        radius=13 * SCALE,
        fill=INK,
    )
    text(front_draw, (274, 156), "Copiar", 15, WHITE, bold=True)
    front = front.rotate(-4, resample=Image.Resampling.BICUBIC, expand=True)
    canvas.alpha_composite(front, (1090, 462))

    result = canvas.convert("RGB").resize((1024, 500), Image.Resampling.LANCZOS)
    result.save(OUTPUT / "feature-graphic-1024x500.png", optimize=True)


if __name__ == "__main__":
    OUTPUT.mkdir(parents=True, exist_ok=True)
    render_icon()
    render_feature_graphic()
