(function () {
  const drawer = document.getElementById("drawer");
  const titleEl = document.getElementById("drawer-title");
  const codeEl = document.getElementById("drawer-code");
  const downloadEl = document.getElementById("drawer-download");
  let lastFocus = null;

  function escapeHtml(s) {
    return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
  }

  function highlightLine(line) {
    const esc = escapeHtml(line);
    if (/^\s*\*/.test(line)) return '<span class="tok-c">' + esc + "</span>";
    if (/^\s*\$/.test(line)) return '<span class="tok-d">' + esc + "</span>";
    return esc.replace(/'[^'\n]*'|"[^"\n]*"/g, function (m) {
      return '<span class="tok-s">' + m + "</span>";
    });
  }

  function renderCode(text) {
    const lines = text.replace(/\r\n/g, "\n").replace(/\r/g, "\n").split("\n");
    codeEl.innerHTML = lines.map(function (line) {
      return '<span class="line"><span class="src">' + highlightLine(line) + "</span></span>";
    }).join("");
  }

  function openDrawer(href, name) {
    lastFocus = document.activeElement;
    titleEl.textContent = name;
    downloadEl.href = href;
    downloadEl.setAttribute("download", name);
    codeEl.innerHTML = '<span class="line">Loading…</span>';
    drawer.hidden = false;
    document.body.style.overflow = "hidden";
    drawer.querySelector(".drawer-bar [data-close]").focus();
    fetch(href)
      .then(function (res) {
        if (!res.ok) throw new Error(String(res.status));
        return res.text();
      })
      .then(renderCode)
      .catch(function () {
        codeEl.innerHTML = '<span class="line">This file could not be loaded. Use Download.</span>';
      });
  }

  function closeDrawer() {
    drawer.hidden = true;
    document.body.style.overflow = "";
    if (lastFocus && typeof lastFocus.focus === "function") lastFocus.focus();
  }

  document.querySelectorAll("[data-preview]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      openDrawer(btn.getAttribute("data-preview"), btn.getAttribute("data-name"));
    });
  });

  drawer.addEventListener("click", function (event) {
    if (event.target.closest("[data-close]")) closeDrawer();
  });

  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape" && !drawer.hidden) closeDrawer();
  });

  async function copyText(text, button) {
    const previous = button.textContent;
    try {
      await navigator.clipboard.writeText(text);
      button.textContent = "Copied";
    } catch (err) {
      try {
        const area = document.createElement("textarea");
        area.value = text;
        area.setAttribute("readonly", "");
        area.style.position = "absolute";
        area.style.left = "-9999px";
        document.body.appendChild(area);
        area.select();
        document.execCommand("copy");
        area.remove();
        button.textContent = "Copied";
      } catch (err2) {
        button.textContent = "Copy failed";
      }
    }
    setTimeout(function () { button.textContent = previous; }, 1600);
  }

  document.querySelectorAll("[data-copy]").forEach(function (btn) {
    btn.addEventListener("click", function () {
      const id = btn.getAttribute("data-copy");
      const node = document.getElementById(id);
      if (node) copyText(node.textContent.trim(), btn);
    });
  });
})();
