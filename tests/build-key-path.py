"""Exercise personal-build staging with only the public sample."""
from pathlib import Path
import tempfile,os,sys,re
root=Path(__file__).resolve().parents[1]
os.chdir(root)
s=Path('libs/qtdlib/auth/qtdauthparams.cpp').read_text()
sample=re.search(r'#define KOUSAKA_ID (17349)\n#define KOUSAKA_HASH "([a-z0-9]{32})"',s)
assert sample
with tempfile.TemporaryDirectory() as tmp:
    file=Path(tmp)/'teleports.env'
    file.write_text('API_ID='+sample[1]+'\nAPI_HASH='+sample[2]+'\n')
    file.chmod(0o600)
    code=Path('build-kousaka').read_text()
    source="Path.home()/'.config/kousaka/teleports.env'"
    assert source in code
    code=code.replace(source,'Path('+repr(str(file))+')').replace("('personal' if args.personal else 'sample')","'sample-check'")
    sys.argv=['build-kousaka','--personal']
    exec(compile(code,'build-kousaka','exec'),{'__file__':str(root/'build-kousaka')})
assert not Path('libs/qtdlib/auth/local-api.h').exists()
