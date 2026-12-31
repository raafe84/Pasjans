"""Compile a WinCE/ARM test host using the OpenIHU SDK; no vehicle deployment."""
import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile
ROOT=Path(__file__).resolve().parents[1]
def sdk_path(path):
    sdk=Path(path).expanduser().resolve()
    if (sdk/"sdk").is_dir():sdk=sdk/"sdk"
    if not (sdk/"samples/dim-custom-image/ihu/toolchain.py").is_file():raise SystemExit("OpenIHU SDK path not found: "+str(sdk))
    return sdk
def build(sdk,out):
    sample=sdk/"samples/dim-custom-image"
    sys.path.insert(0,str(sample/"ihu"))
    import toolchain
    out.mkdir(parents=True,exist_ok=True)
    tc=toolchain.Ihu(str(sdk),str(out))
    tc.imports("coredll",[str(sdk/"spec/coredll.spec"),str(sample/"ihu/coredll_more.spec")])
    tc.cxx_imports("qt",str(ROOT/"native/qt.imports"))
    objs=[]
    for f in ("main.cpp","shell.cpp"):
        obj=out/(Path(f).stem+".o")
        subprocess.check_call(tc.cxx+tc.cflags+tc.cxxflags+["-Wall","-c","-o",str(obj),str(ROOT/"native"/f)])
        objs.append(str(obj))
    exe=Path(tc.link("PasjansDev.exe",objs,["coredll","qt"]))
    subprocess.check_call([sys.executable,str(ROOT/"tools/verify_ihu.py"),"--sdk",str(sdk),"--exe",str(exe)])
    return exe
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--sdk",default=os.environ.get("OPENIHU_SDK",str(Path.home()/"OpenIHU/sdk")))
    p.add_argument("--output",default=str(ROOT/"build/bench_only/PasjansDev.exe"))
    a=p.parse_args()
    out=Path(a.output).resolve();out.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="pasjans-arm-") as tmp:
        exe=build(sdk_path(a.sdk),Path(tmp))
        import shutil
        shutil.copy2(exe,out)
    print("BUILD SUCCESS",out)
if __name__=="__main__":main()
