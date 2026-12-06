/* ModelMatch — app logic.
   Every number comes from data.js, written by code/07_export_app.R. The only math done here is the
   formula R uses:  eta = b0 + sum(b_k * x_k),  win chance = 1 / (1 + e^-eta),
   P(A beats B) = 1 / (1 + e^-(eta_A - eta_B)),  95% range = plogis(eta +/- 1.96 * sqrt(x'Vx)). */
(() => {
  const D = window.ARENA;
  const $ = (s, el = document) => el.querySelector(s);
  const P = D.predictors;
  const LABEL = {
    is_code: "Code", math: "Math", creative_writing: "Creative writing", instruction_following: "Instructions",
    complexity: "Complex", creativity: "Creativity", domain_knowledge: "Domain knowledge", problem_solving: "Problem solving",
    real_world: "Real-world", specificity: "Specific", technical_accuracy: "Technical accuracy",
  };
  const GH = "https://github.com/jfridzon/Capstone/blob/main/";
  const plogis = (x) => 1 / (1 + Math.exp(-x));
  const pct = (x, d = 0) => (100 * x).toFixed(d) + "%";
  const pts = (x) => Math.round(100 * x);
  const f3 = (x) => Number(x).toFixed(3);
  const int = (x) => Math.round(x).toLocaleString("en-US");
  const money = (x) => (x == null ? "—" : x < 10 ? "$" + x.toFixed(2) : "$" + x.toFixed(1));
  const bigMoney = (x) => (x >= 1e6 ? "$" + (x / 1e6).toFixed(1) + "M" : x >= 1e4 ? "$" + Math.round(x / 1e3) + "k" : "$" + int(x));
  const esc = (s) => String(s ?? "").replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
  const byId = Object.fromEntries(D.models.map((m) => [m.id, m]));
  const key = (bits) => bits.join("");

  // ---------- tasks = real, frequent question profiles in the data (count = exact matches) ----------
  const T = (traits) => P.map((p) => (traits.includes(p) ? 1 : 0));
  const ALLT = ["complexity", "creativity", "domain_knowledge", "problem_solving", "real_world", "specificity", "technical_accuracy"];
  const TASKS = [
    { k: "coding", name: "Coding", bits: T(["is_code", ...ALLT]) },
    { k: "codespec", name: "Coding to a spec", bits: T(["is_code", "instruction_following", ...ALLT]) },
    { k: "math", name: "Math", bits: D.presets.find((x) => x.feature === "math").bits },
    { k: "writing", name: "Creative writing", bits: D.presets.find((x) => x.feature === "creative_writing").bits },
    { k: "expert", name: "Expert analysis", bits: T(ALLT) },
    { k: "advice", name: "Everyday advice", bits: T(["creativity", "domain_knowledge", "problem_solving", "real_world", "specificity"]) },
    { k: "factual", name: "Factual question", bits: T(["domain_knowledge", "technical_accuracy"]) },
    { k: "simple", name: "Simple chat", bits: T([]) },
  ];
  TASKS.forEach((t) => { const c = D.commonProfiles.find((x) => key(x.bits) === key(t.bits)); t.n = c ? c.n : null; });
  const taskOf = (bits) => TASKS.find((t) => key(t.bits) === key(bits));
  const BUDGETS = [[Infinity, "Any budget"], [10, "Under $10"], [3, "Under $3"], [1, "Under $1"], [0.5, "Under $0.50"]];
  const VOLUMES = [10000, 50000, 100000, 500000, 1000000];

  // ---------- the model ----------
  function score(m, bits) {
    const x = [1, ...bits];
    const eta = x.reduce((s, xi, i) => s + xi * m.beta[i], 0);
    let v = 0;
    for (let i = 0; i < 12; i++) if (x[i]) for (let j = 0; j < 12; j++) v += x[i] * x[j] * m.vcov[i][j];
    const se = Math.sqrt(Math.max(v, 0));
    return { m, eta, p: plogis(eta), lo: plogis(eta - 1.96 * se), hi: plogis(eta + 1.96 * se) };
  }
  const rank = (bits) => D.models.map((m) => score(m, bits)).sort((a, b) => b.p - a.p);

  // ---------- state ----------
  const S = {
    bits: [...TASKS[0].bits], budget: Infinity, drawer: false, activeOnly: true, pricedOnly: true,
    a: "gemini-2.5-pro", b: "deepseek-r1-0528", focus: null, auc: "match", modelSeg: "calc", heatAll: false,
    volume: 100000, tol: 10, mix: { coding: 30, writing: 10, math: 10, expert: 15, advice: 15, factual: 10, simple: 10 },
  };
  if (!byId[S.a]) S.a = D.models[0].id;
  if (!byId[S.b]) S.b = D.models[1].id;
  const eligible = (m, priced = S.pricedOnly) => !(S.activeOnly && m.julyVotes < 100) && !(priced && m.cost1000 == null);
  const inBudget = (m) => m.cost1000 == null || m.cost1000 <= S.budget;

  // ---------- icons ----------
  const ic = (d) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${d}</svg>`;
  const I = {
    match: ic('<circle cx="9" cy="12" r="6"/><circle cx="15" cy="12" r="6"/>'),
    compare: ic('<path d="M4 8h13l-3.5-3.5M20 16H7l3.5 3.5"/>'),
    plan: ic('<rect x="3" y="6" width="18" height="13" rx="3"/><path d="M3 10h18M7 15h4"/>'),
    insights: ic('<path d="M12 3v9l6.5 6.5"/><circle cx="12" cy="12" r="9"/>'),
    accuracy: ic('<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="1.2" fill="currentColor"/>'),
    model: ic('<path d="M5 19c3 0 3.5-14 7-14M8 12h6M15 9l4 6M19 9l-4 6"/>'),
    tune: ic('<path d="M4 7h10M18 7h2M4 17h4M12 17h8"/><circle cx="16" cy="7" r="2"/><circle cx="10" cy="17" r="2"/>'),
    swap: ic('<path d="M7 4 3 8l4 4M3 8h14M17 20l4-4-4-4M21 16H7"/>'),
    down: ic('<path d="M12 4v12M6 11l6 6 6-6M5 20h14"/>'),
    chev: ic('<path d="m6 9 6 6 6-6"/>'),
    spark: ic('<path d="M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.5 2.5M15.5 15.5 18 18M6 18l2.5-2.5M15.5 8.5 18 6"/>'),
    check: ic('<path d="m5 12.5 4.5 4.5L19 7"/>'),
    trophy: ic('<path d="M8 4h8v5a4 4 0 0 1-8 0V4zM8 6H4.5a3 3 0 0 0 3.5 4M16 6h3.5a3 3 0 0 1-3.5 4M12 13v4M8.5 20h7"/>'),
    clock: ic('<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>'),
    users: ic('<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0M16 4.5a3.5 3.5 0 0 1 0 7M18 14a6 6 0 0 1 3.5 6"/>'),
    ruler: ic('<path d="M3 17 17 3l4 4L7 21zM7 13l2 2M10 10l2 2M13 7l2 2"/>'),
    grid: ic('<rect x="3" y="3" width="7" height="7" rx="2"/><rect x="14" y="3" width="7" height="7" rx="2"/><rect x="3" y="14" width="7" height="7" rx="2"/><rect x="14" y="14" width="7" height="7" rx="2"/>'),
  };
  const ROUTES = [["match", "Match"], ["compare", "Compare"], ["plan", "Plan"], ["insights", "Insights"], ["accuracy", "Accuracy"], ["model", "Model"]];
  const OLD = { finder: "match", versus: "compare", calc: "model", evidence: "accuracy", method: "model" };

  // ---------- small UI helpers ----------
  const more = (title, body, open = false) => `<details class="more" ${open ? "open" : ""}><summary>${title}</summary><div class="body">${body}</div></details>`;
  const expander = (title, sub, body) => `<details class="card-x glass"><summary><div><h2>${title}</h2>${sub ? `<div class="sub" style="margin:4px 0 0">${sub}</div>` : ""}</div><span class="chev">${I.chev}</span></summary><div class="body">${body}</div></details>`;
  const head = (h, p, right = "") => `<header class="head"><div><h1>${h}</h1>${p ? `<p>${p}</p>` : ""}</div>${right}</header>`;
  const taskSelect = (attr = "data-task") => {
    const t = taskOf(S.bits);
    return `<select ${attr} aria-label="Task">${TASKS.map((x) => `<option value="${x.k}" ${t && t.k === x.k ? "selected" : ""}>${x.name}</option>`).join("")}${t ? "" : '<option value="custom" selected>Custom mix of traits</option>'}</select>`;
  };
  const traitTags = (bits) => `<div class="tags">${P.filter((_, i) => bits[i]).map((p) => `<span class="tag">${LABEL[p]}</span>`).join("") || '<span class="tag">No special traits</span>'}</div>`;
  const taskName = () => (taskOf(S.bits) ? taskOf(S.bits).name.toLowerCase() : "this mix of traits");
  const strengths = (m, bits) => P.map((p, i) => ({ p, b: m.beta[i + 1], on: bits[i] })).filter((t) => t.on && t.b > 0).sort((a, b) => b.b - a.b).slice(0, 2);

  // ---------- charts ----------
  function hbars(rows, { max = 1, fmt = pct, color = "var(--s1)", labelW = 150 } = {}) {
    return `<div class="hb" style="--lw:${labelW}px">${rows.map((r) => `<div class="r" data-tip="${esc(r.tip || `<b>${r.label}</b>: ${fmt(r.value)}`)}"><span class="lab">${r.label}</span><span class="t"><i style="width:${(100 * r.value) / max}%;background:${r.color || color}"></i>${r.mark != null ? `<em style="left:${(100 * r.mark) / max}%"></em>` : ""}</span><b>${fmt(r.value)}</b></div>`).join("")}</div>`;
  }
  function vbars(series, labels, { y0 = 0, y1 = 1, fmt = pct, ticks = 4, H = 240, W = 480 } = {}) {
    const L = 44, B = 30, T = 12, R = 6;
    const sy = (v) => T + (1 - (v - y0) / (y1 - y0)) * (H - T - B);
    const gw = (W - L - R) / labels.length, bw = Math.min(34, (gw - 14) / series.length);
    let g = "";
    for (let i = 0; i <= ticks; i++) { const v = y0 + (i * (y1 - y0)) / ticks; g += `<line class="${i ? "ax" : "ax-base"}" x1="${L}" x2="${W - R}" y1="${sy(v)}" y2="${sy(v)}"/><text class="tick" x="${L - 8}" y="${sy(v) + 4}" text-anchor="end">${fmt(v)}</text>`; }
    labels.forEach((lab, i) => {
      const cx = L + gw * i + gw / 2, x0 = cx - (bw * series.length) / 2;
      series.forEach((s, j) => {
        const v = s.values[i], top = sy(Math.min(Math.max(v, y0), y1)), h = Math.max(0, sy(y0) - top);
        g += `<path d="M${x0 + j * bw + 1},${sy(y0)} V${top + 4} a4,4 0 0 1 4,-4 h${bw - 10} a4,4 0 0 1 4,4 V${sy(y0)} Z" fill="${s.color}" data-tip="<b>${esc(s.name)}</b> · ${esc(lab)}<br>${fmt(v)}"/>`;
        if (h < 0) g += "";
      });
      g += `<text class="tick" x="${cx}" y="${H - 9}" text-anchor="middle">${esc(lab)}</text>`;
    });
    const legend = series.length > 1 ? `<div class="legend">${series.map((s) => `<span><i style="background:${s.color}"></i>${s.name}</span>`).join("")}</div>` : "";
    return `<svg viewBox="0 0 ${W} ${H}" width="100%" role="img">${g}</svg>${legend}`;
  }
  function stacked(parts, { h = 44, labels = true } = {}) {
    const tot = parts.reduce((s, p) => s + p.value, 0);
    return `<div class="stack" style="height:${h}px">${parts.map((p) => `<i style="flex-grow:${p.value};background:${p.color}" data-tip="<b>${esc(p.name)}</b>: ${pct(p.value / tot, 1)}${p.n ? ` (${int(p.n)})` : ""}">${labels && p.value / tot > 0.08 ? pct(p.value / tot) : ""}</i>`).join("")}</div>`;
  }
  const divColor = (t) => (t >= 0 ? `color-mix(in oklab, var(--div-pos) ${Math.round(100 * Math.min(1, t))}%, var(--div-mid))` : `color-mix(in oklab, var(--div-neg) ${Math.round(100 * Math.min(1, -t))}%, var(--div-mid))`);
  const seqColor = (t) => `color-mix(in oklab, var(--s1) ${Math.round(100 * Math.max(0, Math.min(1, t)) * 0.85)}%, transparent)`;

  function scatter(rows, hot) {
    const ptsAll = rows.filter((r) => r.m.cost1000 != null);
    if (ptsAll.length < 2) return '<p class="sub">Not enough priced models with these filters.</p>';
    const W = 760, H = 380, L = 60, R = 16, T = 16, B = 40;
    const lx = (c) => Math.log10(c);
    const xs = ptsAll.map((r) => lx(r.m.cost1000)), ys = ptsAll.map((r) => r.p);
    const x0 = Math.floor(Math.min(...xs) * 2) / 2, x1 = Math.ceil(Math.max(...xs) * 2) / 2;
    const y0 = Math.max(0, Math.floor(Math.min(...ys) * 20) / 20), y1 = Math.min(1, Math.ceil(Math.max(...ys) * 20) / 20);
    const sx = (v) => L + ((v - x0) / (x1 - x0)) * (W - L - R), sy = (v) => T + (1 - (v - y0) / (y1 - y0)) * (H - T - B);
    const sorted = [...ptsAll].sort((a, b) => a.m.cost1000 - b.m.cost1000);
    const front = []; let best = -1;
    for (const r of sorted) if (r.p > best) { front.push(r); best = r.p; }
    const frontIds = new Set(front.map((r) => r.m.id));
    const medX = [...xs].sort((a, b) => a - b)[Math.floor(xs.length / 2)], medY = [...ys].sort((a, b) => a - b)[Math.floor(ys.length / 2)];
    let g = `<rect x="${L}" y="${T}" width="${sx(medX) - L}" height="${sy(medY) - T}" rx="10" fill="var(--good)" opacity=".08"/><text x="${L + 10}" y="${T + 20}" font-size="12.5" font-weight="700" fill="var(--good-ink)">Sweet spot: better and cheaper</text>`;
    for (let v = Math.ceil(x0); v <= x1; v++) g += `<line class="ax" x1="${sx(v)}" x2="${sx(v)}" y1="${T}" y2="${H - B}"/><text class="tick" x="${sx(v)}" y="${H - B + 18}" text-anchor="middle">$${v >= 0 ? Math.pow(10, v) : Math.pow(10, v).toFixed(-v)}</text>`;
    for (let v = y0; v <= y1 + 1e-9; v += 0.05) g += `<line class="${Math.abs(v - y0) < 1e-9 ? "ax-base" : "ax"}" x1="${L}" x2="${W - R}" y1="${sy(v)}" y2="${sy(v)}"/><text class="tick" x="${L - 8}" y="${sy(v) + 4}" text-anchor="end">${Math.round(v * 100)}%</text>`;
    g += `<polyline points="${front.map((r) => `${sx(lx(r.m.cost1000))},${sy(r.p)}`).join(" ")}" fill="none" stroke="var(--accent)" stroke-width="2" stroke-dasharray="5 5" opacity=".55"/>`;
    const labels = [];
    for (const r of ptsAll) {
      const X = sx(lx(r.m.cost1000)), Y = sy(r.p), h = hot[r.m.id];
      const fill = h === "value" ? "var(--good)" : h ? "var(--accent)" : frontIds.has(r.m.id) ? "var(--s1)" : "var(--neutral)";
      g += `<circle cx="${X}" cy="${Y}" r="${h ? 8 : 5.5}" fill="${fill}" stroke="var(--glass-2)" stroke-width="2" opacity="${h || frontIds.has(r.m.id) ? 1 : 0.75}"/>`;
      g += `<circle class="hit" cx="${X}" cy="${Y}" r="14" data-tip="<b>${esc(r.m.name)}</b><br>Win chance ${pct(r.p)} · ${money(r.m.cost1000)} per 1,000 answers"/>`;
      if (h) labels.push({ X, Y, text: (h === "value" ? "Value: " : "") + r.m.name, h });
    }
    labels.sort((a, b) => a.Y - b.Y);
    for (let i = 1; i < labels.length; i++) if (labels[i].Y - labels[i - 1].Y < 16) labels[i].Y = labels[i - 1].Y + 16;
    for (const l of labels) {
      const right = l.X > W * 0.6;
      g += `<text class="dlabel" x="${right ? l.X - 13 : l.X + 13}" y="${l.Y + 4}" text-anchor="${right ? "end" : "start"}" ${l.h === "value" ? 'fill="var(--good-ink)"' : ""}>${esc(l.text)}</text>`;
    }
    g += `<text class="tick" x="${(L + W - R) / 2}" y="${H - 4}" text-anchor="middle">Cost per 1,000 answers (log scale) →</text>`;
    g += `<text class="tick" transform="translate(12 ${(T + H - B) / 2}) rotate(-90)" text-anchor="middle">Win chance →</text>`;
    return `<svg viewBox="0 0 ${W} ${H}" width="100%" role="img" aria-label="Win chance against cost">${g}</svg>
      <div class="legend"><span><i style="background:var(--accent)"></i>Top 3</span><span><i style="background:var(--good)"></i>Value pick</span><span><i style="background:var(--s1)"></i>Best for its price (dashed line)</span><span><i style="background:var(--neutral)"></i>Others</span></div>`;
  }

  // ---------- MATCH ----------
  function viewMatch() {
    const all = rank(S.bits);
    const ok = all.filter((r) => eligible(r.m));
    const pool = ok.filter((r) => inBudget(r.m));
    const top = pool.slice(0, 3);
    const first = top[0];
    let value = null;
    if (first && first.m.cost1000 != null) {
      value = pool.filter((r) => r.m.cost1000 != null && r.m.cost1000 < first.m.cost1000 && r.p >= first.p - 0.03).sort((a, b) => a.m.cost1000 - b.m.cost1000)[0] || null;
    }
    const hot = {}; top.forEach((r) => (hot[r.m.id] = "top")); if (value) hot[value.m.id] = "value";
    const save = value ? 1 - value.m.cost1000 / first.m.cost1000 : 0;
    const why = first ? strengths(first.m, S.bits) : [];
    const controls = `
      <div class="controls glass">
        <label class="ctl"><span class="label">What is it for?</span>${taskSelect()}</label>
        <label class="ctl narrow"><span class="label">Budget per 1,000 answers</span><select data-budget>${BUDGETS.map(([v, l]) => `<option value="${v}" ${v === S.budget ? "selected" : ""}>${l}</option>`).join("")}</select></label>
        <button class="btn ${S.drawer ? "on" : ""}" data-drawer aria-expanded="${S.drawer}">${I.tune}Fine-tune</button>
        <div style="flex-basis:100%">${traitTags(S.bits)}</div>
      </div>
      ${S.drawer ? `<div class="drawer glass"><div class="label" style="margin-bottom:10px">Question traits · tap to turn on or off</div>
        <div class="pills">${P.map((p, i) => `<button class="pill ${S.bits[i] ? "on" : ""}" data-bit="${i}" aria-pressed="${!!S.bits[i]}">${LABEL[p]}</button>`).join("")}</div>
        <div class="drawer-grid" style="margin-top:10px">
          <label class="switch">Only models still in use<input type="checkbox" data-active ${S.activeOnly ? "checked" : ""}></label>
          <label class="switch">Only models with a public price<input type="checkbox" data-priced ${S.pricedOnly ? "checked" : ""}></label>
        </div></div>` : ""}`;
    if (!first) return head("Find your model.", "Ranked by 77,843 real human votes.") + controls + `<div class="card glass mt"><h2>No model fits.</h2><p class="sub">Raise the budget or turn off a filter.</p></div>`;
    return `
    ${head("Find your model.", "Ranked by 77,843 real human votes.")}
    ${controls}
    <div class="grid g-hero mt">
      <section class="hero glass">
        <span class="rank">${I.trophy.replace("<svg", '<svg width="14" height="14"')}Best match for ${esc(taskName())}</span>
        <div class="name">${esc(first.m.name)}</div>
        <div class="co">${esc(first.m.company || "")}${first.m.reasoning ? " · reasoning model" : ""}</div>
        <div class="nums">
          <div><div class="bignum">${pts(first.p)}<small>%</small></div><div class="cap">Win chance</div></div>
          <div><div class="midnum">${money(first.m.cost1000)}</div><div class="cap">per 1,000 answers</div></div>
          <div><div class="midnum">${int(first.m.votes)}</div><div class="cap">votes behind it</div></div>
        </div>
        <div class="ci" data-tip="95% range: ${pct(first.lo)} to ${pct(first.hi)}"><span style="left:${100 * first.lo}%;right:${100 - 100 * first.hi}%"></span><b style="left:calc(${100 * first.p}% - 2px)"></b></div>
        <div class="cap">95% range ${pct(first.lo)}–${pct(first.hi)}${why.length ? ` · Strongest on ${why.map((w) => LABEL[w.p].toLowerCase()).join(" and ")}` : ""}</div>
        ${more("What does “win chance” mean?", `<p>How often people preferred this model's answer over a typical rival's, on questions like yours. 50% = average. It comes from this model's own logistic regression on ${int(first.m.votes)} votes.</p><p class="tech">win chance = 1 / (1 + e^−(b0 + Σ b·x))</p>`)}
      </section>
      <div class="grid">
        <section class="card glass" style="padding:20px">
          <div class="label" style="margin:0 4px 10px">Runners-up</div>
          <div class="runners">${top.slice(1).map((r, i) => `<div class="runner"><span class="n">${i + 2}</span><div style="min-width:0"><b>${esc(r.m.name)}</b><span>${esc(r.m.company || "")} · ${money(r.m.cost1000)} / 1k</span></div><span class="v">${pct(r.p)}</span></div>`).join("") || '<p class="sub">No other model fits.</p>'}</div>
        </section>
        <section class="card glass value">
          ${value ? `<span class="badge">${I.spark.replace("<svg", '<svg width="16" height="16"')}Value pick</span>
            <div class="save">Save ${pct(save)}</div>
            <p><b>${esc(value.m.name)}</b> is within ${Math.max(1, Math.round(100 * (first.p - value.p)))} points of #1 for ${money(value.m.cost1000)} per 1,000 answers.</p>`
            : `<span class="badge">${I.check.replace("<svg", '<svg width="16" height="16"')}Best value</span><div class="save" style="font-size:34px">#1 is already the best deal</div><p>No cheaper model comes within 3 points.</p>`}
        </section>
      </div>
    </div>
    <section class="card glass mt">
      <div class="card-head"><div><h2>Quality vs. price</h2><div class="sub">Each dot is an AI model, for ${esc(taskName())}.</div></div></div>
      ${scatter(ok.filter((r) => inBudget(r.m)), hot)}
    </section>
    <div class="mt">${expander("All 48 models", "Full ranking for this task", `
      <div class="row-end"><button class="btn small" data-csv>${I.down}Download CSV</button></div>
      <div class="scroll"><table class="list"><thead><tr><th>#</th><th>Model</th><th>Win chance</th><th class="num">Cost / 1k</th><th class="num">Votes</th></tr></thead><tbody>
      ${all.map((r, i) => `<tr class="${eligible(r.m) && inBudget(r.m) ? "" : "dim"}"><td>${i + 1}</td><td>${esc(r.m.name)}<div class="sm">${esc(r.m.company || "")}</div></td><td><div style="display:flex;gap:10px;align-items:center"><div class="bar" style="flex:1"><i style="width:${100 * r.p}%"></i></div><b style="width:42px;text-align:right">${pct(r.p)}</b></div></td><td class="num">${money(r.m.cost1000)}</td><td class="num">${int(r.m.votes)}</td></tr>`).join("")}
      </tbody></table></div><p class="sub" style="margin-top:10px">Faded = filtered out (retired, no public price, or over budget).</p>`)}</div>`;
  }

  // ---------- COMPARE ----------
  function viewCompare() {
    const A = byId[S.a], B = byId[S.b];
    const sa = score(A, S.bits), sb = score(B, S.bits);
    const p = plogis(sa.eta - sb.eta);
    const opts = (sel) => [...D.models].sort((a, b) => a.name.localeCompare(b.name)).map((m) => `<option value="${m.id}" ${m.id === sel ? "selected" : ""}>${esc(m.name)}</option>`).join("");
    const win = p >= 0.5 ? A : B, wp = Math.max(p, 1 - p);
    const diffs = P.map((pp, i) => ({ k: pp, d: A.beta[i + 1] - B.beta[i + 1], on: S.bits[i] }));
    const base = A.beta[0] - B.beta[0];
    const maxAbs = Math.max(...diffs.map((x) => Math.abs(x.d)), Math.abs(base), 0.05);
    const row = (label, d, on) => `<div class="dv ${on ? "on" : ""}" data-tip="<b>${esc(label)}</b><br>${d >= 0 ? esc(A.name) : esc(B.name)} gains ${Math.abs(d).toFixed(2)} log-odds"><span class="lab">${on ? "● " : ""}${label}</span><span class="t"><i style="${d >= 0 ? `left:50%;width:${(50 * Math.abs(d)) / maxAbs}%;background:var(--s1)` : `right:50%;width:${(50 * Math.abs(d)) / maxAbs}%;background:var(--ink)`}"></i></span></div>`;
    const x = [1, ...S.bits];
    const lines = x.map((xi, i) => ({ name: i ? LABEL[P[i - 1]] : "Base strength", d: (A.beta[i] - B.beta[i]) * xi, on: xi })).filter((l) => l.on);
    const ratio = A.cost1000 && B.cost1000 ? A.cost1000 / B.cost1000 : null;
    return `
    ${head("Head to head.", "Who people prefer, and by how much.")}
    <section class="controls glass" style="display:block">
      <div class="vs-pick">
        <label class="ctl"><span class="label">Model A</span><select data-pick="a">${opts(S.a)}</select></label>
        <button class="vs-dot" data-swap aria-label="Swap A and B" title="Swap">VS</button>
        <label class="ctl"><span class="label">Model B</span><select data-pick="b">${opts(S.b)}</select></label>
      </div>
      <label class="ctl" style="margin-top:14px"><span class="label">Kind of question</span>${taskSelect()}</label>
    </section>
    <section class="card glass mt">
      <div class="vs-bar"><div class="a" style="flex-grow:${p}">${pct(p)}</div><div class="b" style="flex-grow:${1 - p}">${pct(1 - p)}</div></div>
      <div class="vs-names"><span>${esc(A.name)}</span><span>${esc(B.name)}</span></div>
      <p class="verdict"><b>${esc(win.name)}</b> wins <b>${pts(wp)} of 100</b> matchups on ${esc(taskName())}.${ratio && Math.abs(Math.log(ratio)) > 0.1 ? ` ${(ratio > 1) === (p >= 0.5) ? `It costs <b>${(ratio > 1 ? ratio : 1 / ratio).toFixed(1)}×</b> more.` : `And it's <b>${(ratio > 1 ? ratio : 1 / ratio).toFixed(1)}×</b> cheaper.`}` : ""}</p>
      <div class="grid g3 mt">
        <div><div class="midnum">${money(A.cost1000)}</div><div class="cap">${esc(A.name)} · per 1,000 answers</div></div>
        <div><div class="midnum">${money(B.cost1000)}</div><div class="cap">${esc(B.name)} · per 1,000 answers</div></div>
        <div><div class="midnum">${ratio ? (ratio >= 1 ? ratio.toFixed(1) + "×" : (1 / ratio).toFixed(1) + "×") : "—"}</div><div class="cap">${ratio ? `${ratio >= 1 ? esc(B.name) : esc(A.name)} is cheaper` : "Price not public"}</div></div>
      </div>
    </section>
    <section class="card glass mt">
      <div class="card-head"><div><h2>Where each one is stronger</h2><div class="sub">Difference in regression coefficients, trait by trait. ● = in this question.</div></div>
        <div class="legend" style="margin:0"><span><i style="background:var(--s1)"></i>${esc(A.name)}</span><span><i style="background:var(--ink)"></i>${esc(B.name)}</span></div></div>
      <div class="dv-axis"><span>← ${esc(B.name)} stronger</span><span>${esc(A.name)} stronger →</span></div>
      <div class="dvs">${row("Base strength", base, true)}${diffs.map((d) => row(LABEL[d.k], d.d, d.on)).join("")}</div>
      ${more("See the math", `<table class="list"><thead><tr><th>Part</th><th class="num">b<sub>A</sub> − b<sub>B</sub></th></tr></thead><tbody>
        ${lines.map((l) => `<tr><td>${l.name}</td><td class="num">${l.d >= 0 ? "+" : ""}${l.d.toFixed(3)}</td></tr>`).join("")}
        <tr><td><b>η<sub>A</sub> − η<sub>B</sub></b></td><td class="num"><b>${(sa.eta - sb.eta).toFixed(3)}</b></td></tr></tbody></table>
        <p class="tech" style="margin-top:10px">P(A beats B) = 1 / (1 + e^−(${(sa.eta - sb.eta).toFixed(3)})) = ${pct(p, 1)}</p>
        <p>Each model has its own logistic regression (${int(A.votes)} and ${int(B.votes)} votes). Out of sample this head-to-head probability has AUC ${f3(D.vote.find((r) => r.fold === "pooled").auc_48)} and is well calibrated (see Accuracy).</p>`)}
    </section>`;
  }

  // ---------- PLAN ----------
  const MIX_TASKS = ["coding", "writing", "math", "expert", "advice", "factual", "simple"].map((k) => TASKS.find((t) => t.k === k));
  function planBase() {
    const tot = MIX_TASKS.reduce((s, t) => s + (S.mix[t.k] || 0), 0) || 1;
    const w = Object.fromEntries(MIX_TASKS.map((t) => [t.k, (S.mix[t.k] || 0) / tot]));
    const pool = D.models.filter((m) => eligible(m, true) && inBudget(m));
    if (!pool.length) return null;
    const sc = Object.fromEntries(MIX_TASKS.map((t) => [t.k, pool.map((m) => score(m, t.bits)).sort((a, b) => b.p - a.p)]));
    const agg = (route) => ({ p: route.reduce((s, x) => s + w[x.t.k] * x.r.p, 0), cost: route.reduce((s, x) => s + w[x.t.k] * x.r.m.cost1000, 0), route });
    const routeAt = (tol) => agg(MIX_TASKS.map((t) => { const b = sc[t.k][0]; return { t, r: sc[t.k].filter((r) => r.p >= b.p - tol - 1e-9).sort((a, c) => a.m.cost1000 - c.m.cost1000 || c.p - a.p)[0] }; }));
    const one = pool.map((m) => agg(MIX_TASKS.map((t) => ({ t, r: sc[t.k].find((r) => r.m === m) })))).sort((a, b) => b.p - a.p)[0];
    return { w, routeAt, one };
  }
  function tradeoffChart(B, cur) {
    const curve = [];
    for (let t = 0; t <= 0.3001; t += 0.01) curve.push({ tol: t, ...B.routeAt(t) });
    const W = 560, H = 260, L = 58, R = 14, T = 14, B2 = 40;
    const xs = curve.map((c) => Math.log10(c.cost)), ys = curve.map((c) => c.p).concat([B.one.p]);
    const x0 = Math.floor(Math.min(...xs, Math.log10(B.one.cost)) * 2) / 2, x1 = Math.ceil(Math.max(...xs, Math.log10(B.one.cost)) * 2) / 2 || x0 + 0.5;
    const y0 = Math.floor(Math.min(...ys) * 20) / 20, y1 = Math.ceil(Math.max(...ys) * 20) / 20;
    const sx = (c) => L + ((Math.log10(c) - x0) / (x1 - x0 || 1)) * (W - L - R), sy = (v) => T + (1 - (v - y0) / (y1 - y0 || 1)) * (H - T - B2);
    let g = "";
    for (let v = Math.ceil(x0); v <= x1; v++) g += `<line class="ax" x1="${sx(10 ** v)}" x2="${sx(10 ** v)}" y1="${T}" y2="${H - B2}"/><text class="tick" x="${sx(10 ** v)}" y="${H - B2 + 18}" text-anchor="middle">${bigMoney((S.volume / 1000) * 10 ** v)}</text>`;
    for (let v = y0; v <= y1 + 1e-9; v += 0.05) g += `<line class="${Math.abs(v - y0) < 1e-9 ? "ax-base" : "ax"}" x1="${L}" x2="${W - R}" y1="${sy(v)}" y2="${sy(v)}"/><text class="tick" x="${L - 8}" y="${sy(v) + 4}" text-anchor="end">${pct(v)}</text>`;
    g += `<polyline fill="none" stroke="var(--s1)" stroke-width="2" points="${curve.map((c) => `${sx(c.cost)},${sy(c.p)}`).join(" ")}"/>`;
    curve.forEach((c) => { g += `<circle class="hit" cx="${sx(c.cost)}" cy="${sy(c.p)}" r="9" data-tip="Give up ≤ ${pts(c.tol)} pts → <b>${pct(c.p, 1)}</b> for <b>${bigMoney((S.volume / 1000) * c.cost)}</b>/month"/>`; });
    g += `<circle cx="${sx(B.one.cost)}" cy="${sy(B.one.p)}" r="7" fill="var(--ink)" stroke="var(--glass-2)" stroke-width="2" data-tip="<b>One model for everything</b><br>${pct(B.one.p, 1)} · ${bigMoney((S.volume / 1000) * B.one.cost)}/month"/>`;
    g += `<circle cx="${sx(cur.cost)}" cy="${sy(cur.p)}" r="9" fill="var(--good)" stroke="var(--glass-2)" stroke-width="3"/>`;
    g += `<text class="tick" x="${(L + W - R) / 2}" y="${H - 4}" text-anchor="middle">Monthly cost (log scale) →</text><text class="tick" transform="translate(12 ${(T + H - B2) / 2}) rotate(-90)" text-anchor="middle">Avg. win chance →</text>`;
    return `<svg viewBox="0 0 ${W} ${H}" width="100%">${g}</svg><div class="legend"><span><i style="background:var(--s1)"></i>Best model per task, at each tolerance</span><span><i style="background:var(--good)"></i>Your plan</span><span><i style="background:var(--ink)"></i>One model for everything</span></div>`;
  }
  function planOut() {
    const B = planBase();
    if (!B) return '<section class="card glass"><h2>No model fits.</h2><p class="sub">Raise the budget.</p></section>';
    const top = B.routeAt(0), mine = B.routeAt(S.tol / 100), one = B.one;
    const monthly = (c) => (S.volume / 1000) * c;
    const save = 1 - mine.cost / one.cost;
    const card = (name, sub, s, cls = "") => `<div class="strat ${cls}"><h3>${name}</h3><div class="sub">${sub}</div>
      <div class="row2"><div><div class="midnum">${pct(s.p, 1)}</div><div class="cap">avg. win chance</div></div><div><div class="midnum">${bigMoney(monthly(s.cost))}</div><div class="cap">per month</div></div></div></div>`;
    return `
      <section class="card glass value" style="padding:24px 26px"><span class="badge">${I.spark.replace("<svg", '<svg width="16" height="16"')}Your plan</span>
        <div class="save">${save > 0.005 ? `Save ${pct(save)}` : "No savings"}</div>
        <p>${save > 0.005 ? `${bigMoney(monthly(one.cost - mine.cost))} a month vs. using ${esc(one.route[0].r.m.name)} for everything, for ${Math.abs(pts(one.p - mine.p)) < 1 ? "the same" : pts(one.p - mine.p) > 0 ? pts(one.p - mine.p) + " points less" : pts(mine.p - one.p) + " points more"} win chance.` : `${esc(one.route[0].r.m.name)} for everything is already the best deal. Allow a bigger quality gap to save.`}</p></section>
      <div class="grid g2 mt">
        ${card("One model for everything", esc(one.route[0].r.m.name), one)}
        ${card("Best model per task", "Top quality, any price", top)}
      </div>
      <section class="card glass mt"><h2>Your routing</h2><div class="sub">Which model answers each kind of question.</div>
        <table class="list"><thead><tr><th>Task</th><th class="num">Share</th><th>Model</th><th class="num">Win</th><th class="num">Per month</th></tr></thead><tbody>
        ${mine.route.filter((x) => B.w[x.t.k] > 0).map((x) => `<tr><td>${x.t.name}</td><td class="num">${pct(B.w[x.t.k])}</td><td>${esc(x.r.m.name)}</td><td class="num">${pct(x.r.p)}</td><td class="num">${bigMoney(monthly(B.w[x.t.k] * x.r.m.cost1000))}</td></tr>`).join("")}
        </tbody></table></section>
      <section class="card glass mt"><h2>Quality vs. cost</h2><div class="sub">Every point on the line is a routing plan. Hover to explore.</div>${tradeoffChart(B, mine)}</section>`;
  }
  function viewPlan() {
    const tot = MIX_TASKS.reduce((s, t) => s + (S.mix[t.k] || 0), 0) || 1;
    return `
    ${head("Plan your AI spend.", "Route each kind of question to the model worth paying for.")}
    <div class="grid g-plan" style="align-items:start">
      <section class="card glass sticky">
        <h2>Your team's work</h2><div class="sub">Drag to set the mix.</div>
        <div class="mix">${MIX_TASKS.map((t) => `<label class="mrow"><span>${t.name}</span><input type="range" min="0" max="100" value="${S.mix[t.k]}" data-mix="${t.k}" aria-label="${t.name}"><b data-mixv="${t.k}">${pct((S.mix[t.k] || 0) / tot)}</b></label>`).join("")}</div>
        <div class="mt"><div class="row-between"><span class="label">Quality you'll trade for price</span><b data-tolv>${S.tol ? "up to " + S.tol + " pts" : "none"}</b></div>
          <input type="range" min="0" max="20" step="1" value="${S.tol}" data-tol aria-label="Quality tolerance"></div>
        <div class="grid g2 mt">
          <label class="ctl"><span class="label">Answers per month</span><select data-volume>${VOLUMES.map((v) => `<option value="${v}" ${v === S.volume ? "selected" : ""}>${int(v)}</option>`).join("")}</select></label>
          <label class="ctl"><span class="label">Max per 1,000 answers</span><select data-budget>${BUDGETS.map(([v, l]) => `<option value="${v}" ${v === S.budget ? "selected" : ""}>${l}</option>`).join("")}</select></label>
        </div>
        ${more("How is this calculated?", "<p>Each task is scored with every active, priced model's regression. For each task we pick the cheapest model within your quality gap of that task's best. Avg. win chance and cost are weighted by your mix. Monthly cost = answers ÷ 1,000 × cost per 1,000 answers.</p>")}
      </section>
      <div id="planOut">${planOut()}</div>
    </div>`;
  }

  // ---------- INSIGHTS ----------
  function viewInsights() {
    const N = D.insights;
    const o = N.outcomes, totVotes = o.model_a + o.model_b + o.tie + o.both_bad;
    const CO = ["Google", "OpenAI", "Anthropic", "Alibaba", "Meta", "Mistral", "Other"];
    const COL = { Google: "var(--s1)", OpenAI: "var(--s2)", Anthropic: "var(--s3)", Alibaba: "var(--s4)", Meta: "var(--s5)", Mistral: "var(--s6)", Other: "var(--neutral)" };
    const MON = { 4: "April", 5: "May", 6: "June", 7: "July" };
    const prev = P.map((p) => ({ label: LABEL[p], value: N.prevalence[p] })).sort((a, b) => b.value - a.value);
    const comps = N.companies.filter((c) => c.games >= 3000).sort((a, b) => b.winRate - a.winRate);
    const tpq = N.traitsPerQuestion;
    const heatModels = [...D.models].filter((m) => S.heatAll || m.julyVotes >= 100).sort((a, b) => b.votes - a.votes).slice(0, S.heatAll ? 48 : 14);
    const maxB = 0.45;
    const corrM = N.traitCorr;
    return `
    ${head("What the votes say.", "Who asks what, who gets shown, and who wins.")}
    <div class="grid g4">
      ${kpi(I.users, int(N.questions), "", "Questions with a winner", "from 135,634 raw votes")}
      ${kpi(I.clock, pct((o.tie + o.both_bad) / totVotes), "", "End with no winner", "tie or “both bad”")}
      ${kpi(I.ruler, pct(N.longerWins), "", "Won by the longer answer", "a bias, not a predictor")}
      ${kpi(I.grid, String(N.companies.length), "", "Companies, 48 models", "with 1,000+ appearances")}
    </div>
    <div class="grid g2 mt">
      <section class="card glass"><h2>What people ask</h2><div class="sub">Share of questions with each trait.</div>${hbars(prev, { max: 1 })}</section>
      <section class="card glass"><h2>Who wins most</h2><div class="sub">Win rate in decisive votes, by company. Line = 50%.</div>
        ${hbars(comps.map((c) => ({ label: c.company, value: c.winRate, mark: 0.5, color: COL[c.company] || "var(--neutral)", tip: `<b>${c.company}</b>: ${pct(c.winRate, 1)} of ${int(c.games)} matchups (${c.models} models)` })), { max: 0.7 })}</section>
      <section class="card glass span2"><div class="card-head"><div><h2>Who gets shown</h2><div class="sub">Share of matchups each month, by company.</div></div></div>
        <div class="months">${N.monthly.map((m) => `<div class="mo"><span class="lab">${MON[m.month]}<small>${int(m.votes)} votes</small></span>${stacked(CO.map((c) => ({ name: c, value: m.share[c] || 0, color: COL[c] })), { h: 40 })}</div>`).join("")}</div>
        <div class="legend">${CO.map((c) => `<span><i style="background:${COL[c]}"></i>${c}</span>`).join("")}</div>
        ${more("What it means", "<p>The most shown brand is not the most preferred one: Anthropic gets many matchups but wins fewer than half. Attention ≠ preference — a company should choose by task data, not by brand.</p>")}</section>
      <section class="card glass"><h2>How people vote</h2><div class="sub">All ${int(totVotes)} first votes.</div>
        ${stacked([{ name: "Left answer wins", value: o.model_a, n: o.model_a, color: "var(--s1)" }, { name: "Right answer wins", value: o.model_b, n: o.model_b, color: "var(--s7)" }, { name: "Tie", value: o.tie, n: o.tie, color: "var(--s4)" }, { name: "Both bad", value: o.both_bad, n: o.both_bad, color: "var(--neutral)" }], { h: 52 })}
        <div class="legend"><span><i style="background:var(--s1)"></i>Left wins</span><span><i style="background:var(--s7)"></i>Right wins</span><span><i style="background:var(--s4)"></i>Tie</span><span><i style="background:var(--neutral)"></i>Both bad</span></div>
        <p class="sub" style="margin:14px 0 0">Left vs. right: ${pct(o.model_a / (o.model_a + o.model_b), 1)} vs. ${pct(o.model_b / (o.model_a + o.model_b), 1)} — position barely matters.</p></section>
      <section class="card glass"><h2>Questions mix many traits</h2><div class="sub">Number of traits per question. That is why we use a multiple regression.</div>
        ${vbars([{ name: "Questions", color: "var(--s1)", values: tpq.map((v) => v / N.questions) }], tpq.map((_, i) => String(i)), { y0: 0, y1: 0.16, fmt: (v) => pct(v), H: 230 })}</section>
      <section class="card glass span2"><div class="card-head"><div><h2>Strengths map</h2><div class="sub">Regression coefficient of each trait, per model. Blue = wins more on that kind of question.</div></div>
        <div class="seg"><button class="${S.heatAll ? "" : "on"}" data-heat="0">Top 14 active</button><button class="${S.heatAll ? "on" : ""}" data-heat="1">All 48</button></div></div>
        <div class="scroll" style="max-height:${S.heatAll ? "640px" : "none"}"><table class="heat"><thead><tr><th></th>${P.map((p) => `<th class="v">${LABEL[p]}</th>`).join("")}</tr></thead><tbody>
        ${heatModels.map((m) => `<tr><td class="m">${esc(m.name)}</td>${P.map((p, i) => { const b = m.beta[i + 1], sig = m.p[i + 1] < 0.05, t = b / maxB; return `<td class="c" style="background:${divColor(t)};color:${Math.abs(t) > 0.55 ? "#fff" : "var(--ink)"};opacity:${sig ? 1 : 0.55}" data-tip="<b>${esc(m.name)}</b> · ${LABEL[p]}<br>b = ${b.toFixed(3)} → odds ×${Math.exp(b).toFixed(2)}<br>p = ${m.p[i + 1] < 0.001 ? "< 0.001" : m.p[i + 1].toFixed(3)}${sig ? "" : " (not significant)"}">${b > 0 ? "+" : ""}${b.toFixed(2)}</td>`; }).join("")}</tr>`).join("")}
        </tbody></table></div>
        <div class="scale"><span>Weaker</span><i></i><span>Stronger</span><span style="margin-left:12px">Faded = not significant (p ≥ 0.05)</span></div></section>
    </div>
    <div class="mt">${expander("Traits that go together", "Correlation between the 11 question traits", `<div class="scroll" style="max-height:none"><table class="heat"><thead><tr><th></th>${P.map((p) => `<th class="v">${LABEL[p]}</th>`).join("")}</tr></thead><tbody>
      ${P.map((p, i) => `<tr><td class="m">${LABEL[p]}</td>${P.map((q, j) => { const r = corrM[i][j]; return `<td class="c" style="background:${i === j ? "var(--line)" : divColor(r / 0.6)};color:${Math.abs(r) > 0.33 && i !== j ? "#fff" : "var(--ink)"}" data-tip="<b>${LABEL[p]} × ${LABEL[q]}</b><br>r = ${r.toFixed(2)}">${i === j ? "" : r.toFixed(2)}</td>`; }).join("")}</tr>`).join("")}
      </tbody></table></div><p class="sub" style="margin-top:12px">No pair is so correlated that the regression can't separate them.</p>`)}</div>`;
  }
  function kpi(icon, v, small, l, vs) {
    return `<div class="kpi glass"><span class="ico">${icon}</span><div class="v">${v}${small ? `<small>${small}</small>` : ""}</div><div class="l">${l}</div>${vs ? `<div class="vs">${vs}</div>` : ""}</div>`;
  }

  // ---------- ACCURACY ----------
  function calibrationChart() {
    const W = 420, H = 320, L = 58, B = 40, T = 12, R = 14;
    const sx = (v) => L + v * (W - L - R), sy = (v) => T + (1 - v) * (H - T - B);
    let g = "";
    for (let v = 0; v <= 1.0001; v += 0.25) g += `<line class="ax" x1="${sx(v)}" x2="${sx(v)}" y1="${T}" y2="${H - B}"/><line class="ax" x1="${L}" x2="${W - R}" y1="${sy(v)}" y2="${sy(v)}"/><text class="tick" x="${sx(v)}" y="${H - B + 18}" text-anchor="middle">${v * 100}%</text><text class="tick" x="${L - 8}" y="${sy(v) + 4}" text-anchor="end">${v * 100}%</text>`;
    g += `<line x1="${sx(0)}" y1="${sy(0)}" x2="${sx(1)}" y2="${sy(1)}" stroke="var(--ink-3)" stroke-dasharray="4 5"/><text class="tick" x="${sx(0.62)}" y="${sy(0.7)}" transform="rotate(-37 ${sx(0.62)} ${sy(0.7)})">perfect</text>`;
    const maxN = Math.max(...D.calibration.map((c) => c.votes));
    g += `<polyline fill="none" stroke="var(--s1)" stroke-width="2" points="${D.calibration.map((c) => `${sx(c.predicted)},${sy(c.observed)}`).join(" ")}"/>`;
    D.calibration.forEach((c) => { g += `<circle cx="${sx(c.predicted)}" cy="${sy(c.observed)}" r="${4 + 8 * Math.sqrt(c.votes / maxN)}" fill="var(--s1)" stroke="var(--glass-2)" stroke-width="2" data-tip="Said <b>${pct(c.predicted)}</b> → happened <b>${pct(c.observed)}</b><br>${int(c.votes)} votes"/>`; });
    g += `<text class="tick" x="${(L + W - R) / 2}" y="${H - 4}" text-anchor="middle">Predicted chance →</text><text class="tick" transform="translate(11 ${(T + H - B) / 2}) rotate(-90)" text-anchor="middle">Actually happened →</text>`;
    return `<svg viewBox="0 0 ${W} ${H}" width="100%" style="max-width:480px;display:block;margin:auto">${g}</svg>`;
  }
  function ceilingChart(pooled) {
    const big = D.big.find((b) => b.fold === "mean");
    const ceil = D.ceiling.mean;
    const W = 760, H = 64, L = 8, R = 8, x0 = 0.5, x1 = ceil;
    const sx = (v) => L + ((v - x0) / (x1 - x0)) * (W - L - R);
    const marks = [
      { v: 0.5, t: "Coin flip", c: "var(--neutral)" },
      { v: pooled.auc_general, t: "General leaderboard", c: "var(--ink-3)" },
      { v: pooled.auc_48, t: "ModelMatch (48 regressions)", c: "var(--s1)" },
      { v: big.auc_big_01, t: "Big Bradley–Terry model", c: "var(--s3)" },
      { v: ceil, t: "Max possible (simulated)", c: "var(--ink)" },
    ];
    let g = `<rect x="${L}" y="22" width="${W - L - R}" height="20" rx="10" fill="var(--line)"/>`;
    g += `<rect x="${L}" y="22" width="${sx(pooled.auc_48) - L}" height="20" rx="10" fill="url(#cg)"/>`;
    g += `<defs><linearGradient id="cg"><stop offset="0" stop-color="#5e5ce6"/><stop offset="1" stop-color="#0a84ff"/></linearGradient></defs>`;
    for (const m of marks.slice(1, 4)) g += `<line x1="${sx(m.v)}" x2="${sx(m.v)}" y1="14" y2="50" stroke="${m.c}" stroke-width="2.5" stroke-linecap="round" data-tip="<b>${m.t}</b>: AUC ${f3(m.v)}"/><rect class="hit" x="${sx(m.v) - 8}" y="10" width="16" height="44" data-tip="<b>${m.t}</b>: AUC ${f3(m.v)}"/>`;
    return `<svg viewBox="0 0 ${W} ${H}" width="100%">${g}</svg>
      <div class="ceil-legend">${marks.map((m) => `<div><i style="background:${m.c}"></i><b>${f3(m.v)}</b><span>${m.t}</span></div>`).join("")}</div>`;
  }
  function viewAccuracy() {
    const pooled = D.vote.find((r) => r.fold === "pooled");
    const task = D.task;
    const conf70 = D.confidence.find((c) => Math.abs(c.min_confidence - 0.7) < 1e-9);
    const rob = D.robustness;
    const july48 = rob.find((r) => r.check.startsWith("July (future) accuracy, 48")).value, julyG = rob.find((r) => r.check.startsWith("July (future) accuracy, general")).value;
    const folds = D.big.filter((r) => r.fold !== "mean");
    const t48 = S.auc === "match" ? "aucMatch" : "aucQuestion";
    const sorted = [...D.models].sort((a, b) => b[t48][5] - a[t48][5]);
    const c = D.confusion;
    const share = (pooled.auc_48 - 0.5) / (D.ceiling.mean - 0.5);
    return `
    ${head("How accurate is it?", "Tested only on votes the model never saw.")}
    <div class="grid g4">
      ${kpi(I.trophy, task[0].task_aware_48.toFixed(2), "", "Picks the winners of a task", `AUC · leaderboard ${task[0].general_ranking.toFixed(2)}`)}
      ${kpi(I.check, pct(conf70.accuracy), "", "Right when it's confident", `on ${pct(conf70.share_of_votes)} of votes · ${pct(pooled.accuracy_48)} overall`)}
      ${kpi(I.clock, pct(july48, 1), "", "Right on the future (July)", `leaderboard ${pct(julyG, 1)}`)}
      ${kpi(I.accuracy, pct(task[2].task_aware_48), "", "Model pairs in the right order", `${int(task[2].n)} pairs · correlation ${task[1].task_aware_48.toFixed(2)}`)}
    </div>
    <section class="card glass mt"><div class="card-head"><div><h2>One vote is noisy. We're ${pct(share)} of the way to the max.</h2><div class="sub">AUC for a single vote. People disagree, so even perfect odds can't pass ≈ ${D.ceiling.mean.toFixed(2)}.</div></div></div>
      ${ceilingChart(pooled)}
      ${more("Why the ceiling?", `<p>We simulated votes from our own probabilities 200 times: even if they were exactly right, AUC would land at ${D.ceiling.mean.toFixed(3)} (sd ${D.ceiling.sd.toFixed(3)}). A company doesn't choose per vote — it picks a model for thousands of questions, where the noise averages out: AUC ${task[0].task_aware_48.toFixed(3)}.</p><p>Better than the leaderboard in every fold: DeLong test p = ${pooled.delong_p_pooled.toExponential(1)}.</p>`)}
    </section>
    <div class="grid g2 mt">
      <section class="card glass"><h2>Honest probabilities</h2><div class="sub">When it says 70%, it happens about 70% of the time.</div>${calibrationChart()}</section>
      <section class="card glass"><h2>More sure = more right</h2><div class="sub">Accuracy on votes where the confidence is at least…</div>
        ${vbars([{ name: "Accuracy", color: "var(--s1)", values: D.confidence.map((x) => x.accuracy) }], D.confidence.map((x) => pct(x.min_confidence) + "+"), { y0: 0.5, y1: 0.9 })}
        <div class="legend">${D.confidence.map((x) => `<span>${pct(x.min_confidence)}+ · ${pct(x.share_of_votes)} of votes</span>`).join("")}</div></section>
      <section class="card glass span2"><h2>Same result in every fold</h2><div class="sub">AUC per vote on each held-out fold.</div>
        ${vbars([{ name: "48 regressions (ours)", color: "var(--s1)", values: folds.map((f) => f.auc_48) }, { name: "Big Bradley–Terry model", color: "var(--s3)", values: folds.map((f) => f.auc_big_01) }, { name: "General leaderboard", color: "var(--neutral)", values: folds.map((f) => f.auc_general) }], folds.map((f) => "Fold " + f.fold), { y0: 0.66, y1: 0.7, fmt: (v) => v.toFixed(3), H: 300, W: 1000 })}</section>
    </div>
    <div class="grid mt">
      ${expander("The 48 × 7 AUC table", `Every model, every fold. Mean ${D.auc48[S.auc][5].toFixed(3)} · ${sorted.filter((m) => m[t48][5] > 0.6).length} of 48 above 0.60`, `
        <div class="seg" style="margin-bottom:12px"><button class="${S.auc === "match" ? "on" : ""}" data-auc="match">Scored per matchup</button><button class="${S.auc === "question" ? "on" : ""}" data-auc="question">Question only (first version)</button></div>
        <p class="sub" style="margin:0 0 12px">${S.auc === "match" ? "Score = this model's strength minus its rival's on the same question. That's how a vote is decided." : "Score = this model's regression alone, ignoring the rival. Shown in class first; rivals are random, so it explains less."}</p>
        <div class="scroll"><table class="list"><thead><tr><th>Model</th><th class="num">F1</th><th class="num">F2</th><th class="num">F3</th><th class="num">F4</th><th class="num">F5</th><th class="num">Mean</th><th class="num">All data</th></tr></thead><tbody>
        ${sorted.map((m) => `<tr><td>${esc(m.name)}</td>${m[t48].map((v, i) => `<td class="num" style="background:${seqColor((v - 0.5) / 0.25)};${i === 5 ? "font-weight:750" : ""}">${v.toFixed(3)}</td>`).join("")}</tr>`).join("")}
        </tbody></table></div>`)}
      ${expander("Robustness checks", "Same answer under other reasonable choices", `<table class="list"><tbody>${rob.map((r) => `<tr><td style="white-space:normal">${esc(r.check)}<div class="sm">${esc(r.note)}</div></td><td class="num"><b>${r.check.includes("accuracy") ? pct(r.value, 1) : r.value.toFixed(4)}</b></td></tr>`).join("")}</tbody></table>`)}
      ${expander("Confusion matrix and significance", `Accuracy ${pct(pooled.accuracy_48, 1)} · ${D.significance.models_significant} of 48 models significant`, `
        <table class="list" style="max-width:520px"><thead><tr><th></th><th class="num">A really won</th><th class="num">B really won</th></tr></thead><tbody>
        <tr><td>We said A</td><td class="num"><b>${int(c.tp)}</b></td><td class="num">${int(c.fp)}</td></tr>
        <tr><td>We said B</td><td class="num">${int(c.fn)}</td><td class="num"><b>${int(c.tn)}</b></td></tr></tbody></table>
        <p class="sub" style="margin-top:12px">Precision ${pct(c.precision, 1)} · recall ${pct(c.recall, 1)} · log-loss ${pooled.logloss_48.toFixed(4)} · Brier ${pooled.brier_48.toFixed(4)}. Likelihood-ratio test of the 11 traits: significant for ${D.significance.models_significant} of 48 models after Holm correction; jointly χ² = ${int(D.significance.pooled_chisq)} on ${D.significance.pooled_df} df.</p>`)}
    </div>`;
  }

  // ---------- MODEL (0/1 calculator + how it's built) ----------
  function viewModel() {
    const seg = `<div class="seg"><button class="${S.modelSeg === "calc" ? "on" : ""}" data-mseg="calc">0/1 Calculator</button><button class="${S.modelSeg === "built" ? "on" : ""}" data-mseg="built">How it's built</button></div>`;
    return S.modelSeg === "calc" ? viewCalc(seg) : viewBuilt(seg);
  }
  function viewCalc(seg) {
    const rows = rank(S.bits);
    const focus = byId[S.focus] || rows[0].m;
    const x = [1, ...S.bits];
    const parts = x.map((xi, i) => ({ k: i ? P[i - 1] : "b0 (intercept)", b: focus.beta[i], x: xi }));
    const eta = parts.reduce((s, t) => s + t.b * t.x, 0);
    const math = parts.map((t) => `${t.k.padEnd(22)} ${t.b >= 0 ? " " : ""}${t.b.toFixed(4)} × ${t.x} = ${t.b * t.x >= 0 ? " " : ""}${(t.b * t.x).toFixed(4)}`).join("\n") +
      `\n${"".padEnd(44, "─")}\nη (log-odds)${"".padEnd(23)}= ${eta.toFixed(4)}\nwin chance = 1/(1+e^−η)${"".padEnd(12)}= ${plogis(eta).toFixed(4)}`;
    const opts = [...D.models].sort((a, b) => a.name.localeCompare(b.name)).map((m) => `<option value="${m.id}" ${m.id === focus.id ? "selected" : ""}>${esc(m.name)}</option>`).join("");
    return `
    ${head("The 0/1 calculator.", "Set each trait to 0 or 1. Every score is recomputed from the regression.", seg)}
    <div class="grid g2" style="align-items:start">
      <section class="card glass"><div class="card-head"><div><h2>Question traits</h2><div class="sub">On = 1, off = 0.</div></div><button class="link" data-clear>Reset to 0</button></div>
        <div class="traits">${P.map((p, i) => `<label class="switch">${LABEL[p]}<input type="checkbox" data-sw="${i}" ${S.bits[i] ? "checked" : ""}></label>`).join("")}</div></section>
      <section class="card glass"><h2>The math</h2><div class="sub">For one model, step by step.</div>
        <label class="ctl" style="margin-bottom:14px"><select data-focus aria-label="Model">${opts}</select></label>
        <div class="math">${esc(math)}</div>
        <div class="bignum" style="font-size:56px;margin-top:18px">${pct(plogis(eta), 1)}</div><div class="cap">win chance for ${esc(focus.name)}</div></section>
    </div>
    <section class="card glass mt"><h2>Ranking for this exact question</h2><div class="sub">All 48 models with 95% ranges.</div>
      <div class="scroll"><table class="list"><thead><tr><th>#</th><th>Model</th><th class="num">η</th><th>Win chance</th><th class="num">95% range</th></tr></thead><tbody>
      ${rows.map((r, i) => `<tr ${r.m.id === focus.id ? 'style="background:var(--accent-soft)"' : ""}><td>${i + 1}</td><td>${esc(r.m.name)}</td><td class="num">${r.eta.toFixed(3)}</td><td><div class="ci" style="margin:0;min-width:120px"><span style="left:${100 * r.lo}%;right:${100 - 100 * r.hi}%"></span><b style="left:calc(${100 * r.p}% - 2px)"></b></div></td><td class="num"><b>${pct(r.p, 1)}</b> <span class="sm">${pct(r.lo)}–${pct(r.hi)}</span></td></tr>`).join("")}
      </tbody></table></div></section>`;
  }
  function viewBuilt(seg) {
    const st = D.steps, max = st[0].votes;
    const big = D.big.find((b) => b.fold === "mean");
    const skills = [
      ["Data management", "135,634 raw votes → 77,843 clean ones; long format, 2 rows per vote; folds by session."],
      ["Regression", "48 logistic regressions; likelihood-ratio tests with Holm correction; ridge Bradley–Terry with 564 coefficients."],
      ["Validation", "5-fold cross-validation, July as the future, DeLong test, calibration, a simulated noise ceiling."],
      ["Visualization", "Every chart in this app: calibration, heatmaps, Pareto frontier, distributions."],
      ["Business intelligence", "Cost per 1,000 answers, value picks, a routing plan with monthly spend."],
      ["Consumer insight", "What people ask, who gets shown vs. who wins, the length bias."],
    ];
    const decisions = [
      ["Same 11 predictors in all 48 regressions", "So the models can be compared directly."],
      ["Ties left out (0/1)", `Counting them as 0.5 gives the same AUC (${D.robustness[1].value.toFixed(4)}).`],
      ["Only information known before answering", `Answer length would raise AUC to ${D.robustness[D.robustness.length - 1].value.toFixed(3)}, but you only know it after paying for the answer.`],
      ["5-fold CV by voting session", "One person's votes never sit in both training and test. July is also tested as the future."],
      ["One big model as a check", `Bradley–Terry with question traits: AUC ${big.auc_big_01.toFixed(4)} vs ${big.auc_48.toFixed(4)}. Same answer, so the simpler model stays.`],
      ["Recommend only active, priced models", "100+ votes in July 2025 and a public price."],
    ];
    return `
    ${head("How it's built.", "One R pipeline, eight scripts, about two minutes.", seg)}
    <div class="grid g2" style="align-items:start">
      <section class="card glass"><h2>From votes to data</h2><div class="sub">LMArena · two anonymous answers, one human vote.</div>
        <div class="funnel">${st.map((s) => `<div class="f"><div class="track"><i style="width:${(100 * s.votes) / max}%"></i><span>${esc(s.step.replace(/^\d+\.\s*/, ""))}</span></div><b>${int(s.votes)}</b></div>`).join("")}</div></section>
      <section class="card glass"><h2>The model</h2><div class="sub">One logistic regression per AI model.</div>
        <div class="formula">P(win) = 1 / (1 + e<sup>−(b0 + b1·code + … + b11·technical)</sup>)</div>
        <div class="formula" style="margin-top:8px">P(A beats B) = 1 / (1 + e<sup>−(η<sub>A</sub> − η<sub>B</sub>)</sup>)</div>
        <div class="math" style="margin-top:12px">glm(won ~ is_code + math + creative_writing +
    instruction_following + complexity + creativity +
    domain_knowledge + problem_solving + real_world +
    specificity + technical_accuracy,
    family = binomial, data = votes_of_model)</div></section>
      <section class="card glass span2"><h2>What it shows we learned</h2><div class="sub">The Data Analytics major, in one project.</div>
        <div class="chips-skill">${skills.map(([t, d]) => `<div class="skill"><b>${t}</b><span>${d}</span></div>`).join("")}</div></section>
    </div>
    <div class="grid mt">
      ${expander("Decisions, and why", "Six choices that shape the results", `<table class="list"><tbody>${decisions.map(([a, b]) => `<tr><td style="white-space:normal;width:38%"><b>${a}</b></td><td style="white-space:normal">${b}</td></tr>`).join("")}</tbody></table>`)}
      ${expander("Limits and dark data", "What the data can't see", `<table class="list"><tbody>
        <tr><td style="white-space:normal">Voters are the public, not a company's employees.</td></tr>
        <tr><td style="white-space:normal">Votes end in July 2025; the pipeline re-runs on new votes.</td></tr>
        <tr><td style="white-space:normal">We see 11 labels, not the prompt or the answers.</td></tr>
        <tr><td style="white-space:normal">The longer answer wins ${pct(D.insights.longerWins)} of the time.</td></tr>
        <tr><td style="white-space:normal">Adding language, prompt length and multi-turn: AUC ${D.robustness.find((r) => r.check.startsWith("+ language")).value.toFixed(4)}. The missing signal is in the answers.</td></tr></tbody></table>`)}
      ${expander("Check every number", "Code and outputs on GitHub", `<div class="links">${[["code/00_run_all.R", "Runs everything"], ["code/02_fit_48_regressions.R", "The 48 regressions"], ["code/output/02_coefficients.csv", "All coefficients, SE, p-values"], ["code/output/03_B_auc_48x7_match.csv", "The 48 × 7 AUC table"], ["code/output/06_prices_cost.csv", "Prices and sources"]].map(([p, d]) => `<a href="${GH}${p}" target="_blank" rel="noopener"><code class="tech" style="color:inherit">${p}</code><span>${d} ↗</span></a>`).join("")}</div>
        <p class="sub" style="margin-top:12px">Data: lmarena-ai/arena-human-preference-140k (CC-BY-4.0). Data generated ${esc(D.generated)}.</p>`)}
    </div>`;
  }

  // ---------- router ----------
  const VIEWS = { match: viewMatch, compare: viewCompare, plan: viewPlan, insights: viewInsights, accuracy: viewAccuracy, model: viewModel };
  const route = () => { const h = location.hash.slice(1); return VIEWS[h] ? h : OLD[h] || "match"; };
  function render(enter = false) {
    const r = route();
    const nav = ROUTES.map(([k, t]) => `<a href="#${k}" class="${k === r ? "on" : ""}" ${k === r ? 'aria-current="page"' : ""}>${I[k]}${t}</a>`).join("");
    $("#nav").innerHTML = nav; $("#tabbar").innerHTML = nav;
    const v = $("#view");
    v.classList.toggle("enter", enter);
    v.innerHTML = VIEWS[r]();
  }
  const keep = (fn) => { const y = window.scrollY; const open = [...document.querySelectorAll("details[open] > summary")].map((s) => s.textContent); fn(); render(); document.querySelectorAll("details > summary").forEach((s) => { if (open.includes(s.textContent)) s.parentElement.open = true; }); window.scrollTo(0, y); };

  document.addEventListener("click", (e) => {
    const t = e.target.closest("button");
    if (!t) return;
    const d = t.dataset;
    if (d.bit != null) keep(() => { const i = +d.bit; S.bits[i] = S.bits[i] ? 0 : 1; });
    else if (t.hasAttribute("data-drawer")) keep(() => (S.drawer = !S.drawer));
    else if (t.hasAttribute("data-clear")) keep(() => (S.bits = S.bits.map(() => 0)));
    else if (t.hasAttribute("data-swap")) keep(() => ([S.a, S.b] = [S.b, S.a]));
    else if (d.auc) keep(() => (S.auc = d.auc));
    else if (d.heat != null) keep(() => (S.heatAll = d.heat === "1"));
    else if (d.mseg) keep(() => (S.modelSeg = d.mseg));
    else if (t.hasAttribute("data-csv")) downloadCSV();
  });
  document.addEventListener("change", (e) => {
    const t = e.target, d = t.dataset;
    if (d.task != null) keep(() => { const k = TASKS.find((x) => x.k === t.value); if (k) S.bits = [...k.bits]; });
    else if (d.budget != null) keep(() => (S.budget = Number(t.value)));
    else if (d.active != null) keep(() => (S.activeOnly = t.checked));
    else if (d.priced != null) keep(() => (S.pricedOnly = t.checked));
    else if (d.pick) keep(() => (S[d.pick] = t.value));
    else if (d.focus != null) keep(() => (S.focus = t.value));
    else if (d.sw != null) keep(() => (S.bits[+d.sw] = t.checked ? 1 : 0));
    else if (d.volume != null) keep(() => (S.volume = Number(t.value)));
  });
  document.addEventListener("input", (e) => {
    const t = e.target;
    if (t.dataset.tol != null) { S.tol = +t.value; const v = $("[data-tolv]"); if (v) v.textContent = S.tol ? "up to " + S.tol + " pts" : "none"; const out = $("#planOut"); if (out) out.innerHTML = planOut(); return; }
    if (t.dataset.mix == null) return;
    S.mix[t.dataset.mix] = +t.value;
    const tot = MIX_TASKS.reduce((s, x) => s + (S.mix[x.k] || 0), 0) || 1;
    MIX_TASKS.forEach((x) => { const el = $(`[data-mixv="${x.k}"]`); if (el) el.textContent = pct((S.mix[x.k] || 0) / tot); });
    const out = $("#planOut"); if (out) out.innerHTML = planOut();
  });
  function downloadCSV() {
    const rows = rank(S.bits);
    const lines = [["rank", "model", "company", "win_chance", "ci_low", "ci_high", "usd_per_1000_answers", "votes"].join(",")]
      .concat(rows.map((r, i) => [i + 1, `"${r.m.name}"`, `"${r.m.company || ""}"`, r.p.toFixed(4), r.lo.toFixed(4), r.hi.toFixed(4), r.m.cost1000 ?? "", r.m.votes].join(",")));
    const a = document.createElement("a");
    a.href = URL.createObjectURL(new Blob([lines.join("\n")], { type: "text/csv" }));
    a.download = `modelmatch_${(taskOf(S.bits) || { k: "custom" }).k}.csv`;
    a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 1000);
  }
  // tooltip
  const tip = $("#tip");
  document.addEventListener("pointermove", (e) => {
    const t = e.target.closest && e.target.closest("[data-tip]");
    if (!t) { tip.classList.remove("show"); return; }
    tip.innerHTML = t.getAttribute("data-tip");
    const w = tip.offsetWidth, h = tip.offsetHeight;
    let x = e.clientX + 14, y = e.clientY - h - 12;
    if (x + w > innerWidth - 8) x = e.clientX - w - 14;
    if (y < 8) y = e.clientY + 18;
    tip.style.left = x + "px"; tip.style.top = y + "px"; tip.classList.add("show");
  });
  document.addEventListener("pointerleave", () => tip.classList.remove("show"));
  window.addEventListener("scroll", () => tip.classList.remove("show"), { passive: true });
  window.addEventListener("hashchange", () => { render(true); window.scrollTo(0, 0); });
  render(true);
})();
