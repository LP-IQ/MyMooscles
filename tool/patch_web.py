"""Ajusta a pasta web/ gerada pelo `flutter create` para virar um app de Tela de Início
no iPhone (PWA): nome, cores, modo tela cheia e textos em português."""
import json
import re
from pathlib import Path

NAME = "MyMooscles"
COLOR = "#C2185B"
DESC = "Treino, peso, medidas e metas de dieta. Dados salvos só no seu aparelho."

html_path = Path("web/index.html")
html = html_path.read_text(encoding="utf-8")
html = re.sub(r"<title>.*?</title>", f"<title>{NAME}</title>", html, flags=re.S)
html = re.sub(r'(<meta name="description" content=")[^"]*(")', rf"\g<1>{DESC}\g<2>", html)
html = re.sub(r'(<meta name="apple-mobile-web-app-title" content=")[^"]*(")', rf"\g<1>{NAME}\g<2>", html)
html = html.replace('<html>', '<html lang="pt-BR">', 1)
extra = (
    f'  <meta name="theme-color" content="{COLOR}">\n'
    '  <meta name="mobile-web-app-capable" content="yes">\n'
)
if 'name="theme-color"' not in html:
    html = html.replace("</head>", extra + "</head>", 1)
html_path.write_text(html, encoding="utf-8")

man_path = Path("web/manifest.json")
man = json.loads(man_path.read_text(encoding="utf-8"))
man.update({
    "name": NAME,
    "short_name": NAME,
    "description": DESC,
    "background_color": COLOR,
    "theme_color": COLOR,
    "display": "standalone",
    "orientation": "portrait-primary",
    "lang": "pt-BR",
})
man_path.write_text(json.dumps(man, ensure_ascii=False, indent=2), encoding="utf-8")
print(html)
print(json.dumps(man, ensure_ascii=False, indent=2))
