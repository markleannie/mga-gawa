(() => {
  "use strict";

  const MOD64 = 1n << 64n;
  const MASK64 = MOD64 - 1n;
  const SIGN64 = 1n << 63n;
  const PREFIX = { 2: "b", 8: "o", 10: "", 16: "x" };
  const MAX_DIGITS = { 2: 64, 8: 22, 10: 20, 16: 16 };
  const MAX_SHIFT = 512;
  const SHIFT_OPS = new Set(["<<", ">>"]);
  const UNARY_OPS = new Set(["NOT"]);

  const state = {
    base: 16,
    current: 0n,
    entry: "",
    acc: null,
    pendingOp: null,
    lastOp: null,
    lastArg: 0n,
    err: false,
  };

  const $ = (id) => document.getElementById(id);

  const el = {
    display: document.querySelector(".display"),
    err: $("err"),
    shift: $("shift"),
    bits: $("bits"),
    out: { 16: $("out-hex"), 10: $("out-dec"), 8: $("out-oct"), 2: $("out-bin") },
  };

  const rows = Array.from(document.querySelectorAll(".disp-row"));
  const baseBtns = Array.from(document.querySelectorAll("[data-base-btn]"));
  const bitCells = [];

  function toSigned(v) {
    return (v & SIGN64) !== 0n ? v - MOD64 : v;
  }

  function format(v, base) {
    return v.toString(base).toUpperCase();
  }

  function parseEntry() {
    const s = state.entry === "" ? "0" : state.entry;
    return BigInt("0" + PREFIX[state.base] + s) & MASK64;
  }

  function digitValue(ch) {
    const v = parseInt(ch, 16);
    if (Number.isNaN(v)) return -1;
    if (state.base === 2) return v < 2 ? v : -1;
    if (state.base === 8) return v < 8 ? v : -1;
    return v;
  }

  function shiftAmount() {
    let n = parseInt(el.shift.value, 10);
    if (!Number.isFinite(n) || n < 0) n = 0;
    return BigInt(n > MAX_SHIFT ? MAX_SHIFT : n);
  }

  function operandFor(op) {
    return SHIFT_OPS.has(op) ? shiftAmount() : state.current;
  }

  function compute(a, op, b) {
    switch (op) {
      case "+": return (a + b) & MASK64;
      case "-": return (a - b) & MASK64;
      case "*": return (a * b) & MASK64;
      case "/": return b === 0n ? null : (a / b) & MASK64;
      case "%": return b === 0n ? null : (a % b) & MASK64;
      case "AND": return a & b;
      case "OR": return a | b;
      case "XOR": return a ^ b;
      case "NOT": return ~a & MASK64;
      case "NAND": return ~(a & b) & MASK64;
      case "NOR": return ~(a | b) & MASK64;
      case "XNOR": return ~(a ^ b) & MASK64;
      case "<<": return (a << b) & MASK64;
      case ">>": return (toSigned(a) >> b) & MASK64;
      default: return null;
    }
  }

  function raiseError() {
    state.err = true;
    state.entry = "";
    render();
  }

  function recover() {
    state.err = false;
    state.entry = "";
    state.lastOp = null;
    state.current = state.acc !== null && state.pendingOp !== null ? state.acc : 0n;
  }

  function pressDigit(ch) {
    if (state.err) recover();
    if (digitValue(ch) < 0) return;
    if (state.entry === "" || state.entry === "0") {
      state.entry = ch === "0" ? "0" : ch;
    } else {
      if (state.entry.length >= MAX_DIGITS[state.base]) return;
      state.entry += ch;
    }
    state.lastOp = null;
    state.current = parseEntry();
    render();
  }

  function pressOp(op) {
    if (state.err) return;

    if (UNARY_OPS.has(op)) {
      state.current = compute(state.current, op, 0n) & MASK64;
      state.entry = "";
      state.lastOp = null;
      render();
      return;
    }

    if (state.pendingOp !== null && state.acc !== null) {
      const r = compute(state.acc, state.pendingOp, operandFor(state.pendingOp));
      if (r === null) return raiseError();
      state.acc = r;
      state.current = r;
    } else {
      state.acc = state.current;
    }

    state.pendingOp = op;
    state.entry = "";
    state.lastOp = null;
    render();
  }

  function pressEq() {
    if (state.err) return;

    let op;
    let arg;

    if (state.pendingOp !== null) {
      op = state.pendingOp;
      arg = operandFor(op);
    } else if (state.lastOp !== null) {
      op = state.lastOp;
      arg = state.lastArg;
      state.acc = state.current;
    } else {
      return;
    }

    const r = compute(state.acc, op, arg);
    if (r === null) return raiseError();

    state.current = r;
    state.pendingOp = null;
    state.lastOp = op;
    state.lastArg = arg;
    state.entry = "";
    render();
  }

  function pressBack() {
    if (state.err) {
      clearAll();
      return;
    }
    if (state.entry === "") return;
    state.entry = state.entry.slice(0, -1);
    state.lastOp = null;
    if (state.entry === "") {
      state.current = state.acc !== null && state.pendingOp !== null ? state.acc : 0n;
    } else {
      state.current = parseEntry();
    }
    render();
  }

  function pressSign() {
    if (state.err) recover();
    state.current = -toSigned(state.current) & MASK64;
    state.entry = "";
    state.lastOp = null;
    render();
  }

  function setBase(base) {
    state.base = base;
    if (state.entry !== "") state.entry = format(state.current, base);
    render();
  }

  function clearAll() {
    state.current = 0n;
    state.entry = "";
    state.acc = null;
    state.pendingOp = null;
    state.lastOp = null;
    state.lastArg = 0n;
    state.err = false;
    render();
  }

  function setBit(pos, on) {
    const bit = 1n << BigInt(pos);
    state.current = on ? (state.current | bit) & MASK64 : (state.current & ~bit) & MASK64;
    state.entry = "";
    state.lastOp = null;
    state.err = false;
    render();
  }

  function bitAt(pos) {
    return (state.current >> BigInt(pos)) & 1n;
  }

  function renderBits() {
    for (let i = 0; i < 64; i++) {
      const on = bitAt(i) === 1n;
      bitCells[i].textContent = on ? "1" : "0";
      bitCells[i].classList.toggle("on", on);
    }
  }

  function render() {
    const v = state.current;

    el.out[16].textContent = format(v, 16);
    el.out[10].textContent = format(v, 10);
    el.out[8].textContent = format(v, 8);

    let bin = format(v, 2);
    let lead = "";
    if (bin.length > 32) {
      bin = bin.slice(-32);
      lead = "\u2026";
    }
    bin = bin.padStart(Math.ceil(bin.length / 4) * 4, "0");
    el.out[2].textContent = lead + bin.replace(/(.{4})(?=.)/g, "$1 ");

    for (const row of rows) {
      row.classList.toggle("active", Number(row.dataset.row) === state.base);
    }
    for (const b of baseBtns) {
      b.classList.toggle("active", Number(b.dataset.baseBtn) === state.base);
    }

    el.err.hidden = !state.err;
    el.display.classList.toggle("is-err", state.err);

    renderBits();
  }

  function buildBits() {
    const frag = document.createDocumentFragment();
    for (let i = 63; i >= 0; i--) {
      const b = document.createElement("button");
      b.type = "button";
      b.className = "bit";
      b.dataset.bit = String(i);
      frag.appendChild(b);
      bitCells[i] = b;
    }
    el.bits.appendChild(frag);
  }

  function onAction(action) {
    if (action === "clear") clearAll();
    else if (action === "back") pressBack();
    else if (action === "sign") pressSign();
    else if (action === "eq") pressEq();
  }

  document.addEventListener("click", (e) => {
    const t = e.target.closest("button");
    if (!t) return;

    if (t.dataset.digit !== undefined) pressDigit(t.dataset.digit);
    else if (t.dataset.op !== undefined) pressOp(t.dataset.op);
    else if (t.dataset.baseBtn !== undefined) setBase(Number(t.dataset.baseBtn));
    else if (t.dataset.act !== undefined) onAction(t.dataset.act);
    else if (t.dataset.bit !== undefined) setBit(Number(t.dataset.bit), bitAt(Number(t.dataset.bit)) === 0n);
  });

  let painting = null;

  el.bits.addEventListener("pointerdown", (e) => {
    const cell = e.target.closest(".bit");
    if (!cell) return;
    e.preventDefault();
    const pos = Number(cell.dataset.bit);
    painting = bitAt(pos) === 0n;
    setBit(pos, painting);
  });

  el.bits.addEventListener("pointerover", (e) => {
    if (painting === null) return;
    const cell = e.target.closest(".bit");
    if (!cell) return;
    setBit(Number(cell.dataset.bit), painting);
  });

  const stopPainting = () => { painting = null; };
  window.addEventListener("pointerup", stopPainting);
  window.addEventListener("pointercancel", stopPainting);

  el.shift.addEventListener("change", () => {
    const n = shiftAmount();
    el.shift.value = n.toString();
  });

  const KEY_OPS = {
    "+": "+", "-": "-", "*": "*", "/": "/", "%": "%",
    "&": "AND", "|": "OR", "^": "XOR", "~": "NOT",
    "<": "<<", ">": ">>",
  };

  window.addEventListener("keydown", (e) => {
    if (e.ctrlKey || e.metaKey || e.altKey) return;
    if (e.target instanceof HTMLInputElement) return;

    const k = e.key;

    if (/^[0-9a-fA-F]$/.test(k)) {
      pressDigit(k.toUpperCase());
      e.preventDefault();
      return;
    }

    if (k in KEY_OPS) {
      pressOp(KEY_OPS[k]);
      e.preventDefault();
      return;
    }

    if (k === "Enter" || k === "=") {
      pressEq();
      e.preventDefault();
    } else if (k === "Backspace" || k === "Delete") {
      pressBack();
      e.preventDefault();
    } else if (k === "Escape") {
      clearAll();
      e.preventDefault();
    }
  });

  buildBits();
  render();
})();
