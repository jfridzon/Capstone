# Cómo trabajar en el repo (actualizado 6/12/2026)

**Nadie tiene que aprobar nada.** Desde el 6 de diciembre:

- Se puede hacer **commit directo a `main`**.
- Si tu herramienta abre un pull request, el bot `.github/workflows/auto-merge.yml` lo fusiona solo en segundos, sin revisión. Si hay un conflicto, deja un comentario con qué hacer.
- `main` solo prohíbe dos cosas: borrar la rama y `force push`. Así no se puede perder trabajo de otro.
- Ya no hay `CODEOWNERS`.

Antes de subir, trae lo último de `main`. El mensaje del commit dice quién y qué: `Marco: apéndice final (clase 2)`.

Qué hace cada uno y cómo reportarlo: `AGENTS.md` y `plan/`.
