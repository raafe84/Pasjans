"""Build an experimental locked startup package. Does not publish or install."""
import argparse,hashlib,json,os,re,shutil,subprocess,sys,tempfile,zipfile
from pathlib import Path
from build_native import ROOT,sdk_path,build
p=argparse.ArgumentParser(description=__doc__)
p.add_argument("--version",required=True)
p.add_argument("--package-id",help="Optional bench override; defaults to app.conf")
p.add_argument("--part-number",help="Optional bench override; defaults to app.conf")
p.add_argument("--sdk",default=os.environ.get("OPENIHU_SDK",str(Path.home()/"OpenIHU/sdk")))
a=p.parse_args()
if not re.fullmatch(r"[0-9]\.[0-9]\.[0-9]-test",a.version):p.error("Use X.Y.Z-test (single digits)")
if (a.package_id is None)!=(a.part_number is None):p.error("Supply both ID overrides or neither")
sdk=sdk_path(a.sdk)
sys.path.insert(0,str(sdk/"samples/dim-custom-image/ihu"))
import manifest
conf=manifest.read_conf(str(ROOT/"app.conf"))
package_id=a.package_id if a.package_id is not None else conf.get("PackageID","")
part_number=a.part_number if a.part_number is not None else conf.get("PartNumber","")
if not re.fullmatch(r"0x[0-9a-fA-F]{8}",package_id):p.error("Invalid package ID")
ident="0x%08X"%int(package_id,16)
if ident in ("0x00000000","0x000000C1","0x000000F4","0x000000F5"):p.error("ID reserved for Homebrew, Klocki or Arkanoid")
if not re.fullmatch(r"[0-9]{8}[A-Z]{2}",part_number) or part_number in ("99780432AA","49008401AA","99535041AA"):p.error("Choose a separate verified part number")
code=int(a.version.split("-")[0].replace(".",""))
if code<1:p.error("Version code must be positive")
out=ROOT/"build";out.mkdir(exist_ok=True)
package=out/f"{ident}-{a.version}.zip"
if package.exists():p.error("Package already exists")
subprocess.check_call([sys.executable,str(ROOT/"tools/build.py")],cwd=ROOT)
subprocess.check_call(["node","--test","tests/engine.test.js"],cwd=ROOT)
conf.update(PackageID=ident,PartNumber=part_number,Version=str(code),VersionName=a.version)
with tempfile.TemporaryDirectory(prefix="pasjans-package-") as d:
    work=Path(d);exe=build(sdk,work/"native");stage=work/"pkg";stage.mkdir()
    manifest.write_manifest(conf,str(stage/"ManifestFile.ini"))
    shutil.copy2(exe,stage/"PasjansDev.exe")
    shutil.copytree(ROOT/"qml",stage/"qml",ignore=shutil.ignore_patterns("Desktop.qml"))
    shutil.copytree(ROOT/"licenses",stage/"licenses")
    for path in (ROOT/"assets").glob("*.png"):shutil.copy2(path,stage/path.name)
    store={"name":"Pasjans","version":a.version,"summary":"Original Klondike solitaire; locked vehicle startup test pending verified parked-state service.","author":"Pasjans project","ihu":["3.2"]}
    (stage/"store.json").write_text(json.dumps(store,indent=2),encoding="utf-8")
    tmp=work/"package.zip"
    with zipfile.ZipFile(tmp,"w",zipfile.ZIP_DEFLATED) as z:
        for path in sorted(stage.rglob("*")):
            if path.is_file():z.write(path,path.relative_to(stage).as_posix())
    with zipfile.ZipFile(tmp) as z:
        assert z.testzip() is None
        assert "qml/Desktop.qml" not in z.namelist()
    shutil.copy2(tmp,package)
entry=dict(store,id=ident,versionCode=code,url="packages/"+package.name,size=package.stat().st_size,sha256=hashlib.sha256(package.read_bytes()).hexdigest())
(out/"spappstore.preview.json").write_text(json.dumps({"format":1,"name":"Pasjans — test","discoverable":False,"apps":[entry]},ensure_ascii=False,indent=2),encoding="utf-8")
print("PACKAGE BUILD SUCCESS",package)
print("Vehicle tested: NO. Vehicle release ready: NO. Do not deploy.")
