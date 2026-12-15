import pathlib, re
root = pathlib.Path('.')
tag = '<script src="mobile-block.js"></script>'
changed, skipped = [], []
for f in sorted(root.glob('*.html')):
    t = f.read_text(encoding='utf-8', errors='ignore')
    if 'mobile-block.js' in t:
        skipped.append(f.name)
        continue
    m = re.search(r'<meta[^>]*name=["\']viewport["\'][^>]*>', t, re.I)
    if not m:
        m = re.search(r'<head[^>]*>', t, re.I)
    if not m:
        m = re.search(r'<meta[^>]*charset[^>]*>', t, re.I)
    if m:
        t = t[:m.end()] + '\n  ' + tag + t[m.end():]
    else:
        t = tag + '\n' + t
    f.write_text(t, encoding='utf-8')
    changed.append(f.name)
print('changed:', len(changed))
print('\n'.join(changed))
print('skipped:', skipped)
