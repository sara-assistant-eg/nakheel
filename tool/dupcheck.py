import pathlib, re, collections

for f in sorted(pathlib.Path('lib').rglob('*.dart')) + sorted(pathlib.Path('test').rglob('*.dart')):
    src = f.read_text(encoding='utf-8')
    names = re.findall(r'^\s*(?:abstract\s+)?class\s+(\w+)', src, re.M)
    dup = [n for n, c in collections.Counter(names).items() if c > 1]
    if dup:
        print('DUP', f, dup)
print('scan done')
