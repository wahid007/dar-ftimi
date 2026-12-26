# 1. Vérifier
FROM python:3.14-slim AS essais
WORKDIR /app
COPY requirements.txt ./
RUN pip install --root-user-action=ignore -r requirements.txt ruff
COPY . .
RUN ruff check . && python -m unittest

# 2. Livrer
FROM python:3.14-slim
WORKDIR /app
COPY requirements.txt ./
RUN pip install --root-user-action=ignore -r requirements.txt && install -d -o 10001 /donnees
COPY --from=essais /app/tournee ./tournee
ENV DONNEES=/donnees PYTHONUNBUFFERED=1
ARG VERSION=locale
ENV VERSION=$VERSION
LABEL org.opencontainers.image.version=$VERSION
USER 10001
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s CMD ["python", "-c", "import urllib.request as r; r.urlopen('http://localhost:8000/pret', timeout=2)"]
CMD ["python", "-m", "gunicorn", "--bind", "0.0.0.0:8000", "--worker-tmp-dir", "/dev/shm", "tournee.application:creer_application()"]
