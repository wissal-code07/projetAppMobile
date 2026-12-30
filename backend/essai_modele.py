import sys
from app.services.classifier import analyser_image

with open(sys.argv[1], "rb") as f:
    print(analyser_image(f.read()))