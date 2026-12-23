import sys,os
_HERE=os.path.dirname(os.path.abspath(__file__))
R=os.path.dirname(_HERE)
sys.path.insert(0,_HERE)
from frame_lib import *
pal=dict(bg1=(48,26,16),bg2=(150,86,52),accent=(255,204,102),fg=(255,255,255),fg2=(246,230,216))
LAT=f'{R}/assets/fonts/ptserif/PTSerif-Bold.ttf'; LATR=f'{R}/assets/fonts/ptserif/PTSerif-Regular.ttf'
ARB=f'{R}/assets/fonts/almarai/Almarai-ExtraBold.ttf'; ARR=f'{R}/assets/fonts/almarai/Almarai-Regular.ttf'
S=f'{R}/test/screenshots'
files=['02_quiz_answered','03_explanation','04_exam','07_review','09_search','06_practice','01_home','10_home_dark']
import importlib.util as _ilu
_cfgp=os.path.join(R,'store','screenshots','tools','set_config.py')
_spec=_ilu.spec_from_file_location('set_config',_cfgp)
_cfg=_ilu.module_from_spec(_spec); _spec.loader.exec_module(_cfg)
caps={k:list(v) for k,v in _cfg.CAPTIONS.items()}

def refuse_claims():
    """Run the fleet's copy gates before drawing anything.

    Refuses rather than skipping when the sheet is not importable: a gate that
    silently skips is how a free claim shipped in another app's art.
    """
    sheet=os.environ.get('SHEET_DIR') or os.path.abspath(os.path.join(R,'..','roidnet-workflows','store-sheet'))
    if os.path.isdir(os.path.join(sheet,'store-sheet')): sheet=os.path.join(sheet,'store-sheet')
    if not os.path.isdir(os.path.join(sheet,'sheet')):
        raise SystemExit('copy gates not importable: set SHEET_DIR to a roidnet-workflows checkout (looked in %s)'%sheet)
    sys.path.insert(0,sheet)
    from sheet import gates
    bad=gates.no_price_claims(_cfg.as_frames()) or []
    if bad:
        for x in (bad if isinstance(bad,(list,tuple)) else [bad]): print('REFUSED:',x)
        raise SystemExit(1)
    print('copy gates: clean')
ft=_cfg.FEATURE
order=[6,0,1,2,3,4,5,7]
files=[files[i] for i in order]
for k in caps: caps[k]=[caps[k][i] for i in order]
refuse_claims()
for loc in ('tr-TR','en-US','ar'):
    rtl=loc=='ar'; raw={'tr-TR':'tr','en-US':'en','ar':'ar'}[loc]; src=S if raw=='tr' else f'{S}/{raw}'; od=f'{R}/fastlane/metadata/android/{loc}/images'; os.makedirs(od+'/phoneScreenshots',exist_ok=True)
    f_list, c_list = files, caps[loc]
    if loc == 'ar':
        # The Arabic set has no explanation frame: the harness does not capture
        # it, because the explanation under an Arabic chrome is Turkish prose.
        keep = [i for i, f in enumerate(f_list) if f != '03_explanation']
        f_list = [f_list[i] for i in keep]
        c_list = [c_list[i] for i in keep]
    for i,(f,(t,s)) in enumerate(zip(f_list,c_list),1):
        frame(f'{src}/{f}.png',t,s,f'{od}/phoneScreenshots/{i:02d}.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None,crop_top=0)
    feature(f'{R}/assets/icon/icon.png',ft[loc][0],ft[loc][1],[f'{src}/01_home.png',f'{src}/02_quiz_answered.png'],f'{od}/featureGraphic.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None)
