"""Generate smooth, multi-color, anti-aliased RGBA PNG icons for Instinct 3 AMOLED via rsvg-convert."""

from pathlib import Path
import subprocess
import tempfile

from PIL import Image

OUT = Path(__file__).resolve().parents[1] / "resources-amoled/drawables"


def render_svg(svg, width, height, filename, opacity=1.0):
    OUT.mkdir(parents=True, exist_ok=True)
    oversample = 4
    with tempfile.TemporaryDirectory() as work:
        src = Path(work) / "icon.svg"
        big = Path(work) / "icon-4x.png"
        src.write_text(svg, encoding="utf-8")
        subprocess.run(
            ["rsvg-convert", "-w", str(width * oversample), "-h", str(height * oversample), "-o", str(big), str(src)],
            check=True,
        )
        with Image.open(big) as img:
            final = img.convert("RGBA").resize((width, height), Image.Resampling.LANCZOS)
            if opacity < 1.0:
                r, g, b, a = final.split()
                a = a.point(lambda v: int(round(v * opacity)))
                final = Image.merge("RGBA", (r, g, b, a))
            final.save(OUT / filename, optimize=True)


def beach_svg():
    return """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <defs>
    <radialGradient id="sunGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#FFE885" stop-opacity="0.45"/>
      <stop offset="65%" stop-color="#FF9F33" stop-opacity="0.14"/>
      <stop offset="100%" stop-color="#FF9F33" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="coral" x1="15%" y1="0%" x2="85%" y2="100%">
      <stop offset="0%" stop-color="#FF7852"/>
      <stop offset="55%" stop-color="#FF4F38"/>
      <stop offset="100%" stop-color="#D92E26"/>
    </linearGradient>
    <linearGradient id="cream" x1="15%" y1="0%" x2="85%" y2="100%">
      <stop offset="0%" stop-color="#FFF5CC"/>
      <stop offset="55%" stop-color="#FFD96B"/>
      <stop offset="100%" stop-color="#F5A62E"/>
    </linearGradient>
    <linearGradient id="pole" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#F0D09E"/>
      <stop offset="100%" stop-color="#A87948"/>
    </linearGradient>
    <linearGradient id="board" x1="10%" y1="0%" x2="90%" y2="100%">
      <stop offset="0%" stop-color="#7AF7E8"/>
      <stop offset="55%" stop-color="#22C8D8"/>
      <stop offset="100%" stop-color="#0E7FA8"/>
    </linearGradient>
    <linearGradient id="sand" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#FFD470"/>
      <stop offset="100%" stop-color="#CF8B2A"/>
    </linearGradient>
    <linearGradient id="wave" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#29B6FF"/>
      <stop offset="50%" stop-color="#5CEAD6"/>
      <stop offset="100%" stop-color="#299CFF"/>
    </linearGradient>
  </defs>

  <!-- Soft warm sun glow behind umbrella -->
  <circle cx="28" cy="24" r="24" fill="url(#sunGlow)"/>

  <!-- Surfboard planted in the sand on the right (matching original beach-season silhouette) -->
  <g transform="rotate(14 46 38)">
    <path d="M46 17 C51.8 23.5 53.6 34.5 52.0 51.5 L40.0 51.5 C38.4 34.5 40.2 23.5 46 17 Z" fill="url(#board)"/>
    <path d="M46 19.5 C47.3 25 47.6 36 47.2 50.5 L44.8 50.5 C44.4 36 44.7 25 46 19.5 Z" fill="#FFF4CF" opacity="0.92"/>
    <path d="M40.8 34.5 L51.2 34.5 L51.6 37.8 L40.4 37.8 Z" fill="#FF6B47" opacity="0.92"/>
  </g>

  <!-- Tilted beach umbrella on the left -->
  <g transform="rotate(-24 26 30)">
    <!-- Pole -->
    <rect x="24.2" y="10.5" width="3.6" height="44" rx="1.8" fill="url(#pole)"/>
    <!-- Canopy base (coral) -->
    <path d="M5.5 28.5 C6.5 16.0 15.2 11.2 26.0 11.2 C36.8 11.2 45.5 16.0 46.5 28.5 C43.2 26.7 39.8 26.7 36.6 28.5 C33.1 26.5 29.6 26.5 26.0 28.5 C22.4 26.5 18.9 26.5 15.4 28.5 C12.2 26.7 8.8 26.7 5.5 28.5 Z" fill="url(#coral)"/>
    <!-- Symmetric sunlit gold/cream panels -->
    <path d="M26.0 11.2 C20.4 12.2 16.5 18.6 15.4 28.5 C18.9 26.5 22.4 26.5 26.0 28.5 C29.6 26.5 33.1 26.5 36.6 28.5 C35.5 18.6 31.6 12.2 26.0 11.2 Z" fill="url(#cream)"/>
    <!-- Symmetric center coral rib panel -->
    <path d="M26.0 11.2 C23.2 14.5 22.0 20.5 21.8 27.6 C23.2 27.4 24.6 27.8 26.0 28.5 C27.4 27.8 28.8 27.4 30.2 27.6 C30.0 20.5 28.8 14.5 26.0 11.2 Z" fill="url(#coral)"/>
    <!-- Top finial -->
    <circle cx="26.0" cy="10.2" r="2.2" fill="#FFE699"/>
  </g>

  <!-- Warm golden sand hill -->
  <path d="M12 53.5 C20 46.8 34 45.6 54 53.2 C45 55.6 22 56.0 12 53.5 Z" fill="url(#sand)"/>

  <!-- Crisp sparkling ocean wave ripples at bottom -->
  <path d="M5.5 55.5 Q12.5 51.2 19.5 55.5 T33.5 55.5 T47.5 55.5 T58.5 55.0" fill="none" stroke="url(#wave)" stroke-width="3.2" stroke-linecap="round"/>
  <path d="M13 60.2 Q20 57.2 27 60.2 T41 60.2 T53 59.8" fill="none" stroke="#1E82D6" stroke-width="2.2" stroke-linecap="round" opacity="0.75"/>
</svg>"""


