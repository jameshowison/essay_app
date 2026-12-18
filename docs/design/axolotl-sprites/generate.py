import os
M=[("leucistic","Leucistic",dict(skin="#F4C0D1",light="#FBEAF0",line="#ED93B1",gill="#D4537E",eye="#2C2C2C",ring="transparent",mouth="#72243E",cheek="#ED93B1")),
("wild-type","Wild type",dict(skin="#6E7B45",light="#97A86A",line="#4E5A2E",gill="#8A4B5E",eye="#1A1A1A",ring="#EF9F27",mouth="#2E3518",cheek="#8C9A5E")),
("golden-albino","Golden albino",dict(skin="#FAC775",light="#FAEEDA",line="#EF9F27",gill="#E8836B",eye="#D4537E",ring="transparent",mouth="#854F0B",cheek="#F0997B")),
("melanoid","Melanoid",dict(skin="#3A3F4A",light="#5E6472",line="#2C2C2C",gill="#5A4670",eye="#111111",ring="#B3B3B3",mouth="#C9C2D6",cheek="#555B68"))]
STYLE="""@keyframes fl{0%,100%{transform:translateY(0);opacity:.35}50%{transform:translateY(-8px);opacity:1}}
@keyframes boom{0%{transform:scale(.3);opacity:0}60%{opacity:1}100%{transform:scale(1.4);opacity:0}}
@keyframes bob{0%,100%{transform:translateY(0) rotate(-4deg)}50%{transform:translateY(-10px) rotate(4deg)}}
@keyframes fall{0%{transform:translateY(-20px)}100%{transform:translateY(170px)}}
@keyframes wig{0%,100%{transform:rotate(-7deg)}50%{transform:rotate(7deg)}}
.f{animation:fl 2.4s ease-in-out infinite}.b{transform-origin:100px 60px;animation:boom 1.6s ease-out infinite}
.d{transform-origin:100px 120px;animation:bob 1s ease-in-out infinite}.cf{animation:fall 2.2s linear infinite}
.w{animation:wig .9s ease-in-out infinite}.w2{animation:wig .45s ease-in-out infinite}"""
DEFS="""<defs>
<g id="fr"><path d="M0 0 L-24 0" style="stroke:var(--gill)" stroke-width="3.5" stroke-linecap="round"/><path d="M-8 0 l-4 -5 M-8 0 l-4 5 M-14 0 l-4 -5 M-14 0 l-4 5 M-20 0 l-4 -5 M-20 0 l-4 5" style="stroke:var(--gill)" stroke-width="2" stroke-linecap="round"/></g>
<g id="gl"><use href="#fr" transform="rotate(32)"/><use href="#fr" transform="translate(-2 6)"/><use href="#fr" transform="translate(0 12) rotate(-30)"/></g>
<g id="bd">
<path d="M116 112 Q150 94 178 124 Q152 110 124 118 Z" style="fill:var(--light);stroke:var(--line)" stroke-width="0.8"/>
<path d="M126 118 Q160 112 176 126 Q158 138 126 134 Z" style="fill:var(--skin)"/>
<path d="M120 130 Q156 148 178 128" fill="none" style="stroke:var(--line)" stroke-width="0.8"/>
<ellipse cx="104" cy="124" rx="30" ry="17" style="fill:var(--skin)"/>
<g style="stroke:var(--skin)" stroke-width="7" stroke-linecap="round"><path d="M84 132 l-8 10"/><path d="M116 134 l6 10"/></g>
<path d="M74 144 l-4 1 M75 145 l-2 4 M77 145 l1 4 M122 146 l-1 4 M124 146 l3 3 M124 145 l4 0" style="stroke:var(--line)" stroke-width="2" stroke-linecap="round"/>
<ellipse cx="100" cy="88" rx="35" ry="25" style="fill:var(--skin)"/>
</g></defs>"""
def G(c): return f'<g transform="translate(68 78)"><g class="{c}"><use href="#gl"/></g></g><g transform="translate(132 78) scale(-1 1)"><g class="{c}"><use href="#gl"/></g></g><use href="#bd"/>'
E='<circle cx="82" cy="84" r="3.5" style="fill:var(--eye);stroke:var(--ring)" stroke-width="1.5"/><circle cx="118" cy="84" r="3.5" style="fill:var(--eye);stroke:var(--ring)" stroke-width="1.5"/><circle cx="83.5" cy="83" r="1" fill="#fff"/><circle cx="119.5" cy="83" r="1" fill="#fff"/>'
def T(x,y,s,d,w=False): return f'<text x="{x}" y="{y}" class="f" style="animation-delay:{d}s" font-size="{12 if w else 11}" font-weight="{500 if w else 400}">{s}</text>'
P=[("calculating","Calculating",f'<rect width="200" height="170" rx="8" fill="#E1F5EE"/><g fill="#085041" font-family="sans-serif">{T(8,22,"intro",0)}{T(140,22,"body ¶1",.5)}{T(6,118,"body ¶2",1)}{T(142,160,"body ¶3",1.5)}{T(70,18,"conclusion",.8)}{T(10,160,"= essay!",2,True)}</g>{G("w")}{E}<path d="M88 99 Q100 102 112 99" fill="none" style="stroke:var(--mouth)" stroke-width="2" stroke-linecap="round"/>'),
("mind-blown","Mind blown",f'<rect width="200" height="170" rx="8" fill="#EEEDFE"/><g class="b" stroke="#EF9F27" stroke-width="4" stroke-linecap="round"><path d="M100 48 v-28"/><path d="M78 54 l-16 -20"/><path d="M122 54 l16 -20"/></g><g class="b" style="animation-delay:.4s" fill="#7F77DD"><circle cx="58" cy="28" r="5"/><circle cx="144" cy="26" r="5"/><circle cx="100" cy="12" r="4"/></g>{G("w2")}<circle cx="82" cy="84" r="6.5" fill="#fff" stroke="#2C2C2C"/><circle cx="118" cy="84" r="6.5" fill="#fff" stroke="#2C2C2C"/><circle cx="82" cy="84" r="2.5" style="fill:var(--eye)"/><circle cx="118" cy="84" r="2.5" style="fill:var(--eye)"/><ellipse cx="100" cy="100" rx="6" ry="6.5" style="fill:var(--mouth)"/>'),
("dancing","Sections organized",'<rect width="200" height="170" rx="8" fill="#E6F1FB"/><g class="cf"><rect x="20" y="0" width="6" height="10" fill="#D4537E"/><rect x="60" y="-30" width="6" height="10" fill="#1D9E75"/><rect x="150" y="-10" width="6" height="10" fill="#7F77DD"/><rect x="185" y="-50" width="6" height="10" fill="#D85A30"/></g><g class="cf" style="animation-delay:1.1s"><rect x="40" y="-20" width="6" height="10" fill="#7F77DD"/><rect x="120" y="0" width="6" height="10" fill="#EF9F27"/><rect x="90" y="-40" width="6" height="10" fill="#D4537E"/><rect x="170" y="-25" width="6" height="10" fill="#1D9E75"/></g><g class="d">'+G("w2")+'<path d="M78 85 q4 -5 8 0 M114 85 q4 -5 8 0" style="stroke:var(--mouth)" stroke-width="2.5" fill="none" stroke-linecap="round"/><path d="M82 96 Q100 110 118 96" style="stroke:var(--mouth)" stroke-width="2.5" fill="none" stroke-linecap="round"/><ellipse cx="74" cy="95" rx="4.5" ry="3" style="fill:var(--cheek)"/><ellipse cx="126" cy="95" rx="4.5" ry="3" style="fill:var(--cheek)"/></g>')]
cards=[]
for ms,mn,v in M:
  st=";".join(f"--{k}:{x}" for k,x in v.items())
  for ps,pn,body in P:
    fn=f"axolotl-{ms}-{ps}.svg"
    open(f"svg/{fn}","w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 170" width="400" height="340" role="img" style="{st}">\n<title>{mn} axolotl: {pn}</title>\n<style>\n{STYLE}\n</style>\n{DEFS}\n{body}\n</svg>\n')
    cards.append((mn,pn,fn))
rows="".join(f'<figure><img src="svg/{f}" alt="{m} axolotl: {p}"><figcaption>{m} · {p}</figcaption></figure>' for m,p,f in cards)
open("index.html","w").write(f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Axolotl celebration sprites</title><style>body{{font-family:system-ui,sans-serif;margin:2rem;background:#fafafa;color:#222}}.g{{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:16px}}figure{{margin:0;background:#fff;border:1px solid #ddd;border-radius:12px;padding:10px;text-align:center}}img{{width:100%;height:auto}}figcaption{{font-size:14px;margin-top:6px}}</style></head><body><h1>Axolotl celebration sprites</h1><p>12 animated SVGs: 4 color morphs × 3 poses. Original artwork, free to use.</p><div class="g">{rows}</div></body></html>')
