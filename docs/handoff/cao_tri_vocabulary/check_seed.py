"""Đọc seed V2 ở chế độ chỉ đọc, xuất CSV để đối chiếu với API."""
import csv
import hashlib
import re
from pathlib import Path

folder = Path(__file__).resolve().parent
seed = folder.parents[2] / 'backend/src/main/resources/db/migration/V2__seed_learning_content.sql'
raw = seed.read_bytes()
lines = raw.decode('utf-8-sig').splitlines()
print(hashlib.sha256(raw).hexdigest())
lessons = {}
words = []
seen = set()
section = ''
for n, line in enumerate(lines, 1):
    if line.startswith('-- '):
        section = line[3:]
    if not re.match(r'^\(\d', line) or section not in ('LESSONS','VOCABULARIES'):
        continue
    row = next(csv.reader([line[1:-2]], quotechar="'", skipinitialspace=True, strict=True))
    if section == 'LESSONS':
        lesson, unit, title, order = row
        lessons[lesson] = ({'1':'A1','2':'A2','3':'B1'}[unit], title)
        continue
    lesson, word, meaning, example = row
    level, title = lessons[lesson]
    assert all(item.strip() for item in row), n
    assert re.search(r'\b'+re.escape(word)+r'\b',example,re.I), n
    key = (word.casefold(),meaning.casefold(),title)
    assert key not in seen, n
    seen.add(key)
    status = 'NEEDS_REVIEW' if word in ('nearby','intersection') else 'REVIEWED'
    words.append([f'V2-L{n}',word,meaning,example,level,title,lesson,f'{seed.name}#{n}','SEED',status])

def export(name, header, rows):
    path = folder / name
    with path.open('w', encoding='utf-8', newline='') as out:
        writer = csv.writer(out,lineterminator='\n')
        writer.writerow(header.split(','))
        writer.writerows(rows)
    with path.open(encoding='utf-8',newline='') as data:
        assert list(csv.reader(data))[1:] == rows

assert len(words)==30 and len(lessons)==6
for state, name in [('REVIEWED','vocabulary_demo_reviewed.csv'),('NEEDS_REVIEW','needs_review.csv')]:
    subset = [w for w in words if w[-1]==state]
    export(name,'sourceId,word,meaningVi,example,level,topic,lessonKey,sourceRef,levelBasis,reviewStatus',subset)
    print(state,len(subset))
mapping = []
for lesson,(level,title) in lessons.items():
    count = sum(w[6]==lesson and w[-1]=='REVIEWED' for w in words)
    mapping.append([lesson,level,title,str(count),'V2_ONLY'])
export('lesson_mapping.csv','lessonKey,level,title,reviewed,status',mapping)
