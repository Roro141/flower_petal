import math, random

INK = '#2B211A'; CREAM = '#FBF6EC'; KRAFT = '#E8DAC2'; WALL = '#F1E7D5'; SKY = '#DCE4E1'
WOOD = '#C29A6B'; SILL = '#B98E62'; SILLD = '#8C6640'; TAPE = '#E9D9A6'; DROP = '#5F95BF'
GREEN = '#5E7A45'; LEAF = '#7A9550'; MAT = '#3E5747'

def f(n): return f'{n:.1f}'

FRIENDS = [
    dict(name='you', pat='dots', base='#D9574C', n=6, R=21, stem=34, center='button', pot='#C96F4A', a=13, half=[(0,0),(.17,.17),(.27,.48),(.23,.79),(.11,.97),(0,1)], leaves=[(.55,1,1.0)], chip=False),
    dict(name='junie', pat='ging', base='#3A6EA5', n=5, R=18, stem=50, center='seeds', pot='#7D8F6A', a=19, half=[(0,0),(.13,.2),(.25,.56),(.13,.83),(0,1)], leaves=[(.4,-1,.9),(.7,1,.7)], chip=True),
    dict(name='ari', pat='stripe', base='#A77AA5', n=7, R=18, stem=24, center='cross', pot='#9C8670', a=10, half=[(0,0),(.14,.2),(.25,.6),(.2,.93),(.08,.85),(0,.92)], leaves=[(.5,-1,.8)], chip=False, rest=True),
    dict(name='bea', pat='ditsy', base='#EDB93F', n=8, R=22, stem=40, center='star', pot='#4E6E8E', a=16, half=[(0,0),(.08,.25),(.13,.6),(.08,.9),(0,1)], leaves=[(.35,1,1.0),(.62,-1,.75)], chip=False),
    dict(name='pip', pat='news', base='#EE8A4E', n=5, R=17, stem=56, center='kraft', pot='#B5544A', a=22, half=[(0,0),(.18,.25),(.29,.62),(.21,.95),(.08,1),(0,.88)], leaves=[(.6,-1,.9)], chip=True),
]

def defs():
    return f'''<svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs>
<filter id="paper" x="-20%" y="-20%" width="140%" height="140%">
 <feTurbulence type="fractalNoise" baseFrequency="0.045" numOctaves="2" seed="4" result="w"/>
 <feDisplacementMap in="SourceAlpha" in2="w" scale="2.6" xChannelSelector="R" yChannelSelector="G" result="da"/>
 <feComposite in="SourceGraphic" in2="da" operator="in" result="d"/>
 <feTurbulence type="fractalNoise" baseFrequency="0.95" numOctaves="1" seed="9" result="g"/>
 <feColorMatrix in="g" type="saturate" values="0" result="g2"/>
 <feComponentTransfer in="g2" result="g3"><feFuncR type="linear" slope="0.12" intercept="0.9"/><feFuncG type="linear" slope="0.12" intercept="0.9"/><feFuncB type="linear" slope="0.12" intercept="0.9"/><feFuncA type="discrete" tableValues="1"/></feComponentTransfer>
 <feComposite in="g3" in2="d" operator="in" result="g4"/>
 <feBlend in="d" in2="g4" mode="multiply" result="t"/>
 <feDropShadow in="t" dx="1.1" dy="1.8" stdDeviation="0.8" flood-color="{INK}" flood-opacity="0.34"/>
</filter>
<filter id="grainonly" x="0" y="0" width="100%" height="100%">
 <feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="1" seed="2" result="g"/>
 <feColorMatrix in="g" type="saturate" values="0" result="g2"/>
 <feComponentTransfer in="g2" result="g3"><feFuncR type="linear" slope="0.3" intercept="0.76"/><feFuncG type="linear" slope="0.3" intercept="0.76"/><feFuncB type="linear" slope="0.3" intercept="0.76"/><feFuncA type="discrete" tableValues="1"/></feComponentTransfer>
 <feComposite in="g3" in2="SourceGraphic" operator="in" result="g4"/>
 <feBlend in="SourceGraphic" in2="g4" mode="multiply"/>
</filter>
<filter id="lift" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="1.4" dy="2.4" stdDeviation="1.4" flood-color="{INK}" flood-opacity="0.3"/></filter>
<filter id="ragged" x="-5%" y="-5%" width="110%" height="110%"><feTurbulence type="fractalNoise" baseFrequency="0.06" numOctaves="2" seed="7" result="w"/><feDisplacementMap in="SourceGraphic" in2="w" scale="3" xChannelSelector="R" yChannelSelector="G"/></filter>
<pattern id="p-dots" width="10" height="10" patternUnits="userSpaceOnUse"><rect width="10" height="10" fill="#D9574C"/><circle cx="2.5" cy="2.5" r="1.6" fill="{CREAM}"/><circle cx="7.5" cy="7.5" r="1.6" fill="{CREAM}"/></pattern>
<pattern id="p-ging" width="12" height="12" patternUnits="userSpaceOnUse"><rect width="12" height="12" fill="#3A6EA5"/><rect width="12" height="5" fill="#FFFFFF" fill-opacity="0.28"/><rect width="5" height="12" fill="#FFFFFF" fill-opacity="0.28"/></pattern>
<pattern id="p-stripe" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(-12)"><rect width="8" height="8" fill="#A77AA5"/><rect width="8" height="2.6" fill="{CREAM}" fill-opacity="0.85"/></pattern>
<pattern id="p-ditsy" width="14" height="14" patternUnits="userSpaceOnUse"><rect width="14" height="14" fill="#EDB93F"/><circle cx="3" cy="4" r="1.3" fill="#FFFFFF"/><circle cx="9.5" cy="9" r="1.3" fill="#D9574C"/><circle cx="11" cy="2.5" r="0.9" fill="#FFFFFF"/><circle cx="4.5" cy="11" r="0.9" fill="#D9574C"/></pattern>
<pattern id="p-news" width="16" height="9" patternUnits="userSpaceOnUse"><rect width="16" height="9" fill="#EE8A4E"/><rect x="1" y="2" width="11" height="1" fill="{INK}" fill-opacity="0.38"/><rect x="3" y="6" width="12" height="1" fill="{INK}" fill-opacity="0.38"/></pattern>
</defs></svg>'''

