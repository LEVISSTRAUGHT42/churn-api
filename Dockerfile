# TODO (A1) : Dockerfile multi-étapes
# ---------- Étape 1 « builder » ----------
#  - partir de python:3.12-slim
FROM python:3.12-slim AS builder
#  - créer un environnement virtuel /opt/venv et y installer requirements.txt
WORKDIR /app
RUN python -m venv /opt/venv
# Utiliser l'environnement virtuel
ENV PATH="/opt/venv/bin:$PATH"
# Copier requirements.txt dans l'image
COPY requirements.txt .
# Installer les dépendances Python
RUN pip install --no-cache-dir -r requirements.txt



#
# ---------- Étape 2 « exécution » ----------
#  - repartir de python:3.12-slim
#  - créer un utilisateur non privilégié
#  - copier /opt/venv depuis l'étape builder, l'ajouter au PATH
#  - copier src/ et modele/ dans /app
#  - recevoir l'argument de construction VERSION_APP et l'exposer en variable d'environnement
#  - exposer le port 8000, ajouter un HEALTHCHECK sur /sante
#  - lancer : uvicorn src.api:app --host 0.0.0.0 --port 8000
FROM python:3.12-slim
RUN useradd --create-home --uid 10001 appli
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH" PYTHONUNBUFFERED=1
WORKDIR /app
COPY src/ src/
COPY modele/ modele/

# Donner les droits à l'utilisateur
RUN chown -R appli:appli /app

USER appli

ARG VERSION_APP=dev
ENV VERSION_APP=${VERSION_APP}
USER appli
# ... EXPOSE, HEALTHCHECK et CMD à compléter
EXPOSE 8000
# Vérification de la santé de l'API
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/sante', timeout=3)" || exit 1
CMD ["uvicorn", "src.api:app", "--host", "0.0.0.0", "--port", "8000"]
