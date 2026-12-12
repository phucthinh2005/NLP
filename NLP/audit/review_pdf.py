from pathlib import Path
import re
import unicodedata
from difflib import SequenceMatcher
from pypdf import PdfReader

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'audit'
OUT.mkdir(exist_ok=True)

def normalize(text):
    text = unicodedata.normalize('NFC', text).casefold()
    return re.findall(r'[^\W_]+', text, re.UNICODE)

for name in ['requirements', 'conventions', 'report_template']:
    reader = PdfReader(ROOT / f'{name}.pdf')
    pages = [page.extract_text() or '' for page in reader.pages]
    if not any(page.strip() for page in pages):
        print(f'{name}: {len(pages)} image-only pages; visual inspection of rendered pages required; text comparison unavailable')
        for suffix in ['_original.txt', '_differences.txt']:
            generated = OUT / f'{name}{suffix}'
            if generated.exists() and generated.resolve().is_relative_to(OUT.resolve()):
                generated.unlink()
        continue
    (OUT / f'{name}_original.txt').write_text(
        '\n\n'.join(f'=== PAGE {i+1} ===\n{p}' for i, p in enumerate(pages)), encoding='utf-8')
    md = (ROOT / f'{name}.md').read_text(encoding='utf-8-sig')
    a, b = normalize(md), normalize('\n'.join(pages))
    matcher = SequenceMatcher(None, a, b, autojunk=False)
    differences = [(tag, ' '.join(a[i:j]), ' '.join(b[k:l]))
                   for tag, i, j, k, l in matcher.get_opcodes() if tag != 'equal']
    (OUT / f'{name}_differences.txt').write_text(
        '\n'.join(f'{tag}: MD={x}\nPDF={y}\n' for tag, x, y in differences), encoding='utf-8')
    print(f'{name}: {len(pages)} pages, {len(a)} MD tokens, {len(b)} PDF tokens, similarity {matcher.ratio():.4f}')
    for i, p in enumerate(pages):
        print(f'  page {i+1}: {len(p)} chars; {p[:100].replace(chr(10), " ")}')

for path in ROOT.glob('*.pl'):
    text = path.read_text(encoding='utf-8-sig')
    print(f'{path.name}: NFC={unicodedata.is_normalized("NFC", text)}')
