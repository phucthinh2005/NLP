from pathlib import Path
import json
from collections import Counter

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'audit'
a = json.loads((OUT / 'results.json').read_text(encoding='utf-8'))
b = json.loads((OUT / 'systematic_results.json').read_text(encoding='utf-8'))
rows = a['baseline'] + a['hard'] + b['systematic']
summary = []
for suite in ['seed', 'derived', 'existing_tests', 'hard', 'systematic']:
    subset = [row for row in rows if row['suite'] == suite]
    summary.append(f"{suite}: {sum(row['pass'] for row in subset)}/{len(subset)}")
summary.append(f"Duplicate actual trees: {sum(row['duplicates'] for row in rows)}")
summary.append(f"Incorrect gold yields: {sum(not row['valid_yield'] for row in rows if 'valid_yield' in row)}")
summary.append(f"Duplicate gold trees: {sum(len(row['gold']) != len(set(row['gold'])) for row in rows if 'gold' in row)}")
summary.append('')
for row in rows:
    if not row['pass']:
        summary.append(f"FAIL {row['id']}: {row['tokens']}; expected={row['expected']}; returned={row['returned']}")
        summary.extend(row['actual'])
summary.append('\nScope observations (not classified as confirmed assignment errors):')
for row in a['scope']:
    summary.append(f"{row['id']}: {row['tokens']} => {row['returned']}")
    summary.extend(row['actual'])
(OUT / 'test_summary.txt').write_text('\n'.join(summary) + '\n', encoding='utf-8')

baseline_ids = [row['id'] for row in a['baseline']]
assert len(baseline_ids) == len(set(baseline_ids))
assert all(row['pass'] for row in a['baseline'])
assert all(row['pass'] for row in b['systematic'])
assert all(row['pass'] for row in b['derived_checks'])
assert {row['id'] for row in a['hard'] if not row['pass']} == {'invalid40', 'invalid41', 'invalid42'}
assert all(row['duplicates'] == 0 for row in rows)
assert all(row['valid_yield'] for row in rows if 'valid_yield' in row)
print('\n'.join(summary[:8]))
