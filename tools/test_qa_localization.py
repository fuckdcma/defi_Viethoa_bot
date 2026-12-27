"""Synthetic, text-only tests for the read-only localization checker."""
import json
import tempfile
import unittest
from pathlib import Path
from qa_localization import (NAMES, DuplicateKey, audit, differences,
                             format_signature, numeric_tokens, parse, validate_screenshot_supplement,
                             validate_remaining_audit, validate_progress_files)

class FormatTests(unittest.TestCase):
    def test_duplicate_key(self):
        with self.assertRaises(DuplicateKey):
            parse('{"hello":"Xin chào","hello":"Chào"}')

    def test_literal_percent_before_ordinary_words(self):
        self.assertEqual(differences("100% is enabled", "100% được bật"), [])
        self.assertEqual(differences("0% for this setting", "0% cho mục này"), [])

    def test_actual_placeholder_preserved(self):
        self.assertEqual(differences("%d items · %+0.2f s · %s",
                                     "%d mục · %+0.2f s · %s"), [])
        self.assertIn("printf", differences("%d items · %s", "%s mục · %d"))

    def test_escaped_percent_and_star_width(self):
        self.assertEqual(differences("%*.*f ms · %d%%", "%*.*f ms · %d%%"), [])
        self.assertIn("printf", differences("%d%%", "%d%"))

    def test_named_variables_and_tags(self):
        self.assertEqual(differences("[b]{NAME}[/b] $PLACE", "[b]{NAME}[/b] $PLACE"), [])
        self.assertIn("brace", differences("{NAME}", "{name}"))
        self.assertIn("dollar", differences("$PLACE", "nơi này"))
        self.assertIn("bbcode", differences("[b]Name[/b]", "[i]Tên[/i]"))

    def test_edges_newline_nfc(self):
        self.assertIn("leading", differences("  menu", "trình đơn"))
        self.assertIn("trailing", differences("menu ", "trình đơn"))
        self.assertIn("newlines", differences("one\\ntwo", "một\nhai"))
        self.assertIn("NFC", differences("Vietnamese", "Vie\u0302\u0323t Nam"))

    def test_numbers_are_review_only(self):
        self.assertNotEqual(numeric_tokens("14.5 ms"), numeric_tokens("14,5 ms"))

class ScreenshotSupplementTests(unittest.TestCase):
    def setUp(self):
        self.data={"flat_candidates":{"PLAY":"CHƠI"},
                   "anchors":[{"key":"PLAY","source":"Translated/01_Game.json:1"}]}
        self.index={("Translated/01_Game.json",1):("PLAY (ENTER)","CHƠI (ENTER)")}
    def test_separate_candidate(self):
        self.assertEqual(validate_screenshot_supplement(self.data,self.index,{}),[])
    def test_overlap_detected(self):
        self.assertEqual(validate_screenshot_supplement(self.data,self.index,{"PLAY":"CHƠI"})[0]["type"],"screenshot_overlap")
    def test_stale_anchor_detected(self):
        self.assertEqual(validate_screenshot_supplement(self.data,{},{} )[0]["type"],"screenshot_anchor_stale")

