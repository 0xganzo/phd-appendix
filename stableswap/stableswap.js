/**
 * Stableswap simulator for the Tay PhD appendix.
 *
 * Two-token invariant, thesis Eq. (4.40) (Eq. 7):
 *   4 A (x + y) + D = 4 A D + D^3 / (4 x y)
 *
 * Closed form used by BCF.gms:
 *   16 A x y^2 + (16 A x^2 + 4 D x - 16 A D x) y - D^3 = 0
 *   y = (-b + sqrt(b^2 + 4 a D^3)) / (2 a)
 *   a = 16 A x
 *   b = 16 A x^2 + 4 D x (1 - 4 A)
 *
 * Marginal token rate:
 *   |dy/dx| = y (16 A x^2 y + D^3) / (x (16 A x y^2 + D^3))
 *   P = |dy/dx| * P_peg
 *
 * A positive change in the ElecToken reserve x is a sale into the pool.
 * A negative change is a purchase.
 * Constant product: x y = (D/2)^2. Constant sum: x + y = D.
 */
(function () {
  const THESIS_D = 6050.4;
  const PEG_E2 = 0.287;
  const PEG_BCF = 0.29275;
  const SANS = '"Segoe UI", "Liberation Sans", "Helvetica Neue", Helvetica, Arial, sans-serif';

  const state = {
    A: 25,
    D: THESIS_D,
    x0: THESIS_D / 2,
    direction: "sell",
    amount: 0,
    peg: PEG_BCF,
    compare: false,
    guide: null,
    preset: "balance"
  };

  function solveY(x, A, D) {
    if (!(x > 0) || !(A > 0) || !(D > 0)) return NaN;
    const a = 16 * A * x;
    const b = 16 * A * x * x + 4 * D * x * (1 - 4 * A);
    const disc = b * b + 4 * a * D * D * D;
    if (!(disc >= 0) || a === 0) return NaN;
    const y = (-b + Math.sqrt(disc)) / (2 * a);
    return y > 0 ? y : NaN;
  }

  function marginal(x, y, A, D) {
    if (!(x > 0) || !(y > 0) || !(D > 0)) return NaN;
    const D3 = D * D * D;
    return (y * (16 * A * x * x * y + D3)) / (x * (16 * A * x * y * y + D3));
  }

  function residual(x, y, A, D) {
    if (!(x > 0) || !(y > 0)) return NaN;
    const left = 4 * A * (x + y) + D;
    const right = 4 * A * D + (D * D * D) / (4 * x * y);
    return left - right;
  }

  function signedDelta() {
    return state.direction === "sell" ? state.amount : -state.amount;
  }

  function swapMax() {
    return state.direction === "buy"
      ? Math.max(0, state.x0 - 0.1)
      : state.x0 * 3;
  }

  function clampAmount() {
    const max = swapMax();
    if (state.amount < 0) state.amount = 0;
    if (state.amount > max) state.amount = max;
  }

  function pool() {
    clampAmount();
    const x0 = state.x0;
    const x = x0 + signedDelta();
    const y0 = solveY(x0, state.A, state.D);
    const y = solveY(x, state.A, state.D);
    const rate0 = marginal(x0, y0, state.A, state.D);
    const rate1 = marginal(x, y, state.A, state.D);
    const out = state.amount < 1e-9 ? 0 : (state.direction === "sell" ? y0 - y : y - y0);
    const exec = state.amount < 1e-9 ? rate0 : out / state.amount;
    return { x0, y0, x, y, rate0, rate1, out, exec, A: state.A, D: state.D };
  }

  function tradeAt(A) {
    const x0 = state.x0;
    const x = x0 + signedDelta();
    const y0 = solveY(x0, A, state.D);
    const y = solveY(x, A, state.D);
    const rate0 = marginal(x0, y0, A, state.D);
    const rate1 = marginal(x, y, A, state.D);
    const out = state.amount < 1e-9 ? 0 : (state.direction === "sell" ? y0 - y : y - y0);
    const exec = state.amount < 1e-9 ? rate0 : out / state.amount;
    return { out, exec, rate1, slip: (exec - rate0) / rate0 };
  }

  function fmtInput(n, digits) {
    if (!Number.isFinite(n)) return "";
    return n.toFixed(digits).replace(/\.?0+$/, "");
  }

  function fmtTokens(n) {
    if (!Number.isFinite(n)) return "—";
    const abs = Math.abs(n);
    const digits = abs >= 100 ? 1 : abs >= 0.1 ? 2 : 4;
    return n.toLocaleString("en-GB", { minimumFractionDigits: digits, maximumFractionDigits: digits });
  }

  function fmtRM(n) {
    if (!Number.isFinite(n)) return "—";
    return n.toLocaleString("en-GB", { minimumFractionDigits: 4, maximumFractionDigits: 5 });
  }

  function fmtRate(n) {
    if (!Number.isFinite(n)) return "—";
    const abs = Math.abs(n);
    const digits = abs >= 1000 ? 1 : abs >= 10 ? 3 : 4;
    return n.toLocaleString("en-GB", { minimumFractionDigits: digits, maximumFractionDigits: digits });
  }

  function fmtPct(frac) {
    if (!Number.isFinite(frac)) return "—";
    const p = frac * 100;
    if (Math.abs(p) < 0.005) return "0.00%";
    const body = Math.abs(p).toLocaleString("en-GB", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    return (p > 0 ? "+" : "−") + body + "%";
  }

  function fmtSigned(n) {
    if (!Number.isFinite(n) || Math.abs(n) < 5e-4) return "0";
    return (n > 0 ? "+" : "−") + fmtTokens(Math.abs(n));
  }

  function linspace(a, b, n) {
    const out = new Array(n);
    for (let i = 0; i < n; i++) out[i] = a + ((b - a) * i) / (n - 1);
    return out;
  }

  function curveY(kind, x, A) {
    if (kind === "ss") return solveY(x, A, state.D);
    if (kind === "cp") return (state.D / 2) * (state.D / 2) / x;
    if (x > 0 && x < state.D) return state.D - x;
    return NaN;
  }

  function draw2D(p) {
    let xHi = state.D * 1.08;
    let yHi = state.D * 1.22;
    const yCP = curveY("cp", p.x);
    const yCS = curveY("cs", p.x);
    const moderate = p.x > state.D * 0.04 && p.x < state.D * 1.55 && p.y > 0 && p.y < state.D * 2.15;
    if (moderate) {
      xHi = Math.max(xHi, p.x * 1.08);
      yHi = Math.max(yHi, p.y * 1.1);
      if (Number.isFinite(yCP) && yCP < state.D * 2.15) yHi = Math.max(yHi, yCP * 1.05);
    }
    const xLo = 0;
    const xs = linspace(Math.max(state.D * 0.012, 0.4), Math.max(xHi * 0.995, state.D * 1.02), 360);

    function series(kind, A) {
      const x = [];
      const y = [];
      xs.forEach(function (v) {
        const yy = curveY(kind, v, A);
        if (Number.isFinite(yy) && yy > 0) {
          x.push(v);
          y.push(yy);
        }
      });
      return { x: x, y: y };
    }

    const traces = [];
    const ssName = "Stableswap, A = " + fmtInput(state.A, 1);
    function addCurve(data, name, line) {
      traces.push({
        type: "scatter",
        mode: "lines",
        name: name,
        x: data.x,
        y: data.y,
        line: line,
        hovertemplate: "x: %{x:,.1f}<br>y: %{y:,.1f}<extra>" + name + "</extra>"
      });
    }
    addCurve(series("cs"), "Constant sum  x + y = D", { color: "#6d675c", width: 1.6, dash: "dot" });
    addCurve(series("cp"), "Constant product  xy = (D/2)²", { color: "#8a4630", width: 1.6, dash: "dash" });
    if (state.compare && Math.abs(state.A - 1) > 0.05) {
      addCurve(series("ss", 1), "Stableswap, A = 1", { color: "#b56848", width: 1.5, dash: "dashdot" });
    }
    if (state.compare && Math.abs(state.A - 200) > 0.05) {
      addCurve(series("ss", 200), "Stableswap, A = 200", { color: "#123632", width: 1.5, dash: "longdash" });
    }
    addCurve(series("ss", state.A), ssName, { color: "#1d5853", width: 2.7 });

    if (moderate && Number.isFinite(p.rate1) && Math.abs(p.rate1) < 6 && p.y < yHi && p.x > 0 && p.x < xHi) {
      const span = state.D * 0.055;
      const m = -p.rate1;
      const x1 = p.x - span;
      const x2 = p.x + span;
      traces.push({
        type: "scatter",
        mode: "lines",
        name: "Marginal price",
        x: [x1, x2],
        y: [p.y + m * (x1 - p.x), p.y + m * (x2 - p.x)],
        line: { color: "#8a4630", width: 1.6 },
        hovertemplate: "Tangent slope dy/dx = " + fmtRate(-p.rate1) + "<extra>Marginal price</extra>"
      });
    }

    const moved = Math.abs(signedDelta()) >= 0.05;
    traces.push({
      type: "scatter",
      mode: "markers",
      name: moved ? "Pre-trade" : "Balance",
      x: [p.x0],
      y: [p.y0],
      marker: { size: 11, color: "#1c1916", line: { color: "#fbf8f2", width: 1 } },
      hovertemplate: "Pre-trade<br>x: %{x:,.1f}<br>y: %{y:,.1f}<extra></extra>"
    });

    function addPost(x, y, name, symbol, color) {
      if (!Number.isFinite(y) || y <= 0 || y > yHi || x <= xLo || x > xHi) return;
      traces.push({
        type: "scatter",
        mode: "markers",
        name: name,
        x: [x],
        y: [y],
        marker: { size: 11, color: color, symbol: symbol, line: { color: "#fbf8f2", width: 1 } },
        hovertemplate: name + "<br>x: %{x:,.1f}<br>y: %{y:,.1f}<extra></extra>"
      });
    }
    if (moved) {
      addPost(p.x, p.y, "Post-trade, Stableswap", "diamond", "#8a4630");
      addPost(p.x, yCP, "Post-trade, constant product", "circle-open", "#8a4630");
      addPost(p.x, yCS, "Post-trade, constant sum", "square-open", "#6d675c");
    }

    const shapes = [];
    const annotations = [];
    if (state.guide === "weekday" && Math.abs(state.D - THESIS_D) < 0.2) {
      shapes.push({
        type: "rect",
        xref: "x",
        yref: "y",
        x0: 3025.2,
        x1: 3240.7,
        y0: 0,
        y1: yHi,
        fillcolor: "rgba(29,88,83,0.10)",
        line: { width: 0 },
        layer: "below"
      });
      annotations.push({
        x: (3025.2 + 3240.7) / 2,
        y: yHi * 0.94,
        text: "Weekday range",
        showarrow: false,
        font: { family: SANS, size: 11, color: "#123632" }
      });
    }
    if (moved && p.x > 0 && p.x < xHi) {
      shapes.push({
        type: "line",
        x0: p.x, x1: p.x, y0: 0, y1: yHi,
        line: { color: "rgba(138,70,48,0.4)", width: 1, dash: "dot" }
      });
    }
    if (moved && p.y > yHi) {
      annotations.push({
        x: xHi * 0.28,
        y: yHi * 0.9,
        xanchor: "left",
        text: "Stableswap y = " + fmtTokens(p.y) + ", above this frame",
        showarrow: false,
        font: { family: SANS, size: 12, color: "#8a4630" }
      });
    }

    Plotly.react("plot2d", traces, {
      paper_bgcolor: "#fbf8f2",
      plot_bgcolor: "#fbf8f2",
      margin: { l: 64, r: 18, t: 46, b: 52 },
      xaxis: {
        title: { text: "ElecToken reserve  x", font: { size: 12, family: SANS, color: "#1c1916" } },
        range: [xLo, xHi],
        gridcolor: "#e6dfd2",
        zeroline: false,
        tickfont: { size: 11, family: SANS, color: "#5f584e" }
      },
      yaxis: {
        title: { text: "MyrToken reserve  y", font: { size: 12, family: SANS, color: "#1c1916" } },
        range: [0, yHi],
        gridcolor: "#e6dfd2",
        zeroline: false,
        tickfont: { size: 11, family: SANS, color: "#5f584e" },
        autorange: false
      },
      shapes: shapes,
      annotations: annotations,
      legend: {
        orientation: "h",
        y: 1.16,
        x: 0,
        font: { family: SANS, size: 11, color: "#1c1916" }
      },
      hovermode: "closest",
      font: { family: SANS, color: "#1c1916" }
    }, {
      responsive: true,
      displaylogo: false,
      displayModeBar: "hover",
      scrollZoom: true,
      modeBarButtonsToRemove: ["select2d", "lasso2d", "autoScale2d"],
      toImageButtonOptions: { filename: "stableswap-bonding-curve", format: "png", scale: 2 }
    });

    let caption = "Figure 1. Bonding curves at the current invariant D. The three pools meet at the balanced opening x = y = D/2. The tangent is the marginal price of the live Stableswap state.";
    if (p.y > yHi) {
      caption += " The live Stableswap and constant-product reserves are above the frame. Constant sum still meets the corner inside it.";
    }
    document.getElementById("cap2d").textContent = caption;
  }

  function prose(p) {
    if (state.amount < 0.05) {
      return "The pool is at balance. Reserves are " + fmtTokens(p.x0) +
        " ElecTokens and " + fmtTokens(p.y0) +
        " MyrTokens. One ElecToken exchanges for one MyrToken, so the spot price is the peg, " +
        fmtRM(state.peg) + " RM/kWh.";
    }
    const verb = state.direction === "sell"
      ? "Selling " + fmtTokens(state.amount) + " ElecTokens into the pool returns " + fmtTokens(p.out) + " MyrTokens."
      : "Buying " + fmtTokens(state.amount) + " ElecTokens from the pool costs " + fmtTokens(p.out) + " MyrTokens.";
    const slip = (p.exec - p.rate0) / p.rate0;
    let text = verb +
      " The effective rate is " + fmtRate(p.exec) + " Myr per Elec (" + fmtRM(p.exec * state.peg) +
      " RM/kWh). Slippage against the pre-trade spot is " + fmtPct(slip) +
      ". After the trade the marginal price is " + fmtRM(p.rate1 * state.peg) +
      " RM/kWh (" + fmtPct(p.rate1 - 1) + " from the peg). The pool then holds " +
      fmtTokens(p.x) + " ElecTokens and " + fmtTokens(p.y) +
      " MyrTokens, so the balance ratio x/y is " + fmtRate(p.x / p.y) + ".";
    const yCP = curveY("cp", p.x);
    const yCS = curveY("cs", p.x);
    if (state.direction === "sell" && Number.isFinite(yCP) && Number.isFinite(yCS)) {
      text += " The same sale returns " + fmtTokens(p.y0 - yCP) +
        " MyrTokens on constant product and " + fmtTokens(p.y0 - yCS) + " on constant sum.";
    } else if (state.direction === "sell") {
      text += " Constant sum is exhausted once the ElecToken reserve reaches D. Constant product would return " +
        fmtTokens(p.y0 - yCP) + " MyrTokens.";
    } else if (Number.isFinite(yCP) && Number.isFinite(yCS)) {
      text += " The same purchase costs " + fmtTokens(yCP - p.y0) +
        " MyrTokens on constant product and " + fmtTokens(yCS - p.y0) + " on constant sum.";
    }
    return text;
  }

  function renderReadout(p) {
    document.getElementById("sentence").textContent = prose(p);
    document.getElementById("stat-out").textContent = state.amount < 0.05 ? "—" : fmtTokens(p.out);
    document.getElementById("stat-out-sub").textContent = state.amount < 0.05
      ? "No trade"
      : (state.direction === "sell" ? "MyrTokens received" : "MyrTokens paid");
    document.getElementById("stat-rate").textContent = fmtRate(state.amount < 0.05 ? p.rate0 : p.exec);
    document.getElementById("stat-rate-sub").textContent = fmtRM((state.amount < 0.05 ? p.rate0 : p.exec) * state.peg) + " RM/kWh";
    const slip = state.amount < 0.05 ? 0 : (p.exec - p.rate0) / p.rate0;
    const slipEl = document.getElementById("stat-slip");
    slipEl.textContent = fmtPct(slip);
    slipEl.className = "stat-value " + (Math.abs(slip) > 0.02 ? "hot" : "calm");
    const ratio = p.x / p.y;
    const ratioEl = document.getElementById("stat-ratio");
    ratioEl.textContent = fmtRate(ratio);
    ratioEl.className = "stat-value " + (Math.abs(ratio - 1) > 0.15 ? "hot" : "calm");
    document.getElementById("quiet").textContent =
      "Post-trade spot " + fmtRM(p.rate1 * state.peg) + " RM/kWh · spot versus peg " + fmtPct(p.rate1 - 1) +
      " · pre-trade spot " + fmtRM(p.rate0 * state.peg) + " RM/kWh · Δx = " + fmtSigned(signedDelta()) +
      " · reserves " + fmtTokens(p.x) + " / " + fmtTokens(p.y);
    const share = p.x / (p.x + p.y);
    document.getElementById("meter-fill").style.left = (Number.isFinite(share) ? share * 100 : 50) + "%";
    document.getElementById("meter-read").textContent = "ElecToken share " +
      (Number.isFinite(share) ? (share * 100).toFixed(1) : "—") + "%";
    const res = residual(p.x, p.y, state.A, state.D);
    const resText = !Number.isFinite(res) ? "—" : (Math.abs(res) < 1e-6 ? "0 (within 10⁻⁶)" : res.toExponential(2));
    document.getElementById("residual").textContent = "Live residual of Eq. (4.40) at this pool: " + resText + ".";

    const guide = document.getElementById("guide");
    const guideText = {
      weekday: "TNB-balanced weekday ledger. Reported ElecToken reserves stay between 3,025.2 and 3,240.7, and the marker is at the top of that range. The pool remains on the peg shelf, with no corner equilibrium.",
      corner: "Relaxed-carry open pool (--pool=open). The stress test drains the ElecToken reserve to 0 at 15:00. The marker is at x = 0.1, on that drained edge. Transfers in the model settle at the peg, so the ledger can reach the corner. The Stableswap price on that edge is the steep tail.",
      compare: "The same sale of 1,200 ElecTokens, priced at A = 1, at the thesis amplification A = 25, and at A = 200. The 1,200-token size is a comparison probe chosen so the curves separate. Low A bends toward constant product. High A stays near constant sum. The weekday ledger itself remains near 3,025–3,241."
    };
    if (state.guide && guideText[state.guide]) {
      guide.hidden = false;
      guide.querySelector("p").textContent = guideText[state.guide];
    } else {
      guide.hidden = true;
    }

    const tableWrap = document.getElementById("compare-wrap");
    tableWrap.hidden = !state.compare;
    if (state.compare) {
      const cols = [1, state.A, 200];
      document.getElementById("cmp-h1").textContent = "A = 1";
      document.getElementById("cmp-h2").textContent = "A = " + fmtInput(state.A, 1) + " (live)";
      document.getElementById("cmp-h3").textContent = "A = 200";
      ["out", "rate", "slip", "peg"].forEach(function (row) {
        cols.forEach(function (A, idx) {
          const t = tradeAt(A);
          const cell = document.getElementById("cmp-" + row + "-" + idx);
          if (row === "out") cell.textContent = state.amount < 0.05 ? "—" : fmtTokens(t.out);
          if (row === "rate") cell.textContent = fmtRate(state.amount < 0.05 ? t.rate1 : t.exec);
          if (row === "slip") cell.textContent = fmtPct(state.amount < 0.05 ? 0 : t.slip);
          if (row === "peg") cell.textContent = fmtPct(t.rate1 - 1);
        });
      });
    }
  }

  function renderUI() {
    const active = document.activeElement;
    function setNum(id, value, digits) {
      const el = document.getElementById(id);
      if (el !== active) el.value = fmtInput(value, digits);
    }
    setNum("a-input", state.A, 1);
    setNum("x0-input", state.x0, 4);
    setNum("y0-input", state.x0, 4);
    setNum("d-input", state.D, 4);
    setNum("swap-input", state.amount, 4);
    setNum("peg-input", state.peg, 5);
    document.getElementById("a-slider").value = state.A;
    document.getElementById("x0-slider").value = state.x0;
    const max = swapMax();
    const swapSlider = document.getElementById("swap-slider");
    swapSlider.max = String(max);
    swapSlider.value = String(Math.min(state.amount, max));
    document.getElementById("swap-min").textContent = "0";
    document.getElementById("swap-max").textContent = fmtTokens(max);
    document.getElementById("dir-sell").setAttribute("aria-pressed", state.direction === "sell" ? "true" : "false");
    document.getElementById("dir-buy").setAttribute("aria-pressed", state.direction === "buy" ? "true" : "false");
    document.getElementById("compare").checked = state.compare;
    document.querySelectorAll("[data-preset]").forEach(function (btn) {
      btn.setAttribute("aria-pressed", btn.getAttribute("data-preset") === state.preset ? "true" : "false");
    });
    document.querySelectorAll("[data-peg]").forEach(function (btn) {
      const v = parseFloat(btn.getAttribute("data-peg"));
      btn.setAttribute("aria-pressed", Math.abs(state.peg - v) < 1e-8 ? "true" : "false");
    });
    document.getElementById("a-read").textContent = fmtInput(state.A, 1);
    document.getElementById("d-read").textContent = fmtTokens(state.D);
  }

  let raf = 0;
  let plotted = false;

  function renderPlots() {
    if (!window.Plotly) return;
    const p = pool();
    try {
      draw2D(p);
      plotted = true;
      document.getElementById("plot-fallback").hidden = true;
    } catch (err) {
      const fb = document.getElementById("plot-fallback");
      fb.hidden = false;
      fb.textContent = "The chart could not be drawn (" + (err && err.message ? err.message : "Plotly error") + "). The figures above still follow Eq. (4.40).";
    }
  }

  function schedule() {
    const p = pool();
    renderUI();
    renderReadout(p);
    if (!window.Plotly) return;
    if (raf) return;
    raf = requestAnimationFrame(function () {
      raf = 0;
      renderPlots();
    });
  }

  function clearPreset() { state.preset = null; }

  function setA(v) {
    if (!Number.isFinite(v)) return;
    state.A = Math.min(500, Math.max(1, v));
    clearPreset();
    schedule();
  }

  function setX0(v) {
    if (!Number.isFinite(v)) return;
    state.x0 = Math.min(20000, Math.max(50, v));
    state.D = state.x0 * 2;
    if (state.guide === "weekday" && Math.abs(state.D - THESIS_D) > 0.2) state.guide = null;
    clampAmount();
    clearPreset();
    schedule();
  }

  function setD(v) {
    if (!Number.isFinite(v)) return;
    state.D = Math.min(40000, Math.max(100, v));
    state.x0 = state.D / 2;
    if (state.guide === "weekday" && Math.abs(state.D - THESIS_D) > 0.2) state.guide = null;
    clampAmount();
    clearPreset();
    schedule();
  }

  function setAmount(v) {
    if (!Number.isFinite(v)) return;
    state.amount = Math.max(0, v);
    clampAmount();
    clearPreset();
    schedule();
  }

  function setDirection(dir) {
    state.direction = dir;
    clampAmount();
    clearPreset();
    schedule();
  }

  function applyPreset(name) {
    state.A = 25;
    state.D = THESIS_D;
    state.x0 = THESIS_D / 2;
    state.direction = "sell";
    state.amount = 0;
    state.compare = false;
    state.guide = null;
    state.preset = name;
    if (name === "balance") state.peg = PEG_BCF;
    if (name === "weekday") {
      state.direction = "sell";
      state.amount = 3240.7 - THESIS_D / 2;
      state.guide = "weekday";
    } else if (name === "corner") {
      state.direction = "buy";
      state.amount = THESIS_D / 2 - 0.1;
      state.guide = "corner";
    } else if (name === "compare") {
      state.direction = "sell";
      state.amount = 1200;
      state.compare = true;
      state.guide = "compare";
    }
    schedule();
  }

  function bind() {
    const on = function (id, fn) {
      document.getElementById(id).addEventListener("input", fn);
    };
    on("a-slider", function (e) { setA(parseFloat(e.target.value)); });
    on("a-input", function (e) { setA(parseFloat(e.target.value)); });
    on("x0-slider", function (e) { setX0(parseFloat(e.target.value)); });
    on("x0-input", function (e) { setX0(parseFloat(e.target.value)); });
    on("y0-input", function (e) { setX0(parseFloat(e.target.value)); });
    on("d-input", function (e) { setD(parseFloat(e.target.value)); });
    on("swap-slider", function (e) { setAmount(parseFloat(e.target.value)); });
    on("swap-input", function (e) { setAmount(parseFloat(e.target.value)); });
    on("peg-input", function (e) {
      const v = parseFloat(e.target.value);
      if (!Number.isFinite(v) || v <= 0) return;
      state.peg = v;
      clearPreset();
      schedule();
    });
    document.getElementById("dir-sell").addEventListener("click", function () { setDirection("sell"); });
    document.getElementById("dir-buy").addEventListener("click", function () { setDirection("buy"); });
    document.getElementById("compare").addEventListener("change", function (e) {
      state.compare = e.target.checked;
      if (!state.compare && state.guide === "compare") state.guide = null;
      clearPreset();
      schedule();
    });
    document.querySelectorAll("[data-preset]").forEach(function (btn) {
      btn.addEventListener("click", function () { applyPreset(btn.getAttribute("data-preset")); });
    });
    document.querySelectorAll("[data-peg]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        state.peg = parseFloat(btn.getAttribute("data-peg"));
        clearPreset();
        schedule();
      });
    });
    window.addEventListener("resize", function () {
      if (!window.Plotly || !plotted) return;
      Plotly.Plots.resize("plot2d");
    });
  }

  function init() {
    bind();
    if (!window.Plotly) {
      const fb = document.getElementById("plot-fallback");
      fb.hidden = false;
      fb.textContent = "The chart library did not load. The swap figures still follow Eq. (4.40).";
    }
    schedule();
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
