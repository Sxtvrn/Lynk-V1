"""Builds docs/diagrams/architecture.svg and architecture.drawio from one spec.
Run: python docs/diagrams/build_architecture.py   (edit the .drawio in draw.io / diagrams.net for manual tweaks)."""
import os
from xml.sax.saxutils import escape
HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 1130, 500
BLUE, BLUE_F = "#2563eb", "#eaf2ff"
GREEN, GREEN_F = "#16a34a", "#eaf8ef"
GREY, WHITE = "#475569", "#ffffff"
ORANGE, ORANGE_F = "#d97706", "#fff4e0"
# id: (x, y, w, h, text, fill, stroke, kind)
G = {
 "rocket": (20, 60, 500, 380, "ROCKET", BLUE_F, BLUE, "group"),
 "ground": (620, 60, 490, 380, "GROUND", GREEN_F, GREEN, "group"),
 "bmp": (40, 110, 110, 56, "BMP280\nbarometer", WHITE, BLUE, "box"),
 "mpu": (40, 190, 110, 56, "MPU6050\nIMU", WHITE, BLUE, "box"),
 "nano": (205, 110, 140, 150, "Arduino Nano\nflight computer\n\ncomplementary filter\n(roll, pitch)\nbarometric apogee\ndetection", WHITE, BLUE, "box"),
 "nrf": (400, 110, 100, 56, "nRF24L01\nradio", WHITE, BLUE, "box"),
 "servo": (400, 200, 100, 56, "Servo\nnose-cone\nejection", ORANGE_F, ORANGE, "box"),
 "nano2": (205, 340, 140, 70, "Arduino Nano\nSD logger", WHITE, BLUE, "box"),
 "sd": (400, 340, 100, 70, "SD card\nCSV every 0.5 s", WHITE, BLUE, "box"),
 "gnrf": (640, 110, 100, 56, "nRF24L01\nradio", WHITE, GREEN, "box"),
 "rx": (790, 95, 150, 86, "Arduino\nreceiver\ncommands, countdown", WHITE, GREEN, "box"),
 "led": (980, 100, 110, 56, "NeoPixel strip\ncountdown", WHITE, GREEN, "box"),
 "ign": (980, 190, 110, 56, "Igniter output\n(transistor)", WHITE, GREEN, "box"),
 "pc": (770, 330, 190, 90, "PC · Processing GUI\nlive altitude, 3D attitude,\ncharts, commands, CSV", WHITE, GREEN, "box"),
}
# (from, to, label, style, start/end arrows, (x1,y1,x2,y2) as drawn)
E = [
 ("bmp", "nano", "I²C", "solid", "end", (150, 138, 205, 138)),
 ("mpu", "nano", "I²C", "solid", "end", (150, 218, 205, 218)),
 ("nano", "nrf", "SPI", "solid", "both", (345, 138, 400, 138)),
 ("nano", "servo", "pin 3", "solid", "end", (345, 228, 400, 228)),
 ("nano", "nano2", "UART: altitude, roll, pitch", "solid", "end", (275, 260, 275, 340)),
 ("nano2", "sd", "", "solid", "end", (345, 375, 400, 375)),
 ("nrf", "gnrf", "2.4 GHz · ch 2\n250 kbps · 0 dBm", "dash", "both", (500, 138, 640, 138)),
 ("gnrf", "rx", "SPI", "solid", "both", (740, 138, 790, 138)),
 ("rx", "led", "", "solid", "end", (940, 128, 980, 128)),
 ("rx", "ign", "", "solid", "end", (940, 160, 980, 218)),
 ("rx", "pc", "USB serial 9600", "solid", "both", (865, 181, 865, 330)),
]
def svg():
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" font-family="Segoe UI, Helvetica, Arial, sans-serif">',
         '<defs><marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#334155"/></marker></defs>',
         f'<rect width="{W}" height="{H}" rx="14" fill="#ffffff"/>',
         f'<text x="{W/2}" y="34" text-anchor="middle" font-size="22" font-weight="700" fill="#0f172a">LYNK system architecture</text>']
    for k, (x, y, w, h, t, f, s, kind) in G.items():
        if kind == "group":
            o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="14" fill="{f}" stroke="{s}" stroke-width="2"/>')
            o.append(f'<text x="{x+16}" y="{y+26}" font-size="14" font-weight="700" letter-spacing="2" fill="{s}">{t}</text>')
    for a, b, lab, st, arr, (x1, y1, x2, y2) in E:
        dash = ' stroke-dasharray="7 5"' if st == "dash" else ""
        ms = ' marker-start="url(#a)"' if arr == "both" else ""
        o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#334155" stroke-width="2"{dash}{ms} marker-end="url(#a)"/>')
        if lab:
            ls = lab.split("\n"); vertical = x1 == x2
            cx, cy = (x1 + x2) / 2, (y1 + y2) / 2
            for i, line in enumerate(ls):
                if vertical:
                    o.append(f'<text x="{cx+8}" y="{cy+4+i*14}" font-size="11.5" fill="#334155">{escape(line)}</text>')
                else:
                    o.append(f'<text x="{cx}" y="{cy-8-(len(ls)-1-i)*14}" text-anchor="middle" font-size="11.5" fill="#334155">{escape(line)}</text>')
    for k, (x, y, w, h, t, f, s, kind) in G.items():
        if kind != "box": continue
        o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="9" fill="{f}" stroke="{s}" stroke-width="2"/>')
        ls = t.split("\n"); lh = 16; y0 = y + h / 2 - (len(ls) - 1) * lh / 2 + 5
        for i, line in enumerate(ls):
            bold = ' font-weight="700"' if i == 0 else ""
            col = "#0f172a" if i == 0 else "#475569"
            o.append(f'<text x="{x+w/2}" y="{y0+i*lh}" text-anchor="middle" font-size="{13.5 if i==0 else 12}"{bold} fill="{col}">{escape(line)}</text>')
    o.append(f'<text x="{W/2}" y="{H-18}" text-anchor="middle" font-size="12" fill="#64748b">Sources: firmware/*, hardware/pcb. Dashed line = radio link.</text></svg>')
    return "\n".join(o)