class ResidualAuditTests(unittest.TestCase):
    def setUp(self):
        self.index={('a.json',1):('Blank',''),('a.json',2):('Hello','Chào')}
        self.data={'total':1,'groups':{'single':1},'files':{'a.json':{'count':1,
                   'groups':{'single':1},'rows':[[1,'single','Blank']]}}}
        self.queue={'rows':[{'path':'a.json','ordinal':1,'group':'single'}]}
    def test_exact_residual(self):
        self.assertFalse(validate_remaining_audit(self.data,self.index,self.queue))
    def test_stale_residual_key(self):
        self.data['files']['a.json']['rows'][0][2]='Other'
        self.assertIn('audit_key_or_value_stale', {e['type'] for e in
                     validate_remaining_audit(self.data,self.index,self.queue)})
    def test_residual_duplicate(self):
        self.data['files']['a.json']['rows'].append([1,'single','Blank'])
        self.assertIn('audit_duplicate_row', {e['type'] for e in
                     validate_remaining_audit(self.data,self.index,self.queue)})
    def test_residual_group_mismatch(self):
        self.queue['rows'][0]['group']='other'
        self.assertIn('audit_queue_group_stale', {e['type'] for e in
                     validate_remaining_audit(self.data,self.index,self.queue)})
    def test_progress_per_file_counts(self):
        actual=[{'path':'a.json','total':2,'filled':1,'blank':1,'verbatim':0}]
        declared={'files':[{'file':'a.json','total':2,'filled':1,'blank':1,'verbatim_nonblank':0}]}
        self.assertFalse(validate_progress_files(declared,actual))
        declared['files'][0]['filled']=0
        self.assertIn('progress_file_count_stale', {e['type'] for e in
                     validate_progress_files(declared,actual)})

class SnapshotTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)/"repo"
        self.pinned = Path(self.tmp.name)/"pinned"
        for n in NAMES:
            for target, source in (("Translated","Source"),("v0.1.275","v0.1.275")):
                self.put(self.root/f"{target}/{n}.json", {})
                self.put(self.pinned/f"{source}/{n}.json", {})
        for i in range(1,6):
            self.put(self.root/f"context/display_catalog/part_{i:02d}.json", {})
        self.put(self.pinned/"Source/01_Game.json", {"Hello %s":"", "Blank":""})
        self.put(self.root/"Translated/01_Game.json", {"Hello %s":"Chào %s","Blank":""})
        self.put(self.root/"context/display_catalog/part_01.json", {"Hello %s":"Chào %s"})

    def tearDown(self):
        self.tmp.cleanup()

    @staticmethod
    def put(path, data):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")

    def run_data(self):
        return audit(self.root,self.pinned,False)

    def test_clean_snapshot(self):
        r=self.run_data()
        self.assertEqual(r["summary"]["total"],2)
        self.assertEqual(r["summary"]["filled"],1)
        self.assertEqual(r["summary"]["catalog_overlap"],1)
        self.assertFalse(r["errors"])

    def test_key_order(self):
        self.put(self.root/"Translated/01_Game.json", {"Blank":"","Hello %s":"Chào %s"})
        self.assertIn("key_order_or_set", {e["type"] for e in self.run_data()["errors"]})

    def test_missing_placeholder_and_catalog_conflict(self):
        self.put(self.root/"Translated/01_Game.json", {"Hello %s":"Chào","Blank":""})
        errors={e["type"] for e in self.run_data()["errors"]}
        self.assertIn("format",errors)
        self.assertIn("primary_catalog_conflict", errors)

    def test_crossfile_conflict(self):
        self.put(self.pinned/"v0.1.275/01_Game.json", {"Hello %s":""})
        self.put(self.root/"v0.1.275/01_Game.json", {"Hello %s":"Xin chào %s"})
        self.assertIn("conflicting_primary_key", {e["type"] for e in self.run_data()["errors"]})

    def test_old_source_change(self):
        self.put(self.root/"Source/01_Game.json", {"Hello %s":"altered","Blank":""})
        self.assertIn("old_source_changed", {e["type"] for e in self.run_data()["errors"]})

    def test_catalog_duplicate(self):
        self.put(self.root/"context/display_catalog/part_02.json", {"Hello %s":"Chào %s"})
        self.assertIn("duplicate_catalog_key", {e["type"] for e in self.run_data()["errors"]})

    def test_duplicate_raw_json_raises(self):
        path=self.root/"Translated/01_Game.json"
        path.write_text('{"Hello %s":"Chào %s","Hello %s":"Xin chào %s"}', encoding="utf-8")
        with self.assertRaises(DuplicateKey):
            self.run_data()

if __name__ == "__main__":
    unittest.main()
