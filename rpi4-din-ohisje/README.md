# Ohišje za Raspberry Pi 4 na DIN letev (TS35)

![predogled](predogled.png)
![spodaj](predogled_spodaj.png)

## Datoteke
| Datoteka | Opis | Orientacija tiska |
|---|---|---|
| `base.stl` | spodnji del ohišja | dno na mizi |
| `lid.stl` | pokrov z režami in GPIO režo | že obrnjen (zunanja stran na mizi) |
| `clip.stl` | DIN sponka z vzmetjo | na boku, kot je izvožena (vzmet se upogiba v ravnini sloja = močnejša) |
| `rpi4_din.scad` | parametrični izvorni model (OpenSCAD) | |

## Priporočene nastavitve tiska
- Material: **PETG** (ali ASA/ABS za omare, kjer je toplo). PLA deluje, vendar se vzmet sčasoma utrudi in pri ~50 °C mehča.
- Sloj 0.2 mm, 3–4 obodi, 20–30 % polnila. Sponka: 100 % polnila ali vsaj 4 obodi.
- Podpore **niso potrebne** (izrezi za priključke so mostički).

## Vijaki
- 4× M2.5×6 – Raspberry Pi na stebričke (samorezno v luknje Ø2.2)
- 4× M3×10 – pokrov na ohišje (samorezno, Ø2.6)
- 4× M3×8 – DIN sponka na dno; vijaki se privijejo **iz notranjosti** ohišja (glava pod Pi, prostora je 5 mm)

## Sestava in montaža
1. Privij sponko na dno ohišja (fiksni kavelj zgoraj, vzmetni zapah spodaj – na strani USB‑C/HDMI).
2. Privij Pi na stebričke, nato pokrov.
3. **Namestitev:** zatakni zgornji kavelj na letev in pritisni spodnji del – zapah se zaskoči.
4. **Odstranitev:** potisni ohišje navzgor (vzmet se stisne za ~2 mm) in ga zgoraj izvleci z letve.

## Prilagoditve (v OpenSCAD, Customizer)
- `gpio_slot` – reža za GPIO kabel v pokrovu
- `fan30` – izrez za 30 mm ventilator nad procesorjem
- `vents` – prezračevalne reže
- `rail_rot` – 0 = letev vzdolž dolge stranice, 90 = vzdolž kratke stranice (ohišje pokonci)
- `tol`, `gap`, `inner_h` … – tolerance in mere

Izvoz STL: `openscad -o base.stl -D 'part="base"' rpi4_din.scad` (enako za `lid`, `clip`).