GRAIN_OVERLAY = '<svg aria-hidden="true" style="position:absolute;inset:0;width:100%;height:100%;pointer-events:none;mix-blend-mode:multiply;opacity:.55"><rect width="100%" height="100%" fill="#FFFFFF" filter="url(#grainonly)"/></svg>'

CSS = '''
.sway{animation:gust 9s infinite;animation-delay:var(--d,0ms);transform-origin:0px -24px}
@keyframes gust{0%,74%{transform:rotate(0deg);animation-timing-function:cubic-bezier(.2,.8,.2,1)}
79%{transform:rotate(calc(var(--a)*1deg))}84%{transform:rotate(calc(var(--a)*.86deg));animation-timing-function:cubic-bezier(.3,.6,.4,1)}
89%{transform:rotate(calc(var(--a)*-.26deg))}93%{transform:rotate(calc(var(--a)*.1deg))}97%,100%{transform:rotate(0deg)}}
.curtain{animation:billow 9s infinite;transform-box:fill-box;transform-origin:50% 0%}
.curtain.r{animation-delay:120ms}
@keyframes billow{0%,74%{transform:rotate(0deg) skewX(0deg)}80%{transform:rotate(-7deg) skewX(-5deg)}85%{transform:rotate(-5deg) skewX(-4deg)}91%{transform:rotate(1.5deg) skewX(1deg)}96%,100%{transform:rotate(0deg) skewX(0deg)}}
.curtain.r{animation-name:billowr}
@keyframes billowr{0%,74%{transform:rotate(0deg)}80%{transform:rotate(-3deg) skewX(-3deg)}86%{transform:rotate(-2deg)}92%{transform:rotate(.8deg)}97%,100%{transform:rotate(0deg)}}
.cloud{animation:drift 9s infinite}
@keyframes drift{0%,74%{transform:translateX(0)}86%,100%{transform:translateX(14px)}}
.fly{opacity:0;animation:fly 9s infinite}
.flap{animation:flap 9s infinite;transform-box:fill-box;transform-origin:0% 0%}
@keyframes flap{0%,74%{transform:rotate(0)}80%{transform:rotate(-6deg)}86%{transform:rotate(3deg)}92%,100%{transform:rotate(0)}}
@keyframes fly{0%,76%{opacity:0;transform:translate(0,0) rotate(0deg)}78%{opacity:1}92%{opacity:1;transform:translate(170px,-46px) rotate(280deg)}96%,100%{opacity:0;transform:translate(230px,-34px) rotate(340deg)}}
.tix{display:inline-flex;height:44px;text-decoration:none;filter:url(#lift);-webkit-tap-highlight-color:transparent;cursor:pointer}
.tix .b{display:flex;align-items:center;padding:0 16px 0 18px;background:#2B211A;color:#FBF6EC;font:700 15px 'Atkinson Hyperlegible',sans-serif;letter-spacing:.1px;clip-path:polygon(0 0,100% 0,calc(100% - 3px) 12%,100% 25%,calc(100% - 3px) 38%,100% 50%,calc(100% - 3px) 62%,100% 75%,calc(100% - 3px) 88%,100% 100%,0 100%,4px 50%);transition:transform .18s ease-out}
.tix .s{position:relative;width:34px;margin-left:-1px;background:#2B211A;color:#FBF6EC;clip-path:polygon(3px 0,100% 0,100% 100%,3px 100%,0 88%,3px 75%,0 62%,3px 50%,0 38%,3px 25%,0 12%);transition:transform .35s cubic-bezier(.5,0,.75,0),opacity .35s;display:flex;align-items:center;justify-content:center}
.tix .s svg{display:block}
.tix.static:active .b,.tix.static:active .s{transform:none}
.tix.lt .b,.tix.lt .s{background:#FBF6EC;color:#2B211A}
.tix:active .b{transform:rotate(-1.5deg) translateX(-2px)}
.tix:active .s{transform:translate(10px,16px) rotate(26deg);opacity:.9}
.tix.torn .b{transform:rotate(-1.5deg) translateX(-2px)}
.tix.torn .s{transform:translate(10px,16px) rotate(26deg);opacity:.9}
.tix.tick .s{transform:translateX(2px)}
.drop-fall{animation:dropfall .35s cubic-bezier(.55,0,1,.45) .5s both}
@keyframes dropfall{from{transform:translateY(-130px)}to{transform:translateY(0)}}
.squash{animation:squash .3s cubic-bezier(.3,1.6,.5,1) .85s both;transform-box:fill-box;transform-origin:50% 100%}
@keyframes squash{0%{transform:scale(1.25,.7)}100%{transform:scale(1,1)}}
.dip{animation:dip .5s cubic-bezier(.3,1.5,.5,1) .85s both}
@keyframes dip{0%{transform:rotate(0)}30%{transform:rotate(3deg)}100%{transform:rotate(0)}}
.fadein{animation:fadein .3s ease-out 1s both}
@keyframes fadeop{from{opacity:0}to{opacity:1}}
@keyframes fadein{from{opacity:0;transform:translateY(4px)}to{opacity:1;transform:none}}
.unfold{animation:unfold 1s cubic-bezier(.2,.8,.2,1) both;animation-delay:var(--d)}
@keyframes unfold{from{transform:rotate(0deg);opacity:.0}20%{opacity:1}to{transform:rotate(var(--r));opacity:1}}
.btn44{min-width:44px;height:44px;display:inline-flex;align-items:center;justify-content:center;color:#2B211A;font:600 15px 'Atkinson Hyperlegible',sans-serif;text-decoration:underline;text-underline-offset:3px}
@media (prefers-reduced-motion: reduce){
 .sway,.curtain,.cloud,.flap{animation:none}
 .fly{display:none}
 .tix .b,.tix .s{transition:opacity .12s linear}
 .tix:active .b{transform:none}
 .tix:active .s{transform:none;opacity:.4}
 .drop-fall,.squash,.dip{animation:none}
 .unfold{animation:fadeop .3s ease-out both;transform:rotate(var(--r))}
 .fallen{animation:fadeop .2s ease-out both}
}
'''