def drawio():
    cells = ['<mxCell id="0"/>', '<mxCell id="1" parent="0"/>']
    for k, (x, y, w, h, t, f, s, kind) in G.items():
        txt = escape(t).replace("\n", "&#xa;")
        if kind == "group":
            st = f"rounded=1;arcSize=4;fillColor={f};strokeColor={s};strokeWidth=2;verticalAlign=top;align=left;spacingLeft=14;spacingTop=6;fontStyle=1;fontColor={s};fontSize=14;"
        else:
            st = f"rounded=1;whiteSpace=wrap;html=0;fillColor={f};strokeColor={s};strokeWidth=2;fontColor=#0f172a;fontSize=12;"
        cells.append(f'<mxCell id="{k}" value="{txt}" style="{st}" vertex="1" parent="1"><mxGeometry x="{x}" y="{y}" width="{w}" height="{h}" as="geometry"/></mxCell>')
    for i, (a, b, lab, stl, arr, _) in enumerate(E):
        st = "endArrow=block;endFill=1;strokeWidth=2;strokeColor=#334155;html=0;fontSize=11;" + ("startArrow=block;startFill=1;" if arr == "both" else "") + ("dashed=1;" if stl == "dash" else "")
        cells.append(f'<mxCell id="e{i}" value="{escape(lab).replace(chr(10), "&#xa;")}" style="{st}" edge="1" parent="1" source="{a}" target="{b}"><mxGeometry relative="1" as="geometry"/></mxCell>')
    return ('<mxfile host="app.diagrams.net"><diagram name="Architecture" id="lynk-arch"><mxGraphModel dx="1130" dy="500" grid="1" gridSize="10" page="1" pageWidth="1130" pageHeight="500"><root>'
            + "".join(cells) + '</root></mxGraphModel></diagram></mxfile>')
open(os.path.join(HERE, "architecture.svg"), "w", encoding="utf-8").write(svg())
open(os.path.join(HERE, "architecture.drawio"), "w", encoding="utf-8").write(drawio())
print("ok")
