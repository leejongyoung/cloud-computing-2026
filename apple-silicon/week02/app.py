from flask import Flask

app = Flask(__name__)


@app.get("/")
def hello():
    return "Hello from PaaS on Heroku!"