def head(title, w, h):
    return f'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="">
<link href="https://fonts.googleapis.com/css2?family=Atkinson+Hyperlegible:wght@400;700&amp;family=Special+Elite&amp;display=swap" rel="stylesheet">
<style>
body{{margin:0}}
a{{color:inherit}}
{CSS}
</style>
</helmet>
'''

def tail(w, h):
    return f'''
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview": {{"width": {w}, "height": {h}}}}}'>
class Component extends DCLogic {{
renderVals() {{
return {{}};
}}
}}
</script>
</body>
</html>
'''

STUB = '<svg width="14" height="18" viewBox="-7 -9 14 18" aria-hidden="true"><path d="M0,8 L4,2 L5,-4 L2,-8.5 L0,-6.5 L-2,-8.5 L-5,-4 L-4,2 Z" fill="currentColor" opacity=".85"/></svg>'
def ticket(label, href, num='', cls='', aria=None):
    aria = aria or label
    return f'<a class="tix {cls}" href="{href}" aria-label="{aria}"><span class="b">{label}</span><span class="s">{STUB}</span></a>'

# ---------- plant drawing (origin = pot bottom centre) ----------
def petal_path(fr, R, rnd, wm=1.0):
    pts = [(x*R*2.2*wm*(1+(rnd.random()-.5)*.08) if 0 < i < len(fr['half'])-1 else x*R*2.2*wm, -y*R) for i,(x,y) in enumerate(fr['half'])]
    full = pts + [(-x, y) for (x, y) in reversed(pts[1:-1])]
    return 'M' + ' L'.join(f'{f(x)},{f(y)}' for x, y in full) + ' Z'

def center(kind, r, rnd):
    def poly(k, rr, jit, rot=.2):
        out = []
        for i in range(k):
            a = i/k*2*math.pi+rot; q = rr*(1+(rnd.random()-.5)*jit)
            out.append(f'{f(math.cos(a)*q)},{f(math.sin(a)*q)}')
        return 'M' + ' L'.join(out) + ' Z'
    if kind == 'button':
        return f'<path d="{poly(7,r,.2)}" fill="#3B2A1E"/><rect x="{f(-r*.5)}" y="{f(-r*.2)}" width="{f(r*.32)}" height="{f(r*.32)}" fill="{CREAM}" transform="rotate(8)"/><rect x="{f(r*.15)}" y="{f(-r*.08)}" width="{f(r*.32)}" height="{f(r*.32)}" fill="{CREAM}" transform="rotate(-5)"/>'
    if kind == 'seeds':
        s = f'<path d="{poly(9,r,.15)}" fill="#EDB93F"/>'
        for i in range(5):
            a = i/5*2*math.pi+.5; s += f'<rect x="{f(math.cos(a)*r*.48-1.4)}" y="{f(math.sin(a)*r*.48-1.4)}" width="2.8" height="2.8" fill="{INK}" transform="rotate({i*23})"/>'
        return s
    if kind == 'cross':
        return f'<path d="{poly(5,r,.25)}" fill="{CREAM}"/><path d="M{f(-r*.45)},{f(-r*.45)} L{f(r*.45)},{f(r*.45)} M{f(r*.45)},{f(-r*.45)} L{f(-r*.45)},{f(r*.45)}" stroke="{INK}" stroke-width="{f(max(1.3,r*.17))}"/>'
    if kind == 'star':
        pts = []
        for i in range(14):
            a = i/14*2*math.pi; q = r*.55 if i % 2 else r*1.05
            pts.append(f'{f(math.cos(a)*q)},{f(math.sin(a)*q)}')
        return f'<path d="M{" L".join(pts)} Z" fill="#B5544A"/>'
    return f'<path d="{poly(8,r,.22)}" fill="{KRAFT}"/><path d="{poly(6,r*.45,.3,1)}" fill="{INK}" fill-opacity="0.55"/>'

def head_svg(fr, R, rnd, petals_cls=None, unfold=False, wm=1.0):
    d = petal_path(fr, R, rnd, wm)
    n = fr['n']; s = ''
    for i in range(n):
        ang = i*360/n
        crease = f'<path d="M0,-2 L0,{f(-R*.86)}" stroke="#FFFFFF" stroke-opacity="0.38" stroke-width="0.9"/><path d="M0.9,-2 L0.9,{f(-R*.84)}" stroke="{INK}" stroke-opacity="0.16" stroke-width="0.8"/>'
        if unfold:
            s += f'<g class="unfold" style="--r:{f(ang)}deg;--d:{int(150+i*90)}ms"><path d="{d}" fill="url(#p-{fr["pat"]})"/>{crease}</g>'
        else:
            s += f'<g transform="rotate({f(ang)})"><path d="{d}" fill="url(#p-{fr["pat"]})"/>{crease}</g>'
    return f'<g filter="url(#paper)">{s}</g><g filter="url(#paper)">{center(fr["center"], R*.26, rnd)}</g>'

POTS = {
 'you':   ('M-12.4,-20 L11.8,-20.6 L9.6,0 L-9.1,0.4 Z', 'M-14.8,-24.6 L14.2,-25 L13.6,-19 L-14.2,-18.8 Z', None),
 'junie': ('M-10.5,-21 L10.8,-20.6 L10.2,0 L-10.4,0.3 Z', 'M-11.6,-23.8 L11.9,-23.6 L11.6,-20.4 L-11.4,-20.6 Z', 'tin'),
 'ari':   ('M-13.5,-19.5 L13,-19.8 L10,-6 L5,0 L-5.5,0.2 L-10.5,-6.5 Z', 'M-14.6,-22.5 L14.2,-23 L13.8,-19 L-14.4,-18.6 Z', None),
 'bea':   ('M-10.6,-24 L10.2,-24.4 L7.6,0 L-7.8,0.2 Z', 'M-12.6,-28 L12.2,-28.4 L11.8,-23.6 L-12.4,-23.2 Z', None),
 'pip':   ('M-13.8,-17 L13.4,-17.4 L11.2,-7 L12,-5.4 L9.6,0 L-10,0.3 Z', 'M-15.6,-21 L15.2,-21.2 L14.8,-16.4 L-15.4,-16.2 Z', None),
}
def pot_svg(fr, rnd):
    c = fr['pot']; body, rim, kind = POTS[fr['name']]
    extra = ''
    if kind == 'tin':
        extra = ''.join(f'<path d="M-10.2,{y} L10.4,{y-0.3}" stroke="{INK}" stroke-opacity="0.22" stroke-width="0.9"/>' for y in (-15, -10, -5))
    return (f'<g filter="url(#paper)"><path d="{body}" fill="{c}"/></g>'
            f'<path d="{body}" fill="{INK}" fill-opacity="0.10" clip-path="none" transform="translate(0,0) scale(1,0.25) translate(0,-60)"/>{extra}'
            f'<g filter="url(#paper)"><path d="{rim}" fill="{c}"/><path d="{rim}" fill="#FFFFFF" fill-opacity="0.12"/></g>')

def stem_leaf_head(fr, s, rnd, unfold=False):
    R = fr['R']; H = fr['stem']
    top = -24 - H
    k = rnd.uniform(-3, 3)
    stem = f'M-2.4,-23 L{f(k-2.1)},{f(-24-H*.5)} L-1.6,{f(top)} L1.8,{f(top)} L{f(k+2.0)},{f(-24-H*.5)} L2.6,-23 Z'
    out = f'<g filter="url(#paper)"><path d="{stem}" fill="{GREEN}"/>'
    for (t, side, sc) in fr['leaves']:
        y = -24 - H*t; x = k*t
        L = 22*sc; Wd = 8*sc
        j = lambda: rnd.uniform(.85, 1.15)
        up = [(0,-1),(side*L*.3*j(),-Wd*.95*j()),(side*L*.72,-Wd*.75*j()),(side*L,-Wd*.05-1)]
        dn = [(0,1),(side*L*.92,-Wd*.05+0.6),(side*L*.6*j(),Wd*.5*j()),(side*L*.2,Wd*.35)]
        col2 = '#6E8A49' if side > 0 else '#86A05B'
        out += '<path d="M' + ' L'.join(f'{f(x+px)},{f(y+py)}' for px, py in up) + f' Z" fill="{LEAF}"/>'
        out += '<path d="M' + ' L'.join(f'{f(x+px)},{f(y+py)}' for px, py in dn) + f' Z" fill="{col2}"/>'
    out += f'<rect x="-4" y="{f(top-2)}" width="8" height="7" fill="#4C6438"/></g>'
    droop = ' rotate(38)' if fr.get('rest') else ''
    out += f'<g transform="translate(0,{f(top)}){droop}">{head_svg(fr, R, rnd, unfold=unfold)}</g>'
    return out

def plant(fr, x, y, scale=1.0, idx=0, sway=True, bud=False, opacity=None, seed=1, extra='', dip=False, lean=0):
    rnd = random.Random(seed + idx*17)
    op = f' opacity="{opacity}"' if opacity else ''
    inner = bud_svg(fr, rnd) if bud else stem_leaf_head(fr, scale, rnd)
    sw = f' class="sway" style="--a:{fr["a"]};--d:{idx*40}ms"' if sway else ''
    if fr.get('rest'):
        inner = f'<g style="filter:saturate(.3) brightness(1.06)">{inner}</g>'
    body = f'<g{sw}>{inner}</g>'
    if lean: body = f'<g transform="rotate({lean} 0 -24)">{body}</g>'
    if dip: body = f'<g class="dip" style="transform-origin:0px -24px">{body}</g>'
    return f'<g transform="translate({f(x)},{f(y)}) scale({scale})"{op}>{body}{pot_svg(fr, rnd)}{extra}</g>'

def bud_svg(fr, rnd):
    H = fr['stem']; top = -24 - H; R = fr['R']
    out = f'<g filter="url(#paper)"><path d="M-2.2,-23 L-1.6,{f(top+8)} L1.8,{f(top+8)} L2.4,-23 Z" fill="{GREEN}"/><path d="M0,{f(-24-H*.45)} L14,{f(-24-H*.45-8)} L24,{f(-24-H*.45-5)} L13,{f(-24-H*.45+3)} Z" fill="{LEAF}"/><path d="M-5,{f(top+10)} L0,{f(top-4)} L5,{f(top+10)} Z" fill="{LEAF}"/></g>'
    d = petal_path(fr, R, rnd)
    for i in range(6):
        out += f'<g transform="translate(0,{f(top)}) rotate({i*60+8})"><path d="{d}" fill="none" stroke="{INK}" stroke-opacity="0.5" stroke-width="1.1" stroke-dasharray="3.5 3"/></g>'
    return out

def petal_alone(fr, R, seed=3, rot=0):
    rnd = random.Random(seed)
    d = petal_path(fr, R, rnd)
    return f'<g transform="rotate({rot})"><g filter="url(#paper)"><path d="{d}" fill="url(#p-{fr["pat"]})"/></g><path d="M0,-2 L0,{f(-R*.86)}" stroke="#FFFFFF" stroke-opacity="0.4" stroke-width="0.9"/></g>'

def drop_svg(x, y, s=1.0, cls=''):
    return f'<g transform="translate({f(x)},{f(y)}) scale({s})"><g class="{cls}"><g filter="url(#paper)"><path d="M8,0 L13,10 L16,18 L12,25 L4,24.5 L0,18 L3,10 Z" fill="{DROP}" stroke="{INK}" stroke-width="1.2" stroke-opacity="0.75"/><rect x="4.5" y="14" width="2.6" height="5" fill="#FFFFFF" fill-opacity="0.65"/></g></g></g>'

# ---------- the window widget ----------
SLOTS = [58, 121, 183, 246, 306]
GREY = '#5A5249'
CLOUDS = [
 'M0,18 L10,8 L28,9 L36,0 L54,2 L62,10 L76,11 L84,19 Z',
 'M0,12 L8,5 L22,6 L30,0 L44,4 L50,12 Z',
 'M0,14 L12,7 L20,9 L30,2 L40,6 L52,4 L60,14 Z',
 'M0,10 L10,3 L24,4 L34,10 Z',
]
def window_widget(state='empty', drop=False, coach=False, confirm=None, fallen=False, animate=False, links=None, footer=None, w=364, h=382, cut_href='#', water_href='#', dropanim=False, cloud_seed=1, rest_msg=False, scene='sky', light='day', weather=None, covering='curtains', fabric=CREAM, frame=WOOD, wall=WALL, attribution=False):
    links = links or {}
    global _CID
    _CID += 1; cid = f'glass{_CID}'
    rnd = random.Random(5); crnd = random.Random(cloud_seed)
    s = f'<svg width="{w}" height="{h}" viewBox="0 0 364 382" style="display:block" role="img" aria-label="Windowsill: you and four friends\' flowers"><defs><clipPath id="{cid}"><rect x="26" y="25" width="312" height="234"/></clipPath></defs>'
    s += f'<rect width="364" height="382" fill="{wall}" filter="url(#grainonly)"/>'
    s += f'<g clip-path="url(#{cid})">' + scene_svg(scene, light, crnd, animate) + '</g>'
    if weather: s += f'<g clip-path="url(#{cid})">' + weather_svg(weather, crnd) + '</g>'
    s += covering_svg(covering, fabric, animate)
    s += f'<g filter="url(#paper)"><path d="M16,16 L348,15 L348,25 L16,26 Z" fill="{frame}"/><path d="M16,16 L26,16 L27,262 L17,262 Z" fill="{frame}"/><path d="M338,15 L348,15 L348,262 L339,262 Z" fill="{frame}"/><path d="M179,24 L186,24 L185.5,260 L179.5,260 Z" fill="{frame}"/><path d="M26,130 L338,128 L338,134 L26,135.5 Z" fill="{frame}"/></g>'
    if covering == 'cafe': s += cafe_svg(fabric)
    if attribution: s += f'<g transform="translate(270,238)"><rect width="62" height="17" fill="{CREAM}" filter="url(#paper)"/><text x="31" y="12.5" text-anchor="middle" font-family="Atkinson Hyperlegible" font-size="10" font-weight="700" fill="{INK}">Weather</text></g>'
    s += f'<path d="M8,8 L356,9 L356,14 L8,13 Z" fill="{SILLD}" filter="url(#paper)"/>'
    if coach:
        s += f'<g class="{"flap" if animate else ""}"><g transform="translate(190,38) rotate(-2)"><rect x="0" y="0" width="142" height="44" fill="{TAPE}" filter="url(#paper)"/><text x="10" y="19" font-family="Special Elite" font-size="14" fill="{INK}">tap a friend’s</text><text x="10" y="36" font-family="Special Elite" font-size="14" fill="{INK}">flower to water it</text></g></g>'
    if confirm:
        s += f'<g class="fadein"><g transform="translate(196,40) rotate(-2)"><rect x="0" y="0" width="136" height="28" fill="{TAPE}" filter="url(#paper)"/><text x="10" y="19" font-family="Special Elite" font-size="14" fill="{INK}">{confirm}</text></g></g>'
    if rest_msg:
        s += f'<g transform="translate(150,52) rotate(1.5)"><rect x="0" y="0" width="186" height="44" fill="{TAPE}" filter="url(#paper)"/><text x="10" y="19" font-family="Special Elite" font-size="14" fill="{INK}">ari is resting —</text><text x="10" y="36" font-family="Special Elite" font-size="14" fill="{INK}">water when they’re back</text></g>'
    top = 'M0,262 ' + ' '.join(f'L{f(364*i/20)},{f(260+rnd.random()*3)}' for i in range(1, 21)) + ' L364,284 L0,284 Z'
    s += f'<g filter="url(#paper)"><path d="{top}" fill="{SILL}"/><path d="M0,279 L364,278 L364,285 L0,285 Z" fill="{SILLD}"/></g>'
    if weather == 'snow':
        s += '<path d="M0,262 ' + ' '.join(f'L{f(364*i/24)},{f(257+crnd.random()*4)}' for i in range(1,25)) + f' L364,266 L0,266 Z" fill="#FFFFFF" filter="url(#paper)"/>'
    if animate:
        s += f'<g transform="translate(70,180)"><g class="fly" style="animation-delay:60ms">{petal_alone(FRIENDS[0] if state!="empty" else FRIENDS[3], 18, 4)}</g></g>'
        s += f'<g transform="translate(290,170)"><g class="fly" style="animation-delay:200ms">{petal_alone(FRIENDS[4], 16, 5)}</g></g>'
    xs = [x + dx for x, dx in zip(SLOTS, [-5, 3, -1, 6, -3])]
    for i, fr in enumerate(FRIENDS):
        bud = (i == 0 and state == 'empty')
        extra = ''
        if i == 1 and drop:
            dy = -24 - fr['stem'] - fr['R'] - 4
            extra = drop_svg(10, dy - 6, 1.0, 'drop-fall' if dropanim else '')
        s += plant(fr, xs[i], 262, 1.0, i, sway=animate, bud=bud, seed=11, extra=extra, dip=(i == 1 and dropanim))
    if fallen:
        s += f'<g class="fallen"><g transform="translate(214,271) rotate(-72)">{petal_alone(FRIENDS[3], 17, 8)}</g><g transform="translate(96,272) rotate(64)">{petal_alone(FRIENDS[4], 15, 9)}</g></g>'
    for i, fr in enumerate(FRIENDS):
        x = xs[i]
        col = GREY if fr.get('rest') else INK
        s += f'<text x="{f(x)}" y="301" text-anchor="middle" font-family="Special Elite" font-size="13" fill="{col}">{fr["name"]}</text>'
        if fr.get('rest'):
            s += f'<text x="{f(x)}" y="316" text-anchor="middle" font-family="Special Elite" font-size="13" fill="{col}">resting</text>'
    s += '</svg>'
    k = w / 364
    hits = ''
    for i, fr in enumerate(FRIENDS):
        if i == 0: continue
        href = links.get(fr['name'], water_href)
        lbl = f"{fr['name']}'s flower" + (", resting" if fr.get('rest') else '') + ". Double-tap to water."
        hits += f'<a href="{href}" aria-label="{lbl}" style="position:absolute;left:{f((xs[i]-31)*k)}px;top:{f(140*k)}px;width:{f(62*k)}px;height:{f(130*k)}px"></a>'
    foot = ''
    if footer is None:
        if state == 'empty':
            foot = f'<div style="position:absolute;left:{16*k:.0f}px;bottom:{12*k:.0f}px">{ticket("cut your petal", cut_href, cls="static", aria="Your pot is empty. Cut your petal")}</div>'
    else:
        foot = f'<div style="position:absolute;left:{18*k:.0f}px;right:16px;bottom:{12*k:.0f}px;height:44px;display:flex;align-items:center;gap:6px;font:400 14px \'Atkinson Hyperlegible\',sans-serif;color:{INK}">{footer}</div>'
    return f'<div style="position:relative;width:{w}px;height:{h}px;border-radius:{22*k:.0f}px;overflow:hidden;background:{wall}">{s}{hits}{foot}</div>'

def undo_tab(x, y, href='#', label='undo', aria='Undo last cut'):
    return f'<a href="{href}" aria-label="{aria}" style="position:absolute;left:{x}px;top:{y}px;width:86px;height:44px;display:block;text-decoration:none"><svg width="86" height="44" aria-hidden="true"><path d="M3,6 L82,3 L84,40 L4,42 L1,24 Z" fill="{TAPE}" filter="url(#paper)"/><path d="M14,22 C18,14 28,13 33,19" fill="none" stroke="{INK}" stroke-width="1.6"/><path d="M12,16 L14,23 L21,21" fill="none" stroke="{INK}" stroke-width="1.6"/><text x="38" y="27" font-family="Special Elite" font-size="14" fill="{INK}">{label}</text></svg></a>'

def shape_scraps(x0, y0, cols=2, size=48, gap=10, back=KRAFT):
    s = ''
    for i, fr in enumerate([FRIENDS[0], FRIENDS[1], FRIENDS[3], FRIENDS[4]]):
        cx = x0 + (i % cols) * (size + gap); cy = y0 + (i // cols) * (size + gap)
        rnd = random.Random(30 + i)
        d = petal_path(fr, size * .4, rnd)
        s += f'<a href="#" aria-label="Use the {["rounded","pointed","slim","heart"][i]} petal shape"><g transform="translate({cx},{cy})"><rect width="{size}" height="{size}" fill="{CREAM}" filter="url(#paper)"/><g transform="translate({size/2},{size*.86}) rotate({[-4,3,-2,5][i]})"><path d="{d}" fill="{back}" filter="url(#paper)"/></g></g></a>'
    return s


_CID = 0
def shade(hexc, k):
    h = hexc.lstrip('#'); r, g, b = int(h[0:2],16), int(h[2:4],16), int(h[4:6],16)
    if k < 0: r, g, b = [int(c*(1+k)) for c in (r,g,b)]
    else: r, g, b = [int(c+(255-c)*k) for c in (r,g,b)]
    return f'#{r:02X}{g:02X}{b:02X}'

SKYC = {'day': '#DCE4E1', 'sunset': '#F2CDAA', 'night': '#2C3854'}
def scene_svg(scene, light, rnd, animate=False):
    X0, Y0, X1, Y1 = 26, 25, 338, 259
    s = f'<rect x="{X0}" y="{Y0}" width="312" height="234" fill="{SKYC[light]}" filter="url(#grainonly)"/>'
    if light == 'sunset':
        s += f'<path d="M26,150 L338,146 L338,259 L26,259 Z" fill="#EBAE8C" filter="url(#grainonly)"/><path d="M26,196 L338,192 L338,259 L26,259 Z" fill="#E39A7E" filter="url(#grainonly)"/>'
    def poly(cx, cy, r, n=14, j=.06):
        return 'M' + ' L'.join(f'{f(cx+math.cos(i/n*6.283)*r*(1+(rnd.random()-.5)*j))},{f(cy+math.sin(i/n*6.283)*r*(1+(rnd.random()-.5)*j))}' for i in range(n)) + ' Z'
    # sun / moon
    if light == 'day': s += f'<path d="{poly(282,62,15)}" fill="#F3D68A" filter="url(#paper)"/>'
    if light == 'sunset': s += f'<path d="{poly(250,{"sea":198,"hills":205}.get(scene,190),26,18)}" fill="#E8834F" filter="url(#paper)"/>'
    if light == 'night':
        s += f'<path d="M278,46 C266,50 262,66 270,76 C276,84 290,84 296,78 C284,78 276,68 278,58 C279,52 281,48 278,46 Z" fill="#F4ECD6" filter="url(#paper)"/>'
        for (x, y) in [(60,48),(98,72),(150,40),(210,62),(236,36),(318,96),(122,104)]:
            s += f'<path d="M{x},{y-4} L{x+1},{y-1} L{x+4},{y} L{x+1},{y+1} L{x},{y+4} L{x-1},{y+1} L{x-4},{y} L{x-1},{y-1} Z" fill="#F4ECD6"/>'
    cl = ' class="cloud"' if animate else ''
    if scene in ('sky','hills','sea') and light != 'night':
        for (cx, cy, sc, d) in [(52,52,1.1,CLOUDS[0]),(196,92,.9,CLOUDS[2]),(120,138,.7,CLOUDS[1])][: 3 if scene=='sky' else 2]:
            s += f'<g{cl}><g transform="translate({cx},{cy}) scale({sc})"><path d="{d}" fill="{CREAM if light=="day" else "#F7DCC4"}" filter="url(#paper)" opacity="0.95"/></g></g>'
    dark = light == 'night'
    def col(c): return shade(c, -.55) if dark else (shade(c, -.08) if light == 'sunset' else c)
    if scene == 'rooftops':
        back = [(26,168,70),(92,150,56),(150,176,48),(196,140,62),(260,162,80)]
        for (x, y, w) in back:
            s += f'<path d="M{x},{y} L{x+w*.5},{y-14} L{x+w},{y} L{x+w},260 L{x},260 Z" fill="{col("#B9B2A6")}" filter="url(#paper)"/>'
        front = [(20,196,64,'#9C8E80'),(86,184,52,'#A8786A'),(140,204,70,'#8E8A86'),(212,190,56,'#9E7F6A'),(270,200,76,'#8A8F8C')]
        for i, (x, y, w, c) in enumerate(front):
            s += f'<path d="M{x},{y} L{x+w},{y-3} L{x+w},260 L{x},260 Z" fill="{col(c)}" filter="url(#paper)"/>'
            s += f'<rect x="{x+w*.7}" y="{y-16}" width="7" height="16" fill="{col(shade(c,-.15))}"/>'
            for k in range(3):
                lit = dark and (i+k) % 2 == 0
                s += f'<rect x="{x+8+k*16}" y="{y+12}" width="8" height="11" fill="{"#F2C76B" if lit else col("#E9E2D2")}"/>'
    if scene == 'sea':
        s += f'<path d="M26,178 ' + ' '.join(f'L{26+i*13},{178+(3 if i%2 else 0)}' for i in range(1,25)) + f' L338,260 L26,260 Z" fill="{col("#7FA6B5")}" filter="url(#paper)"/>'
        s += f'<path d="M26,204 ' + ' '.join(f'L{26+i*13},{204+(3 if i%2 else 0)}' for i in range(1,25)) + f' L338,260 L26,260 Z" fill="{col("#6A93A4")}" filter="url(#paper)"/>'
        s += f'<g filter="url(#paper)"><path d="M228,186 L268,186 L262,194 L234,194 Z" fill="{col("#8C6640")}"/><path d="M248,184 L248,152 L266,182 Z" fill="{col(CREAM)}"/></g>'
        if dark: s += '<path d="M240,214 L262,214 M236,224 L266,224 M244,234 L258,234" stroke="#F4ECD6" stroke-opacity=".6" stroke-width="2"/>'
    if scene == 'garden':
        s += f'<g filter="url(#paper)"><rect x="60" y="120" width="10" height="90" fill="{col("#7A5A3E")}"/><path d="{poly(66,112,40,12,.25)}" fill="{col("#6E8A49")}"/><path d="{poly(252,150,30,12,.25)}" fill="{col("#7A9550")}"/><rect x="248" y="170" width="8" height="40" fill="{col("#7A5A3E")}"/></g>'
        s += f'<path d="M26,206 ' + ' '.join(f'L{26+i*16},{198+rnd.random()*8}' for i in range(1,21)) + f' L338,260 L26,260 Z" fill="{col("#5E7A45")}" filter="url(#paper)"/>'
        for i in range(14):
            x = 30 + i*22
            s += f'<path d="M{x},{222} L{x+5},{214} L{x+10},{222} L{x+10},260 L{x},260 Z" fill="{col("#EDE4D2")}" filter="url(#paper)"/>'
        s += f'<rect x="26" y="232" width="312" height="5" fill="{col("#EDE4D2")}"/>'
    if scene == 'hills':
        for (y, c, amp) in [(170,'#9DB07A',14),(196,'#7E9A5C',10),(222,'#66804A',8)]:
            s += f'<path d="M26,{y} ' + ' '.join(f'L{26+i*12},{y-amp*math.sin(i/26*6.283*1.3+y)}' for i in range(1,27)) + f' L338,260 L26,260 Z" fill="{col(c)}" filter="url(#paper)"/>'
    if light == 'night':
        s += f'<rect x="{X0}" y="{Y0}" width="312" height="234" fill="#1B2440" opacity=".12"/>'
    return s

def weather_svg(kind, rnd):
    s = ''
    if kind == 'rain':
        s += '<rect x="26" y="25" width="312" height="234" fill="#6F7F8C" opacity=".22"/>'
        for _ in range(26):
            x = rnd.uniform(34, 330); y = rnd.uniform(34, 250); k = rnd.uniform(.6, 1.2)
            s += f'<g transform="translate({f(x)},{f(y)}) scale({f(k)})"><path d="M3,0 L5.5,5 L6,8 L3,10 L0,8 L0.5,5 Z" fill="#FFFFFF" fill-opacity=".75" stroke="#2B211A" stroke-opacity=".18" stroke-width=".6"/></g>'
        for _ in range(7):
            x = rnd.uniform(40, 320); y = rnd.uniform(40, 200)
            s += f'<path d="M{f(x)},{f(y)} L{f(x-1)},{f(y+rnd.uniform(18,40))}" stroke="#FFFFFF" stroke-opacity=".55" stroke-width="1.2"/>'
    if kind == 'snow':
        s += '<rect x="26" y="25" width="312" height="234" fill="#FFFFFF" opacity=".18"/>'
        for _ in range(30):
            x = rnd.uniform(30, 334); y = rnd.uniform(30, 255); r = rnd.uniform(2, 4)
            s += f'<g transform="translate({f(x)},{f(y)}) rotate({rnd.randint(0,60)})"><path d="M0,{-r} L{r*.3},{-r*.3} L{r},0 L{r*.3},{r*.3} L0,{r} L{-r*.3},{r*.3} L{-r},0 L{-r*.3},{-r*.3} Z" fill="#FFFFFF"/></g>'
    if kind == 'fog':
        s += '<rect x="26" y="25" width="312" height="234" fill="#F4F1EA" opacity=".55" filter="url(#grainonly)"/>'
        s += '<path d="M26,120 L338,112 L338,150 L26,158 Z" fill="#FFFFFF" opacity=".35"/>'
    return s

def covering_svg(kind, fab, animate):
    cc = ' class="curtain"' if animate else ''; ccr = ' class="curtain r"' if animate else ''
    fd = shade(fab, -.1)
    if kind == 'curtains':
        return (f'<g{cc}><g filter="url(#paper)"><path d="M22,18 L76,18 L71,82 L66,148 L74,214 L58,220 L44,212 L33,221 L22,216 Z" fill="{fab}"/><path d="M34,20 L31,120 L35,214" stroke="{fd}" stroke-width="3.2" fill="none"/><path d="M48,20 L46,110 L49,212" stroke="{fd}" stroke-width="3" fill="none"/><path d="M61,20 L59,100 L63,216" stroke="{fd}" stroke-width="2.6" fill="none"/></g></g>'
                f'<g{ccr}><g filter="url(#paper)"><path d="M292,18 L342,18 L342,192 L330,196 L318,190 L304,197 L296,191 L300,130 Z" fill="{fab}"/><path d="M306,20 L304,120 L307,192" stroke="{fd}" stroke-width="3" fill="none"/><path d="M322,20 L321,110 L322,190" stroke="{fd}" stroke-width="3" fill="none"/></g></g>')
    if kind == 'blinds':
        s = '<g filter="url(#paper)">'
        for i in range(12):
            y = 27 + i*7
            s += f'<path d="M24,{y} L340,{y-0.4} L340,{y+5.6} L24,{y+6} Z" fill="{fab}"/><path d="M24,{y+5.6} L340,{y+5.2}" stroke="{INK}" stroke-opacity=".14" stroke-width=".8"/>'
        s += f'<path d="M22,110 L342,109 L342,115 L22,116 Z" fill="{fd}"/></g><path d="M318,26 L318,150" stroke="{fd}" stroke-width="1.2"/><rect x="315" y="150" width="6" height="9" fill="{fd}"/>'
        return s
    if kind == 'shutters':
        s = ''
        for (x0, x1) in [(1, 20), (344, 363)]:
            s += f'<g filter="url(#paper)"><path d="M{x0},14 L{x1},14 L{x1},264 L{x0},264 Z" fill="{fab}"/></g>'
            for k in range(24):
                y = 22 + k*10
                s += f'<path d="M{x0+3},{y} L{x1-3},{y+3}" stroke="{fd}" stroke-width="2"/>'
        return s
    return ''

def cafe_svg(fab):
    fd = shade(fab, -.1)
    s = f'<path d="M24,150 L340,149" stroke="{SILLD}" stroke-width="3"/>'
    s += f'<g filter="url(#paper)"><path d="M26,151 L180,151 L180,226 L160,232 L140,226 L120,232 L100,226 L80,232 L60,226 L40,232 L26,226 Z" fill="{fab}"/><path d="M186,151 L338,151 L338,226 L318,232 L298,226 L278,232 L258,226 L238,232 L218,226 L198,232 L186,226 Z" fill="{fab}"/></g>'
    for x in range(40, 340, 22): s += f'<path d="M{x},153 L{x+1},224" stroke="{fd}" stroke-width="2"/>'
    return s