def zen_svg():
    return """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <defs>
    <radialGradient id="aura" cx="50%" cy="46%" r="48%">
      <stop offset="0%" stop-color="#4CC9FF" stop-opacity="0.34"/>
      <stop offset="55%" stop-color="#3A6CF0" stop-opacity="0.16"/>
      <stop offset="100%" stop-color="#3A6CF0" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="body" gradientUnits="userSpaceOnUse" x1="32" y1="11" x2="32" y2="56">
      <stop offset="0%" stop-color="#E2FAFF"/>
      <stop offset="32%" stop-color="#6DD5FF"/>
      <stop offset="68%" stop-color="#3B8BFF"/>
      <stop offset="100%" stop-color="#7568FF"/>
    </linearGradient>
    <linearGradient id="halo" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#7CE6FF" stop-opacity="0.85"/>
      <stop offset="100%" stop-color="#6B74FF" stop-opacity="0.35"/>
    </linearGradient>
    <linearGradient id="ripple" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#3B8BFF" stop-opacity="0.25"/>
      <stop offset="50%" stop-color="#7CE6FF" stop-opacity="0.9"/>
      <stop offset="100%" stop-color="#3B8BFF" stop-opacity="0.25"/>
    </linearGradient>
  </defs>

  <!-- Calm atmospheric glow -->
  <circle cx="32" cy="30" r="28" fill="url(#aura)"/>

  <!-- Serene Zen Enso-inspired halo arc -->
  <path d="M14.5 34.5 A19 19 0 1 1 49.5 34.5" fill="none" stroke="url(#halo)" stroke-width="2.4" stroke-linecap="round"/>

  <!-- Meditating figure in lotus pose (faithful to original zen-season silhouette) -->
  <!-- Head -->
  <circle cx="32" cy="17.2" r="5.5" fill="url(#body)"/>

  <!-- Torso, arms resting gracefully on knees, and crossed lotus legs -->
  <path d="
    M32 24.4
    C27.2 24.4 24.0 26.8 22.4 30.8
    L19.0 38.2
    L12.6 40.4
    C10.8 41.0 10.6 43.6 12.6 44.2
    L18.4 45.6
    C15.0 46.8 14.0 50.8 16.4 53.0
    C18.4 54.8 22.2 54.8 27.6 53.4
    L32.0 52.2
    L36.4 53.4
    C41.8 54.8 45.6 54.8 47.6 53.0
    C50.0 50.8 49.0 46.8 45.6 45.6
    L51.4 44.2
    C53.4 43.6 53.2 41.0 51.4 40.4
    L45.0 38.2
    L41.6 30.8
    C40.0 26.8 36.8 24.4 32 24.4 Z
  " fill="url(#body)"/>

  <!-- Clean negative-space cutouts between torso and arms so posture reads unmistakably -->
  <path d="M25.6 31.5 L21.8 39.8 L25.8 41.0 L26.6 33.2 Z" fill="#040B16" opacity="0.92"/>
  <path d="M38.4 31.5 L42.2 39.8 L38.2 41.0 L37.4 33.2 Z" fill="#040B16" opacity="0.92"/>

  <!-- Subtle lotus fold separation -->
  <path d="M23.0 47.4 Q32 49.4 41.0 47.4" fill="none" stroke="#061224" stroke-width="1.8" stroke-linecap="round" opacity="0.65"/>

  <!-- Calm serene water/ground reflection line -->
  <path d="M12 58.6 Q32 61.6 52 58.6" fill="none" stroke="url(#ripple)" stroke-width="2.2" stroke-linecap="round"/>
</svg>"""


