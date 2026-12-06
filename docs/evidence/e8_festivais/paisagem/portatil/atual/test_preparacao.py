"""A repeatable portable fixture must follow changes in the source tree."""
from pathlib import Path
import json,shutil,subprocess,sys,tempfile,unittest


class Preparation(unittest.TestCase):
    def test_repeated_copy_tracks_original_files_only(self):
        original=Path(__file__).resolve().parent.parent
        with tempfile.TemporaryDirectory(prefix='lunavale-probe-') as scratch:
            source=Path(scratch)/'project'
            output=Path(scratch)/'fixture'
            docs=source/'docs/evidence/e8_festivais/paisagem/portatil'
            docs.mkdir(parents=True)
            for n in ('montar.py','lista.gd'):
                shutil.copy(original/n,docs/n)
            base=['project.godot','export_presets.cfg','scripts/release_campaign.gd','assets/current.webp']
            old=['assets/old.webp','assets/old.webp.import']
            for name in base+old:
                p=source/name
                p.parent.mkdir(exist_ok=True)
                p.write_text('original')
            def prepare():
                subprocess.run([sys.executable,str(docs/'montar.py'),str(output)],
                               capture_output=True,check=True)
            prepare()
            for name in old:
                self.assertEqual((output/name).read_text(),'original')
                (source/name).unlink()
            new='assets/new.webp'
            (source/new).write_text('new')
            (output/'assets/user.webp').write_text('keep this')
            prepare()
            prepare()
            for name in old:
                self.assertFalse((output/name).exists())
                entries=list((output/'.retired-inputs').glob('*/'+name))
                self.assertEqual(len(entries),1)
                self.assertEqual(entries[0].read_text(),'original')
            self.assertTrue((output/'.retired-inputs/.gdignore').is_file())
            self.assertEqual((output/'assets/user.webp').read_text(),'keep this')
            self.assertEqual((output/new).read_text(),'new')
            listing=json.loads((output/'.lunavale-light-fixture').read_text())
            self.assertEqual(set(listing),set(base+[new]))


if __name__=='__main__':
    unittest.main()
