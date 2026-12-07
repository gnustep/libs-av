#!/usr/bin/env python3
"""List empty Objective-C implementations, including shared source files."""
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parent.parent
empty = []
for source in sorted((root / 'AVFoundation').glob('*.m')):
    text = source.read_text()
    text = re.sub(r'/\*.*?\*/|//[^\n]*', '', text, flags=re.S)
    for match in re.finditer(r'@implementation\s+(\w+)(.*?)@end', text, re.S):
        if not match.group(2).strip():
            empty.append((match.group(1), source.name))

for name, source in empty:
    print(f'{name}: {source}')
print(f'Empty implementations: {len(empty)}')
sys.exit(bool(empty))