def sun_event_svg(sunrise):
    if sunrise:
        chevron = '<path d="M9.0 7.0 L13.0 2.4 L17.0 7.0" fill="none" stroke="#FFF0A0" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"/>'
        sun_top = "#FFF2A6"
        sun_bot = "#FFA826"
        horizon = "#FFB838"
    else:
        chevron = '<path d="M9.0 2.6 L13.0 7.2 L17.0 2.6" fill="none" stroke="#FF9B42" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"/>'
        sun_top = "#FFC85E"
        sun_bot = "#FF5E33"
        horizon = "#FF8638"

    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 26 22">
  <defs>
    <linearGradient id="sg" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="{sun_top}"/>
      <stop offset="100%" stop-color="{sun_bot}"/>
    </linearGradient>
  </defs>
  {chevron}
  <path d="M5.4 17.2 A7.6 7.6 0 0 1 20.6 17.2 Z" fill="url(#sg)"/>
  <rect x="1.8" y="18.2" width="22.4" height="2.4" rx="1.2" fill="{horizon}"/>
</svg>"""


def launcher_svg():
    return """<svg width="60" height="60" viewBox="0 0 60 60" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#142A45"/>
      <stop offset="100%" stop-color="#07111F"/>
    </linearGradient>
    <linearGradient id="arc" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#FF8C33"/>
      <stop offset="50%" stop-color="#FFD466"/>
      <stop offset="100%" stop-color="#FF8C33"/>
    </linearGradient>
  </defs>
  <circle cx="30" cy="30" r="29" fill="url(#bg)"/>
  <circle cx="30" cy="30" r="18" fill="none" stroke="#223D5C" stroke-width="3.5"/>
  <path d="M16 41 A18 18 0 1 1 44 41" fill="none" stroke="url(#arc)" stroke-width="4.5" stroke-linecap="round"/>
  <circle cx="30" cy="12" r="5.5" fill="#FFE68C"/>
  <circle cx="30" cy="12" r="2.6" fill="#FFFFFF"/>
</svg>"""


def main():
    render_svg(beach_svg(), 38, 38, "beach-season.png")
    render_svg(beach_svg(), 38, 38, "beach-season-dim.png", opacity=0.50)
    render_svg(beach_svg(), 36, 36, "beach-season-glance.png")
    render_svg(zen_svg(), 38, 38, "zen-season.png")
    render_svg(zen_svg(), 38, 38, "zen-season-dim.png", opacity=0.50)
    render_svg(zen_svg(), 36, 36, "zen-season-glance.png")
    render_svg(sun_event_svg(True), 26, 22, "sun-rise.png")
    render_svg(sun_event_svg(False), 26, 22, "sun-set.png")
    (OUT / "launcher_icon.svg").write_text(launcher_svg(), encoding="utf-8")


if __name__ == "__main__":
    main()
