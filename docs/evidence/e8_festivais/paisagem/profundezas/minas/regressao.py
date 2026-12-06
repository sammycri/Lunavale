"""Run the existing dungeon tests in separate disposable profiles."""
import json,os,subprocess,re,sys
from pathlib import Path
import tempfile
ROOT=next(p for p in Path(__file__).resolve().parents if (p/'project.godot').is_file())
TESTS='test_landscape_mines test_e7_aurora_roster test_e7_aurora_pool test_e7_aurora_duel test_e7_abyss_species test_abyss_v3_generation test_aurora_hazard_placement test_clovis_core_guide_placement test_aurora_ore_supply'.split()
def main():
    exe=Path(sys.argv[1]).resolve()
    out=Path(sys.argv[2]).resolve()
    requested=sys.argv[3:] or TESTS
    if not out.is_relative_to(Path(tempfile.gettempdir()).resolve()):
        raise ValueError('Output must be temporary')
    out.mkdir(parents=True,exist_ok=True)
    report={}
    for item in requested:
        if item not in TESTS:raise ValueError(item)
        profiles=re.findall(r'(LUNAVALE_[A-Z\d_]*PROFILE)',(ROOT/'tests'/(item+'.gd')).read_text('utf8'))
        with tempfile.TemporaryDirectory(prefix='mine-'+item+'-') as profile:
            e=dict(os.environ,APPDATA=profile,HOME=profile,XDG_DATA_HOME=profile,LUNAVALE_E8_PROFILE=profile)
            for key in profiles:e[key]=profile
            if item=="test_e7_aurora_duel":e["LUNAVALE_E7_DUEL_QA"]=profile
            cmd=[str(exe),'--headless','--fixed-fps','60','--path',str(ROOT),'--script','res://tests/'+item+'.gd']
            args=['--state-only'] if item=='test_abyss_v3_generation' else []
            if args:cmd.extend(['--',*args])
            proc=subprocess.run(cmd,env=e,timeout=1800,capture_output=True,cwd=ROOT)
            text=(proc.stdout+proc.stderr).decode('utf8','replace')
            clean=proc.returncode==0 and 'ERROR:' not in text and 'leaked' not in text
            (out/(item+'.log')).write_text(text,encoding='utf8')
            report[item]={'args':args,'passed':clean,'exit':proc.returncode,'last':text.strip().splitlines()[-1]}
            print(item,clean,proc.returncode,flush=True)
            (out/'regressao.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf8')
    if not all(v['passed']for v in report.values()):sys.exit(1)
if __name__=='__main__':main()
