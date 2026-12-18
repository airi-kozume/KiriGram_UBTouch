"""Verify the deployed Click identity and the two consumers of its push ID."""
import json, subprocess, sys, tempfile
from pathlib import Path
package = "sis.kousaka.teleports"
with tempfile.TemporaryDirectory() as d:
    subprocess.run(["dpkg-deb","-x",sys.argv[1],d],check=True)
    subprocess.run(["dpkg-deb","-e",sys.argv[1],d+"/control"],check=True)
    root = Path(d)
    manifest=json.loads((root/"control/manifest").read_text())
    assert manifest["name"] == package and manifest["architecture"] == "arm64"
    assert manifest["hooks"]["teleports"]["desktop"] == "teleports.desktop"
    assert manifest["hooks"]["push"]["push-helper"] == "push/push-helper.json"
    app=(root/"teleports").read_bytes()
    helper=(root/"push/push").read_bytes()
    for binary in (app,helper):
        assert binary.startswith(b"\x7fELF") and binary[18:20] == b"\xb7\x00"
        assert package.encode("utf-16le") in binary or package.encode() in binary
    assert b'root.appName' not in app and b'Got push token: ' not in app
    assert b'appId: appName + "_teleports"' in app and b'applicationName: appName' in app
    assert list(root.rglob(package+".mo"))
    assert not list(root.rglob("teleports.kousaka.mo"))
    print("PASS", package, manifest["version"], "arm64, push helper, QML and translation domain")
