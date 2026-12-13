"""Execute README programs twice and open their offline exports in real Chromium."""
from pathlib import Path
import os
import re
import shutil
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[2]
language = sys.argv[1]
browser = os.getenv("PLOTENGINE_CHROME") or shutil.which("google-chrome")
if not browser:
    raise RuntimeError("Set PLOTENGINE_CHROME to a Chromium executable.")
programs = re.findall(r"```"+language+r"\n(.*?)```", (root/"README.md").read_text("utf8"), re.S)
assert len(programs) == (3 if language == "r" else 2)
with tempfile.TemporaryDirectory() as folder:
    script = Path(folder)/("readme."+language)
    # The package has already been installed into this job's clean test environment.
    preview, export = [code for code in programs if "Lines(" in code]
    assert "Export(" in export and "Export(" not in preview
    script.write_text("\n".join([preview, export, export]),encoding="utf8")
    runner = ["Rscript"] if language == "r" else [sys.executable, "-I"]
    subprocess.run([*runner,script],cwd=folder,check=True)
    exports = list(Path(folder).glob("counter*/index.html"))
    assert len(exports)==2, exports
    for page in exports:
        check = page.with_name("check.html")
        probe = """<script>
        window.addEventListener('load',()=>{
          const timer=setInterval(()=>{
            const host=document.querySelector('[_echarts_instance_]');
            const chart=host && echarts.getInstanceByDom(host);
            if(!chart || !host.querySelector('canvas,svg'))return;
            const series=chart.getModel().getSeries();
            const july=series.map(s=>s.getData().get(s.getData().mapDimension('y'),6));
            if(series.length===2 && series.every(s=>s.getData().count()===12) &&
               july.join(',')==='74,46' && chart.getZr().storage.getDisplayList().some(
                 s=>s.type==='tspan' && s.style.text==='Counter takings')) {
              document.body.setAttribute('data-july',july.join(','));
              clearInterval(timer);
            }
          },50);
        });
        </script>"""
        check.write_text(page.read_text("utf8").replace("</body>",probe+"</body>"),encoding="utf8")
        output = subprocess.run([browser,"--headless=new","--no-first-run","--disable-background-networking",
            "--host-resolver-rules=MAP * ~NOTFOUND","--user-data-dir="+str(Path(folder)/"profile"),
            "--virtual-time-budget=5000","--dump-dom",check.as_uri()],capture_output=True,
            timeout=90,check=True)
        assert b'data-july="74,46"' in output.stdout, output.stderr[-800:]
        print(language,page.parent.name,"rendered both 12-month lines and July 74/46")
