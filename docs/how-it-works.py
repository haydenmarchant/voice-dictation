# Draws how-it-works.svg. Edit the text below, then run: python3 docs/how-it-works.py
from pathlib import Path
from html import escape

out = []
def add(s): out.append(s)
def text(x, y, lines, color="#fff", size=15, weight=500, anchor="middle"):
    top = y - (len(lines) - 1) * size * 0.65
    for i, l in enumerate(lines):
        add(f'<text x="{x}" y="{top + i*size*1.3 + size*0.35}" fill="{color}" font-size="{size}" font-weight="{weight}" text-anchor="{anchor}">{escape(l)}</text>')
def box(cx, cy, w, h, fill, lines, color="#fff", r=12):
    add(f'<rect x="{cx-w/2}" y="{cy-h/2}" width="{w}" height="{h}" rx="{r}" fill="{fill}"/>')
    text(cx, cy, lines, color)
def diamond(cx, cy, w, h, lines):
    add(f'<polygon points="{cx},{cy-h/2} {cx+w/2},{cy} {cx},{cy+h/2} {cx-w/2},{cy}" fill="#fbbf24"/>')
    text(cx, cy, lines, "#111", 14)
def arrow(*pts):
    add(f'<polyline points="{" ".join(f"{x},{y}" for x, y in pts)}" fill="none" stroke="#475569" stroke-width="2" marker-end="url(#a)"/>')
def panel(y, h, title, fill="#f1f5f9", color="#334155"):
    add(f'<rect x="20" y="{y}" width="910" height="{h}" rx="14" fill="{fill}"/>')
    text(36, y + 18, [title], color, 14, 700, "start")

panel(15, 135, "1. Record")
panel(175, 165, "2. Transcribe")
panel(385, 130, "3. Enhanced cleanup", "#fce7f3", "#831843")

box(160, 92, 220, 62, "#7c3aed", ["Hold trigger key", "default: Right Option"])
box(460, 92, 220, 62, "#2563eb", ["Hammerspoon", "records with ffmpeg"])
# speech bubble
add('<path d="M660 62 H890 Q906 62 906 78 V106 Q906 122 890 122 H700 L668 140 L676 122 H660 Q644 122 644 106 V78 Q644 62 660 62 Z" fill="#fff" stroke="#64748b" stroke-width="2"/>')
text(775, 92, ["“Let's meet at", "5... no, 6pm.”"], "#0f172a", 16)
arrow((270, 92), (348, 92))
arrow((570, 92), (642, 92))
arrow((775, 123), (775, 163), (160, 163), (160, 224))

box(160, 257, 220, 62, "#2563eb", ["dictate.sh"])
box(460, 257, 220, 62, "#0f766e", ["Whisper server", "detect + transcribe"])
diamond(760, 257, 230, 130, ["English, with no", "Hebrew letters?"])
arrow((270, 257), (348, 257))
arrow((570, 257), (643, 257))

box(160, 455, 220, 68, "#db2777", ["Build the request", "instructions + examples", "+ your words"])
box(460, 455, 230, 68, "#db2777", ["Ollama runs qwen2.5:3b", "localhost:11434/api/chat"])
diamond(760, 455, 220, 100, ["In time, with a", "sensible length?"])
arrow((274, 455), (343, 455))
arrow((575, 455), (648, 455))

# the yes and no answers both leave from the yellow diamond
arrow((760, 322), (760, 362), (240, 362), (240, 419))
text(785, 348, ["yes"], "#166534", 15, 700)
arrow((875, 257), (962, 257), (962, 600), (642, 600))
text(903, 245, ["no"], "#b91c1c", 15, 700)

box(500, 600, 280, 66, "#15803d", ["Output and paste", "“Let's meet at 6pm.”"])
arrow((760, 505), (760, 540), (500, 540), (500, 565))
text(630, 528, ["cleaned text, or the original"], "#334155", 13)

svg = ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 990 650" width="990" height="650" font-family="-apple-system, Helvetica, Arial, sans-serif">'
       '<defs><marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0 0 L10 5 L0 10 z" fill="#475569"/></marker></defs>'
       '<rect width="990" height="650" fill="#fff"/>' + "".join(out) + "</svg>")
Path(__file__).with_name("how-it-works.svg").write_text(svg, encoding="utf-8")
