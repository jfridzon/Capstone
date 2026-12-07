# Cómo trabajar en el repo (actualizado 7/12/2026)

**Todo entra a `main` por pull request.** Desde el 7 de diciembre (otra vez como antes del 6/12):

- Nadie hace commit directo a `main`: se trabaja en una rama y se abre un pull request.
- Un PR que **solo agrega archivos nuevos** (no modifica, borra ni renombra nada existente, y no toca `.github/`) lo fusiona solo el bot `.github/workflows/auto-merge.yml`.
- Cualquier otro PR necesita la aprobación de **Jaime, Mark o Nessim** (`.github/CODEOWNERS`). Nadie aprueba su propio PR: Mark aprueba los de Nessim y Nessim los de Mark.
- `main` además prohíbe borrar la rama y `force push`.

Antes de subir, trae lo último de `main`. El mensaje del commit dice quién y qué: `Marco: apéndice final (clase 2)`.

Qué hace cada uno y cómo reportarlo: `AGENTS.md` y `plan/`.
