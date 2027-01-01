import csv
import io
import json
import unittest
from prepare import FIELDS, HERE, inspect_rows, read_source


class VocabularyTest(unittest.TestCase):
    def test_unicode_and_quotes(self):
        text = io.StringIO()
        writer = csv.DictWriter(text, fieldnames=FIELDS)
        writer.writeheader()
        writer.writerow({'word': '  cafe\u0301 ', 'meaning_vi': 'quán cà phê',
                         'example_en': 'He said, "Hi!"\nShe smiled.'})
        text.seek(0)
        row = read_source(text)[0]
        self.assertEqual(row['word'], 'café')
        self.assertEqual(row['meaning_vi'], 'quán cà phê')
        self.assertIn('"Hi!"\n', row['example_en'])

    def test_short_row(self):
        with self.assertRaises(ValueError):
            read_source(io.StringIO(','.join(FIELDS)+'\na,b,c\n'))

    def test_duplicates_and_missing(self):
        row = dict.fromkeys(FIELDS, '')
        row.update(id='a1_l001_0001', level='A1',word='book',
                   example_en='They used the word book in context.')
        stats = inspect_rows([row.copy(),row.copy()])
        for key in ('missing_meaning_vi','missing_example_vi','duplicate_id',
                    'duplicate_sense','placeholder','incomplete'):
            self.assertEqual(stats[key],2)
        self.assertEqual(stats['valid'],0)

    def test_demo_round_trip(self):
        with (HERE/'vocabulary_demo_reviewed.csv').open(encoding='utf-8',newline='') as f:
            rows = list(csv.DictReader(f))
        self.assertEqual(rows,json.loads((HERE/'vocabulary_demo_reviewed.json').read_text(encoding='utf-8')))
        self.assertEqual(len({r['word'].casefold() for r in rows}),60)
        for r in rows:
            self.assertTrue(all(r.values()))
            self.assertNotIn('used the word',r['example_en'])
            self.assertIn(r['level'],('A1','A2','B1'))
            self.assertIn(r['lessonKey'],'123456')
            self.assertEqual(r['reviewStatus'],'REVIEWED')


if __name__=='__main__':
    unittest.main()
