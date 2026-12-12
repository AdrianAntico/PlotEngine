"""Copy the canonical basis tables into the wheel. The source of truth stays in inst/."""
from pathlib import Path
import shutil

from setuptools import setup
from setuptools.command.build_py import build_py
from setuptools.command.sdist import sdist


def _basis_source() -> Path:
    root = Path(__file__).resolve().parents[1] / "inst" / "config" / "basis" / "1.0.0"
    if (root / "representation.csv").is_file():
        return root
    packaged = Path(__file__).resolve().parent / "src" / "plotengine" / "basis" / "1.0.0"
    if (packaged / "representation.csv").is_file():
        return packaged
    raise FileNotFoundError("PlotEngine basis tables are missing from the source distribution")


class BuildPy(build_py):
    def run(self):
        super().run()
        source = _basis_source()
        dest = Path(self.build_lib) / "plotengine" / "basis" / "1.0.0"
        if dest.exists():
            shutil.rmtree(dest)
        shutil.copytree(source, dest)


class SourceDistribution(sdist):
    def make_release_tree(self, base_dir, files):
        super().make_release_tree(base_dir, files)
        destination = Path(base_dir) / "src" / "plotengine" / "basis" / "1.0.0"
        shutil.copytree(_basis_source(), destination, dirs_exist_ok=True)


setup(cmdclass={"build_py": BuildPy, "sdist": SourceDistribution})
