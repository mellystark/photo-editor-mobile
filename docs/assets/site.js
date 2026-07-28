(() => {
  "use strict";
  const c = window.ANALOG_LAB_CONFIG || {};
  const username = String(c.githubUsername || "").trim();
  const email = String(c.supportEmail || "").trim();
  const repo = String(c.repositoryName || "analog-lab").trim();
  const hasUser = username && username !== "GITHUB_KULLANICI_ADINIZ";
  const hasEmail = email && email !== "DESTEK_EPOSTANIZ";
  const base = hasUser ? `https://${username}.github.io/${repo}` : ".";
  document.querySelectorAll("[data-app-name]").forEach(e => e.textContent = c.appName || "Analog Lab");
  document.querySelectorAll("[data-package-name]").forEach(e => e.textContent = c.packageName || "com.melikecakmakoglu.analog_lab");
  document.querySelectorAll("[data-last-updated]").forEach(e => e.textContent = c.lastUpdated || "28 Temmuz 2026");
  document.querySelectorAll("[data-home-link]").forEach(e => e.href = `${base}/index.html`);
  document.querySelectorAll("[data-privacy-link]").forEach(e => e.href = `${base}/privacy-policy.html`);
  document.querySelectorAll("[data-support-link]").forEach(e => e.href = `${base}/support.html`);
  document.querySelectorAll("[data-support-email]").forEach(e => {
    e.textContent = hasEmail ? email : "Destek e-postası ayarlanmamış";
    if (e.tagName === "A") {
      e.href = hasEmail ? `mailto:${email}?subject=${encodeURIComponent("Analog Lab Destek Talebi")}` : "#";
      if (!hasEmail) { e.setAttribute("aria-disabled", "true"); e.addEventListener("click", x => x.preventDefault()); }
    }
  });
  const warning = document.querySelector("[data-config-warning]");
  if (warning && (!hasUser || !hasEmail)) warning.hidden = false;
})();
