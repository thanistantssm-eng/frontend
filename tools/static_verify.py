#!/usr/bin/env python3
"""Source-level verifier that works even on machines without Flutter installed."""
from pathlib import Path
import json, re, sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

route_file = (ROOT / 'lib/app/route_names.dart').read_text(encoding='utf-8')
all_body = route_file.split('static const List<String> all = [', 1)[1].split('];', 1)[0]
routes = [x.strip() for x in all_body.replace('\n', ' ').split(',') if x.strip()]
if len(routes) != 93: errors.append(f'Expected 93 routes, found {len(routes)}')
if len(set(routes)) != 93: errors.append('Route inventory contains duplicates')
factory = (ROOT / 'lib/app/route_factory.dart').read_text(encoding='utf-8')
for route in routes:
    if f'case WaRoutes.{route}:' not in factory:
        errors.append(f'Route factory missing: {route}')

contract = json.loads((ROOT / 'docs/backend_contract/api-v1-frozen.json').read_text(encoding='utf-8'))
if contract.get('routeCount') != 109 or len(contract.get('routes', [])) != 109:
    errors.append('Frozen API contract no longer contains 109 routes')
expected_hash = 'ecc306315fe3ba68fe00e6ef6d673d3b40b85a6b90fad44151fca268d07489b8'
if contract.get('sha256') != expected_hash:
    errors.append('Frozen API contract hash changed')
generated = (ROOT / 'lib/data/api_endpoints.dart').read_text(encoding='utf-8')
if generated.count('ApiRouteDef(methods:') != 109:
    errors.append('Generated API route catalog is incomplete')


# Verify every concrete WhileAwayApi HTTP call matches method + path in the frozen contract.
valid = set()
for route in contract['routes']:
    path = route['path'].replace('/api/v1', '', 1)
    path = re.sub(r'\{[^}]+\}', '{}', path)
    for method in route['methods']:
        valid.add((method, path))
wrapper = (ROOT / 'lib/data/whileaway_api.dart').read_text(encoding='utf-8')
for match in re.finditer(r"client\.(get|post|put|patch|delete|downloadBytes)\(\s*'([^']+)'", wrapper):
    method = match.group(1).upper()
    if method == 'DOWNLOADBYTES': method = 'GET'
    path = re.sub(r'\$\{[^}]+\}', '{}', match.group(2))
    path = re.sub(r'\$[A-Za-z_][A-Za-z0-9_]*', '{}', path)
    if (method, path) not in valid:
        errors.append(f'API wrapper not present in frozen contract: {method} {path}')

# local import existence
for dart in (ROOT / 'lib').rglob('*.dart'):
    source = dart.read_text(encoding='utf-8')
    for match in re.finditer(r"import '([^']+)';", source):
        imp = match.group(1)
        if imp.startswith(('package:', 'dart:')):
            continue
        if not (dart.parent / imp).resolve().exists():
            errors.append(f'Missing import in {dart.relative_to(ROOT)}: {imp}')

# lightweight delimiter scan ignoring strings/comments.
def balanced(path: Path):
    s = path.read_text(encoding='utf-8')
    stack=[]; pairs={')':'(',']':'[','}':'{'}; i=0; state='code'; q=''; triple=False
    while i < len(s):
        ch=s[i]; nx=s[i+1] if i+1<len(s) else ''
        if state=='code':
            if ch=='/' and nx=='/': state='line'; i+=2; continue
            if ch=='/' and nx=='*': state='block'; i+=2; continue
            if ch in "'\"":
                if s[i:i+3] == ch*3: state='string'; q=ch; triple=True; i+=3; continue
                state='string'; q=ch; triple=False; i+=1; continue
            if ch in '([{': stack.append(ch)
            elif ch in ')]}':
                if not stack or stack[-1] != pairs[ch]: return False
                stack.pop()
        elif state=='line':
            if ch=='\n': state='code'
        elif state=='block':
            if ch=='*' and nx=='/': state='code'; i+=2; continue
        else:
            if ch=='\\': i+=2; continue
            if triple:
                if s[i:i+3] == q*3: state='code'; i+=3; continue
            elif ch==q: state='code'
        i+=1
    return not stack

for dart in (ROOT / 'lib').rglob('*.dart'):
    if not balanced(dart):
        errors.append(f'Unbalanced Dart delimiters: {dart.relative_to(ROOT)}')

if errors:
    print('STATIC VERIFY: FAIL')
    for error in errors: print(' -', error)
    sys.exit(1)
print('STATIC VERIFY: PASS')
print(f' - hierarchy routes: {len(routes)}/93')
print(f' - frozen API routes: {len(contract["routes"])}/109')
print(' - local imports: OK')
print(' - Dart delimiter scan: OK')
