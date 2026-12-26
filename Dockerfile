# 1. Les bibliothèques, figées dans requirements.txt
FROM python:3.14-slim@sha256:6d1ef73b35eb9aa9e2e268517bc82e2e8ec7a74dbac397b46c70b020331084d0 AS bibliotheques
WORKDIR /app
COPY requirements.txt ./
RUN pip install --no-cache-dir --no-compile --require-hashes --target /bibliotheques -r requirements.txt
ENV PYTHONPATH=/bibliotheques PYTHONDONTWRITEBYTECODE=1

# 2. Vérifier
FROM bibliotheques AS essais
COPY requirements-essais.txt ./
RUN pip install --no-cache-dir --require-hashes -r requirements-essais.txt
COPY . .
RUN ruff check . && python -m unittest

# 3. Livrer : Python, les bibliothèques et le site. L'outil d'installation s'en va
FROM python:3.14-slim@sha256:6d1ef73b35eb9aa9e2e268517bc82e2e8ec7a74dbac397b46c70b020331084d0
RUN pip uninstall -q -y pip --root-user-action=ignore && install -d -o 10001 /donnees
WORKDIR /app
COPY --from=bibliotheques /bibliotheques /bibliotheques
COPY --from=essais /app/tournee ./tournee
ENV PYTHONPATH=/bibliotheques PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 DONNEES=/donnees
ARG VERSION=locale
ENV VERSION=$VERSION
LABEL org.opencontainers.image.version=$VERSION
USER 10001
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s CMD ["python", "-c", "import urllib.request as r; r.urlopen('http://localhost:8000/sante', timeout=2)"]
# %(U)s est le chemin sans ce qui suit le « ? » : le jeton du calendrier n'entre pas dans le journal
CMD ["python", "-m", "gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "--worker-tmp-dir", "/dev/shm", "--access-logfile", "-", "--access-logformat", "%(m)s %(U)s %(s)s", "tournee.application:creer_application()"]
