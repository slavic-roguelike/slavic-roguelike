"""Чистка пиксель-арта от нейросети: убирает зелёный фон, находит размер пикселя,
сводит к настоящей сетке, режет на отдельные спрайты."""
import sys, os, numpy as np
from PIL import Image

def load(path):
    a = np.array(Image.open(path).convert('RGB')).astype(np.int32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    bg = (g > 140) & (g - np.maximum(r, b) > 70)
    return a, ~bg

def fit_grid(a, fg):
    # горизонтальные и вертикальные границы цвета
    dx = (np.abs(np.diff(a, axis=1)).sum(2) > 45).sum(0).astype(float)
    dy = (np.abs(np.diff(a, axis=0)).sum(2) > 45).sum(1).astype(float)
    best = None
    for s in np.arange(5.0, 12.0, 0.02):
        for prof in (dx,):
            n = len(prof); idx = np.arange(n)
            ph = (idx + 0.5) / s
            sc = np.abs((prof * np.exp(2j * np.pi * ph)).sum()) / (prof.sum() + 1e-9)
            if best is None or sc > best[0]: best = (sc, s)
    s = best[1]
    def offset(prof):
        idx = np.arange(len(prof))
        z = (prof * np.exp(2j * np.pi * (idx + 0.5) / s)).sum()
        return (-np.angle(z) / (2 * np.pi)) * s % s
    return s, offset(dx), offset(dy)

def resample(a, fg, s, ox, oy):
    H, W = fg.shape
    nx = int((W - ox) // s); ny = int((H - oy) // s)
    out = np.zeros((ny, nx, 4), np.uint8)
    for j in range(ny):
        y0 = int(round(oy + j * s)); y1 = int(round(oy + (j + 1) * s))
        for i in range(nx):
            x0 = int(round(ox + i * s)); x1 = int(round(ox + (i + 1) * s))
            m = fg[y0:y1, x0:x1]
            # центральная часть клетки, чтобы не ловить края
            cy0, cy1 = y0 + (y1 - y0) // 4, y1 - (y1 - y0) // 4
            cx0, cx1 = x0 + (x1 - x0) // 4, x1 - (x1 - x0) // 4
            mc = fg[cy0:cy1, cx0:cx1]
            if mc.size == 0 or mc.mean() < 0.5: continue
            px = a[cy0:cy1, cx0:cx1][mc]
            out[j, i, :3] = np.median(px, axis=0).astype(np.uint8)
            out[j, i, 3] = 255
    return out

def quantize(img, ncol=32):
    rgb = Image.fromarray(img[..., :3]); alpha = img[..., 3]
    q = np.array(rgb.quantize(colors=ncol, method=Image.Quantize.MEDIANCUT).convert('RGB'))
    out = np.dstack([q, alpha]); out[alpha == 0] = 0
    return out

def split(img, gap=2):
    cols = np.where(img[..., 3].any(0))[0]
    segs = []; s = p = cols[0]
    for c in cols[1:]:
        if c - p > gap: segs.append((s, p)); s = c
        p = c
    segs.append((s, p))
    res = []
    for x0, x1 in segs:
        part = img[:, x0:x1 + 1]
        rows = np.where(part[..., 3].any(1))[0]
        res.append(part[rows[0]:rows[-1] + 1])
    return res

if __name__ == '__main__':
    src, outdir = sys.argv[1], sys.argv[2]
    names = sys.argv[3].split(',') if len(sys.argv) > 3 else None
    ncol = int(sys.argv[4]) if len(sys.argv) > 4 else 0   # 0 = без сведения палитры
    a, fg = load(src)
    s, ox, oy = fit_grid(a, fg)
    print('pixel size %.2f offset %.1f %.1f' % (s, ox, oy))
    img = resample(a, fg, s, ox, oy)
    if ncol > 0: img = quantize(img, ncol)
    os.makedirs(outdir, exist_ok=True)
    parts = split(img)
    H = max(p.shape[0] for p in parts)
    for k, p in enumerate(parts):
        nm = names[k] if names and k < len(names) else 'sprite_%d' % k
        # выравнивание по низу (ноги на одной линии)
        canvas = np.zeros((H, p.shape[1], 4), np.uint8); canvas[H - p.shape[0]:] = p
        Image.fromarray(canvas).save(os.path.join(outdir, nm + '.png'))
        print(nm, p.shape[1], 'x', p.shape[0])
