"""Chuẩn hóa bản xuất Drive. Chỉ ghi metadata nguồn vào thư mục riêng."""
import argparse
import csv
import hashlib
import json
import re
import unicodedata
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
FIELDS = 'id lesson level level_label pos_vi pos_en pos_display word ipa audio_url meaning_vi example_en example_vi'.split()
POS = dict(zip('Noun Verb Adjective Adverb Pronoun Preposition Exclamation Conjunction Determiner Article'.split(),
               'Danh từ|Động từ|Tính từ|Trạng từ|Đại từ|Giới từ|Thán từ|Liên từ|Từ hạn định|Mạo từ'.split('|')))
LEVELS = ('A1','A2','B1')
FIXES = {
    'the': ('Article','mạo từ xác định','The door is open.','Cửa đang mở.'),
    'an': ('Article','mạo từ không xác định','I have an apple.','Tôi có một quả táo.'),
    'are': ('Verb','là (dạng của be)','We are students.','Chúng tôi là sinh viên.'),
}

def read_source(stream):
    reader = csv.DictReader(stream, strict=True)
    if reader.fieldnames != FIELDS:
        raise ValueError('Sai tiêu đề CSV')
    rows = []
    for row in reader:
        if None in row or None in row.values():
            raise ValueError(f'Sai số cột tại dòng {reader.line_num}')
        rows.append({k:unicodedata.normalize('NFC',v.strip()) for k,v in row.items()})
    return rows

def export(path, rows):
    with path.open('w',encoding='utf-8',newline='') as f:
        writer = csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n')
        writer.writeheader()
        writer.writerows(rows)
    with path.open(encoding='utf-8',newline='') as f:
        if list(csv.DictReader(f)) != rows:
            raise ValueError(path.name)

def inspect_rows(rows):
    ids = Counter(r['id'] for r in rows)
    senses = Counter((r['word'].casefold(),r['pos_en'],r['example_en']) for r in rows)
    stats = Counter(total=len(rows))
    for r in rows:
        flags = []
        word = r['word'].casefold()
        stats[r['level']] += 1
        for key in FIELDS:
            if not r[key]:
                stats['missing_'+key] += 1
        if not re.fullmatch(r'[ab]\d_l\d+_\d+',r['id']) or not r['id'].startswith(r['level'].lower()+'_'):
            flags.append('bad_id')
        if ids[r['id']] > 1:
            flags.append('duplicate_id')
        if senses[word,r['pos_en'],r['example_en']] > 1:
            flags.append('duplicate_sense')
        if not all(r[k] for k in ('word','lesson','level','pos_en','example_en')):
            flags.append('incomplete')
        if not flags:
            stats['valid'] += 1
        if r['level'] not in LEVELS:
            flags.append('out_of_scope')
        if POS.get(r['pos_en'])!=r['pos_vi'] or r['pos_display']!=r['pos_vi']+' · '+r['pos_en']:
            flags.append('pos_labels')
        if 'they used the word ' in r['example_en'].lower() and 'in context' in r['example_en'].lower():
            flags.append('placeholder')
        if word and not re.search(r'(?<!\w)'+re.escape(word)+r'(?!\w)',r['example_en'],re.I):
            flags.append('check_example')
        stats.update(flags)
        r['sourceFlags'] = '|'.join(flags)
        r['reviewStatus'] = 'OUT_OF_SCOPE' if 'out_of_scope' in flags else 'NEEDS_REVIEW'
        r['lessonKey'] = ''
    return stats

