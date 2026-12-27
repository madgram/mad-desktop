import getpass
import os
from pathlib import Path
import re
import runpy
import subprocess
import tempfile


def main():
    root = Path(__file__).resolve().parent.parent
    prepare = runpy.run_path(str(Path(__file__).resolve().with_name("prepare-mad-release.py")))
    environment = prepare["build_environment"]()
    environment["CMAKE_GENERATOR"] = prepare["visual_studio_generator"](environment)
    subprocess.run([
        str(root / "ThirdParty/NuGet/nuget.exe"), "install", "Microsoft.Web.WebView2",
        "-Version", "1.0.1901.177", "-ExcludeVersion", "-NonInteractive",
        "-Source", "https://api.nuget.org/v3/index.json",
        "-OutputDirectory", str(root / "tdesktop/out/packages"),
    ], check=True)
    api_id = input("api_id: ").strip()
    api_hash = getpass.getpass("api_hash (hidden): ").strip()
    if not re.fullmatch(r"[1-9][0-9]*", api_id) or not re.fullmatch(r"[a-fA-F0-9]{32}", api_hash):
        raise SystemExit("invalid api_id or api_hash")
    with tempfile.TemporaryDirectory(prefix="mad-configure-") as temporary:
        preload = Path(temporary) / "credentials.cmake"
        preload.write_text(
            f'set(TDESKTOP_API_ID "{api_id}" CACHE STRING "" FORCE)\n'
            f'set(TDESKTOP_API_HASH "{api_hash}" CACHE STRING "" FORCE)\n',
            encoding="utf-8",
        )
        command = (
            f'call configure.bat x64 -Tv143,version=14.44 -C "{preload}" '
            '-D DESKTOP_APP_DISABLE_AUTOUPDATE=ON -D TELE_BUILD=0'
        )
        shell = os.environ.get("COMSPEC", "cmd.exe")
        result = subprocess.run(
            f'"{shell}" /d /s /c "{command}"',
            cwd=root / "tdesktop/Telegram",
            env=environment,
        )
    raise SystemExit(result.returncode)


if __name__ == "__main__":
    main()
