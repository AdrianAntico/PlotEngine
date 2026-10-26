FROM python:3.12-slim@sha256:a0f57064cbdcd6285fa45f51237ab0b35ea8ebaed06a1f5973e89e19dfb86704 AS base
ENV PYTHONDONTWRITEBYTECODE=1 POLARS_MAX_THREADS=2
COPY dist/*.whl /tmp/wheels/
RUN python -m pip install --no-cache-dir /tmp/wheels/*.whl
RUN python -c "import importlib.util,shutil; assert importlib.util.find_spec('pandas') is None; assert importlib.util.find_spec('pyarrow') is None; assert shutil.which('R') is None; assert shutil.which('Rscript') is None; print('BASE: installed without R, pandas or pyarrow')"
RUN python -m visualization_intelligence.examples.complete_workflow /base-demo
FROM base AS qualification
RUN python -m pip install --no-cache-dir pytest pandas pyarrow
WORKDIR /qualification
COPY tests/ tests/
COPY tools/no_r_check.py tools/live_exercise.py ./
CMD ["python", "no_r_check.py", "/evidence"]
