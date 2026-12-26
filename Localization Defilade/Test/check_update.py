"""Local QA for the v0.1.277 update. Never write to release or translator files."""
import shutil
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
import update_scan as scan
import catalog as c
import update_pack as pack

def rejected(fn):
    try:
        fn()
    except ValueError:
        return
    raise AssertionError('Invalid draft accepted')


def check():
    base = scan.ROOT/'27690032'
    fresh = scan.snapshot('27690032')
    old = c.load(c.EV/'zh_CN.json')['messages']
    current = c.load(fresh/'Evidence/zh_CN.json')['messages']
    data = pack.read_source()
    todo = current.keys()-old.keys()-data.keys()
    assert len(todo)==192
    assert len(current)==6853 and len(current.keys()-old.keys())==197
    assert (current.keys()-data.keys())==todo|c.load(base/'Dich/ConLai/01_Game.json').keys()
    assert not scan.compare_fonts(c.ROOT,fresh)['changed']
    assert scan.interfaces(c.ROOT)==scan.interfaces(fresh)
    with TemporaryDirectory(dir=c.ROOT/'Test',prefix='draft-') as tmp:
        folder = Path(tmp)
        for name in ('Dich','DoiChieu'):
            shutil.copytree(base/name,folder/name)
        path = folder/'Dich/01_Game.json'
        rows = c.load(path)
        assert rows.keys()==todo
        rows['%s HAS RUN OUT OF TICKETS']='Đã hết điểm'
        c.save(path,rows)
        rejected(lambda:scan.read_drafts(folder))
        rows['%s HAS RUN OUT OF TICKETS']='%s ĐÃ HẾT ĐIỂM'
        rows['ZOOM IN']='PHÓNG TO'
        rows['zoom in and out while held']=''
        rows['not a game key']=''
        c.save(path,rows)
        rejected(lambda:scan.read_drafts(folder))
        del rows['not a game key']
        c.save(path,rows)
        menu = folder/'Dich/07_Custom.json'
        teaser = c.load(menu)
        teaser['New, Saves, Soldiers']='Điểm mới, bản lưu, binh lính'
        c.save(menu,teaser)
        scan.create_drafts(folder,{},set(),{})
        addition = scan.read_drafts(folder)
        assert addition['ZOOM IN']=='PHÓNG TO'
        rejected(lambda:scan.merge({'ZOOM IN':'khác'},addition,set(addition)))
        merged = data.copy()
        scan.merge(merged,addition,set(scan.load_index(fresh)))
        assert merged['ZOOM IN']=='PHÓNG TO' and merged.keys()>=data.keys()
        assert not (set(rows)-set(addition)) & (merged.keys()-data.keys())
        assert 'zoom in and out while held' not in merged
        if '--runtime' in sys.argv:
            assert scan.rt.identity()==c.load(fresh/'success.json')
            testout = c.ROOT/'Test/update-smoke'
            pack.package(testout,scan.rt.identity(),scan.version(fresh),merged)
    print('PASS | game delta, draft validation and carry-over')

if __name__=='__main__':
    check()