def prepare(source, output):
    if output.resolve().is_relative_to(HERE.parents[2]):
        raise ValueError('Chọn thư mục ngoài repo')
    output.mkdir(parents=True,exist_ok=True)
    with source.open(encoding='utf-8-sig',newline='') as f:
        rows = read_source(f)
    stats = inspect_rows(rows)
    with (HERE/'demo.psv').open(encoding='utf-8',newline='') as f:
        choices = list(csv.DictReader(f,delimiter='|'))
    with (HERE/'seed_mapping.csv').open(encoding='utf-8') as f:
        lessons = {x['lessonKey']:x for x in csv.DictReader(f)}
    with (HERE/'seed_reviewed.csv').open(encoding='utf-8') as f:
        existing = {x['word'].casefold() for x in csv.DictReader(f)}
    with (HERE/'needs_review.csv').open(encoding='utf-8') as f:
        existing.update(x['word'].casefold() for x in csv.DictReader(f))
    chosen = {}
    for x in choices:
        key = (lessons[x['lessonKey']]['level'],x['word'])
        if key in chosen or key[1] in existing or not all(x.values()):
            raise ValueError(key)
        chosen[key] = x
    demo = []
    for r in rows:
        key = (r['level'],r['word'])
        x = chosen.get(key)
        if r['reviewStatus']=='OUT_OF_SCOPE' or any(flag in r['sourceFlags'] for flag in ('duplicate','bad_id','incomplete')):
            continue
        if x:
            pos,meaning,en,vi = (x[k] for k in ('pos_en','meaning_vi','example_en','example_vi'))
        elif r['word'] in FIXES:
            pos,meaning,en,vi = FIXES[r['word']]
        else:
            continue
        if r['meaning_vi'] and r['meaning_vi']!=meaning or r['example_vi'] and r['example_vi']!=vi:
            raise ValueError('Cần giữ và đối chiếu bản dịch '+r['id'])
        if not re.search(r'\b'+re.escape(r['word'])+r'\b',en,re.I):
            raise ValueError(en)
        stats['pos_changed'] += pos != r['pos_en']
        stats['example_changed'] += en != r['example_en']
        stats['placeholder_replaced'] += 'placeholder' in r['sourceFlags']
        stats['added_meaning'] += not r['meaning_vi']
        stats['added_example_vi'] += not r['example_vi']
        r.update(pos_en=pos,pos_vi=POS[pos],pos_display=POS[pos]+' · '+pos,
                 meaning_vi=meaning,example_en=en,example_vi=vi,reviewStatus='REVIEWED')
        if x:
            r['lessonKey'] = x['lessonKey']
            # Không đưa audio, IPA hoặc câu ví dụ gốc lên Git.
            demo.append({k:r[k] for k in ('id','lessonKey','level','word','pos_en','pos_vi','pos_display','meaning_vi','example_en','example_vi','reviewStatus')})
    if Counter(x['level'] for x in demo)!={level:20 for level in LEVELS} or len({x['id'] for x in demo})!=60:
        raise ValueError('Cần rà soát lại phân bố demo')
    demo.sort(key=lambda x:(x['lessonKey'],x['word']))
    mapping = []
    for k,item in lessons.items():
        count = sum(x['lessonKey']==k for x in demo)
        if count!=10:
            raise ValueError(k)
        mapping.append(dict(item,reviewed=str(count),status='PROPOSED'))
    exports = [output/'vocabulary_full_normalized.csv',output/'needs_review.csv',output/'demo_metadata.csv']
    if source.resolve() in [p.resolve() for p in exports]:
        raise ValueError('Không ghi đè nguồn')
    export(exports[0],rows)
    export(exports[1],[r for r in rows if r['reviewStatus']=='NEEDS_REVIEW'])
    export(exports[2],[r for r in rows if r['lessonKey']])
    export(HERE/'vocabulary_demo_reviewed.csv',demo)
    export(HERE/'lesson_mapping.csv',mapping)
    path = HERE/'vocabulary_demo_reviewed.json'
    path.write_text(json.dumps(demo,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    assert json.loads(path.read_text(encoding='utf-8'))==demo
    print(hashlib.sha256(source.read_bytes()).hexdigest())
    print(dict(stats),Counter(r['reviewStatus'] for r in rows))

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('source',type=Path)
    parser.add_argument('output',type=Path)
    args=parser.parse_args()
    prepare(args.source,args.output)
