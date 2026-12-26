"""Pour écrire du code, sur son ordinateur seulement. En service, c'est gunicorn (voir Dockerfile)."""
from tournee.application import creer_application

creer_application().run(host="127.0.0.1", port=8000)
