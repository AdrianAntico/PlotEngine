"""Copy the canonical basis tables into the wheel. The source of truth stays in inst/."""
from pathlib import Path
import shutil

from setuptools import setup
from setuptools.command.build_py import build_py


def _basis_source() -> Path | None:
    root = Path(__file__).resolve().parents[1] / "inst" / "config" / "basis" / "1.0.0"
    if (root / "representation.csv").is_file():
        return root
    packaged = Path(__file__).resolve().parent / "src" / "visualization_intelligence" / "basis" / "1.0.0"
    if (packaged / "representation.csv").is_file():
        return packaged
    return None


class BuildPy(build_py):
    def run(self):
        super().run()
        source = _basis_source()
        if source is None:
            return
        dest = Path(self.build_lib) / "visualization_intelligence" / "basis" / "1.0.0"
        if dest.exists():
            shutil.rmtree(dest)
        shutil.copytree(source, dest)


setup(cmdclass={"build_py": BuildPy})
