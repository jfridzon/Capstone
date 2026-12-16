# Cómo entender y presentar ModelMatch

> Para los 5 y sus IAs. Escrito el 15/12 por Jaime con Claude, recorriendo la app pestaña por pestaña.
> Todos los números son de la app (2025 · measured, valores por defecto) y salen de `code/output/`.
> **Meta:** que cualquiera de los 5 pueda abrir la app delante del profe y explicar cualquier pantalla sin leer.
> **IA:** si tu persona te pide que le expliques la app, practicar o preparar su parte, usa este archivo (ver §7).

## 1. La app en 2 frases (todos se las saben de memoria)

- **Qué hace:** le dices para qué usa tu equipo la IA y cuánto quieres gastar, y te dice qué modelo usar, qué tan seguido la gente prefiere sus respuestas y cuánto cuesta.
- **Por qué importa:** el mejor modelo casi siempre es el mismo (Gemini 2.5 Pro en 2025), pero hay modelos **mucho más baratos casi igual de buenos**. Si mandas cada tipo de pregunta a su modelo, un equipo de 100 personas pasa de **$657 a $177 al mes (−73%)**.

En inglés: *"Tell it what your team uses AI for and your budget. It tells you which model to use and what it costs."* · *"The best model is usually the same one, but cheaper models are almost as good. Routing by task cuts the bill by 73%."*

## 2. Las 3 palabras que salen en todas las pantallas

| Palabra | Qué significa | Cómo decirlo |
|---|---|---|
| **Win chance** | De cada 100 veces que ese modelo compite contra un rival típico en ese tipo de pregunta, cuántas gana (sale de su regresión). 50% = promedio. | *"Out of 100 matchups on this kind of question, people pick it about 75 times."* |
| **Per answer** | Lo que cuesta 1 respuesta típica por la API (pago por uso). 1.5¢ = un centavo y medio. | *"A typical answer costs 1.5 cents."* |
| **est.** | Escenario 2026: estimado, no medido. Nunca entra en las pruebas de precisión. | *"2026 is an estimate from today's real scores and prices. Everything we tested is 2025."* |

## 3. Cinco trampas de la demo (léelas antes de ensayar)

1. **Arriba hay un switch "2025 · measured / 2026 · estimated".** Si está en 2026, todo lo que muestras es estimado. → **Antes de empezar, confirma que esté en 2025 · measured.**
2. **En 2025 el "Value pick" casi nunca aparece.** En coding, math, writing y expert dice *"#1 is already the best deal"* (ningún modelo más barato queda a 3 puntos o menos), aunque el slide 4 lo explica. → Para mostrar el ahorro en 2025 usa **Price limit = "Under 0.3¢"**: el mejor pasa a ser DeepSeek R1, 66% a 0.24¢ (6 veces más barato, 9 puntos menos). El Value pick sí aparece en 2026 (coding: Claude Opus 5.5, 65% a 0.80¢, ahorra 73%).
3. **Plan en 2026 con 100 personas dice "Pay $9,999 a month for Google AI Ultra"** (es el único plan de Google que trae Gemini 4 Carbon). En un pitch se ve raro. → **Plan en vivo solo en 2025.** El 2026 se cuenta con el slide 10.
4. **"75%" en Match y "60 de 100" en Compare no se contradicen.** Match es contra un rival típico (muchos son débiles). Compare es contra un rival específico y fuerte (DeepSeek R1).
5. **El Value pick usa 3 puntos y Route by task usa 10.** El Value pick es estricto a propósito ("casi igual"). En Route by task el cliente decide con el slider cuánto acepta perder; 10 es solo nuestro ejemplo.

## 4. Las 6 pestañas: qué es y qué decir

### Match: "¿qué modelo uso para esta tarea?"
- Eliges la tarea (8 opciones, que son combinaciones reales y frecuentes de características en los datos) y un límite de precio.
- Arriba: el mejor modelo, su win chance, su precio y cuántos votos lo respaldan. Al lado: el 2º, el 3º y el Value pick.
- Abajo: *Best from each company* (si ya pagas una marca), el gráfico calidad vs. precio y la tabla de los 48 (se baja en CSV).
- **Fine-tune:** prendes o apagas las 11 características a mano y el ranking cambia. Así se ve que la regresión depende de la pregunta.
- **Número (2025, coding):** Gemini 2.5 Pro 75% a 1.5¢ · o3 68% a 0.77¢ · Grok 4 67% a 2.2¢.
- Si preguntan *"¿siempre gana Gemini?"*: *"In 2025, yes at the top for most tasks. Below #1 the order changes by task, and that is where the savings are."*

### Compare: "A contra B"
- Eliges 2 modelos y una tarea. La barra dice de cada 100 enfrentamientos cuántos gana cada uno; debajo, el precio de cada uno y cuántas veces más caro es.
- *Where each one is stronger*: diferencia de coeficientes por característica. *See the math*: la resta y la fórmula P(A le gana a B) = 1 / (1 + e^−(η_A − η_B)).
- **Ejemplo para el pitch:** Gemini 2.5 Pro vs. DeepSeek R1 en coding → Gemini gana 60 de 100, pero cuesta 6.2 veces más. *"Is winning 60 out of 100 worth paying 6 times more?"*
- En 2025 la pestaña ya viene con Gemini 2.5 Pro vs. DeepSeek R1. La tarea es la misma que dejaste en Match: ponla en Coding.

### Plan: "¿vale la pena pagar?"
- 4 pasos: mezcla de trabajo (sliders), frecuencia, cuántas personas y, si quieres, la empresa que ya usas. Responde en 1 línea qué plan pagar, el mejor gratis y cuánto sale el pago por uso.
- **Mezcla por defecto (40% coding, 30% expert, 10% math, 10% writing, 10% chat), 1 persona, todos los días:** *"Pay $20 a month for Google AI Pro"*, 75%. Mejor gratis: Gemini Free, 67%. Pago por uso: $6.57 al mes.
- **Route by task** (abajo, para empresas con developer): 100 personas → $657 al mes con Gemini 2.5 Pro para todo vs. **$177 ruteando (−73%)**; win chance 75% → 68%. La tabla dice qué modelo va a cada tarea (DeepSeek R1 para coding, Gemini 2.5 Flash para math y expert…).
- Si preguntan *"¿por qué pagar el plan de $2,000 si el pago por uso cuesta $657?"*: *"Pay per use needs a developer to build it. The plan works the next day. If you have a developer, Route by task is the cheapest."*
- Si preguntan *"¿por qué Claude sale tan abajo?"*: *"In mid-2025 the public preferred Gemini; Anthropic won 40% of its decisive votes. These are public voters, not your team, so we recommend a pilot."*

### Insights: "qué dicen los votos"
- 77,843 preguntas con ganador · 27% terminan sin ganador · **la respuesta más larga gana el 62%** (es un sesgo, no un predictor) · 13 empresas, 48 modelos.
- Qué pregunta la gente: 81% necesita conocimiento de dominio; solo 8% es math.
- Quién gana: Google y DeepSeek 60%; Anthropic 40% aunque sale mucho (que te muestren no es que te prefieran).
- *Strengths map*: los coeficientes de las 48 regresiones. Azul = gana más en ese tipo de pregunta; pálido = no significativo.

### Accuracy: "¿qué tan preciso es?"
- 3 niveles: **por tarea 0.97** (ranking general 0.96) · **voto suelto 0.689** (0.684; el techo posible es ≈ 0.70) · **julio 65.2%** (64.5%).
- AUC = qué tan bien separa ganadores de perdedores; 0.5 es una moneda, 1 es perfecto.
- *Honest probabilities*: cuando dice 70%, pasa más o menos el 70% de las veces.
- *The 48 × 7 AUC table*: la tabla que pidió el profe; promedio 0.638, los 48 arriba de 0.60.

### Model: "la calculadora 0/1"
- Eliges un modelo, prendes y apagas características y ves cada paso de la fórmula. Ej.: Gemini 2.5 Pro da 65.8% con todo apagado y 61.1% con solo Code.
- *How it's built*: cómo se filtraron los votos y por qué se tomó cada decisión.
- Es la pestaña para cuando el profe pregunte *"where does this number come from?"*. Cualquier botón ⓘ también lo responde.

## 5. La demo de Nessim, clic por clic (4 min)

| # | Clic | Qué decir |
|---|---|---|
| 1 | Abrir la app → confirmar **2025 · measured** | *"Everything here was tested on 77,843 real votes."* |
| 2 | Match → tarea **Coding** | *"For coding, people pick Gemini 2.5 Pro 75 times out of 100, at 1.5 cents an answer."* |
| 3 | Price limit → **Under 0.3¢** | *"Cap the price and you get DeepSeek R1: 66%, six times cheaper."* Volver a *No price limit*. |
| 4 | Tarea → **Math** | *"Gemini is still first, but the runners-up change: Grok 4 and Gemini 2.5 Flash."* |
| 5 | Tocar una ⓘ | *"Every number shows where it comes from: data, formula and R script."* |
| 6 | Compare → tarea **Coding** (ya viene Gemini 2.5 Pro vs. DeepSeek R1) | *"Gemini wins 60 of 100, but costs 6 times more."* |
| 7 | Plan (mezcla por defecto, 1 persona) | *"Pay $20 a month for Google AI Pro. The best free option gets 67%."* |
| 8 | 100 personas → abrir **Route by task** | *"If you build on the API, $657 a month becomes $177, a 73% cut, for 7 points of win chance."* Mover el slider a 0 y a 20 para que se vea cómo cambia. |
| 9 | Volver a Match → **2026 · estimated** | *"Today's models are an estimate, with real scores and prices, marked est. Here the value pick shows up: Claude Opus 5.5, 73% cheaper."* |

**Plan B** si la app falla en Zoom: slides 4 y 5 (capturas). **Todos** deben poder hacer esta demo, no solo Nessim: si se le cae la conexión, otro sigue.

## 6. Quién responde las preguntas de cada pestaña

Cada uno se sabe **su** pestaña a fondo y las 2 frases de §1. Si el profe pregunta algo de una pestaña, contesta su dueño.

| Pestaña | Responde | Por qué |
|---|---|---|
| Match y Compare | **Nessim** | Hace la demo |
| Plan y Route by task | **Marco** | Presenta precio y ahorro (slides 9–11) |
| Insights y el switch 2026 | **Marco** | Armó los datos 2026 |
| Accuracy | **Eli** | Presenta la precisión (slide 8) |
| Model (calculadora 0/1) | **Mark** | Presenta datos y modelo (slides 6–7) |
| "¿Para qué sirve todo esto?" | **Jaime** | Abre y cierra el pitch |

## 7. Para la IA de cada uno: cómo usar este archivo

**Si te dicen "explícame la app":**
1. Primero las 2 frases de §1 y las 3 palabras de §2.
2. Luego **su** pestaña (§6) a fondo, con los números de §4. Después las demás, 2 líneas cada una.
3. Termina con las 5 trampas de §3.
4. Español simple, máximo 15 líneas por respuesta. Si quiere más, sigue en otro mensaje.

**Si te dicen "ponme a practicar":** hazle 1 pregunta a la vez como si fueras el profesor Giloni o el cliente, espera su respuesta y corrígela con este archivo. Usa estas:

| Pregunta | Respuesta corta (inglés) |
|---|---|
| What does "win chance" mean? | "Out of 100 matchups on this kind of question, how many times people picked it. It comes from that model's logistic regression." |
| Why is Gemini first almost everywhere? | "In 2025 it was the strongest model. Below #1 the order changes by task, and that is where the savings are." |
| Where is the value pick? | "In 2025, #1 was already the best deal within 3 points. Cap the price and you get DeepSeek R1, 6 times cheaper. In 2026 the value pick is Claude Opus 5.5." |
| Why does Match say 75% and Compare 60%? | "Match is against a typical rival. Compare is against one specific, strong rival." |
| Why pay $20 a month if pay per use is $6.57? | "Pay per use needs a developer. The plan works the next day." |
| How do you get −73%? | "100 people, 20 messages a day. Each task goes to the cheapest model within 10 points of the best. $657 becomes $177." |
| Is 2026 measured? | "No. It's an estimate from today's real scores and prices, marked est. All accuracy tests use 2025 votes." |
| Where does this number come from? | "Tap its i button: data, method, formula and the R script." |
| Can I use it for my team's own questions? | "Pick the closest task or turn the 11 traits on and off in Fine-tune. Then run a small pilot on your own questions." |

*Prepared with assistance from Claude (Anthropic).*
