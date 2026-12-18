// Added to every page by `gleam dev` (dev/amks_vanner_website_dev/server.gleam), never
// to dist/. Reloads the page after each build, keeping the scroll position,
// and shows a failed build's message over the page.

const scrollKey = "gleam-dev-scroll";

const saved = sessionStorage.getItem(scrollKey);
if (saved) {
  sessionStorage.removeItem(scrollKey);
  const { x, y } = JSON.parse(saved);
  // After images have loaded, so the page has its full height.
  window.addEventListener("load", () => window.scrollTo(x, y));
}

// EventSource reconnects by itself when the server restarts.
const events = new EventSource("/__dev/events");

events.addEventListener("reload", () => {
  sessionStorage.setItem(
    scrollKey,
    JSON.stringify({ x: window.scrollX, y: window.scrollY }),
  );
  window.location.reload();
});

events.addEventListener("build-error", (event) => showError(event.data));

function showError(message) {
  document.querySelector("dialog[data-gleam-dev]")?.remove();

  const dialog = document.createElement("dialog");
  dialog.setAttribute("data-gleam-dev", "");
  dialog.style.cssText = `
    max-width: min(60rem, 90vw); max-height: 80vh; margin: auto; padding: 0;
    border: 0; border-radius: 8px; background: #1a1a1a; color: #f3f4f6;
    font: 14px/1.5 ui-monospace, monospace;
  `;

  const header = document.createElement("p");
  header.textContent = "The build failed. Fix it and save; this closes on the next build.";
  header.style.cssText = "margin: 0; padding: 12px 16px; background: #b2292e; color: #fff;";

  const output = document.createElement("pre");
  output.textContent = message;
  output.style.cssText = "margin: 0; padding: 16px; overflow: auto; white-space: pre-wrap;";

  dialog.append(header, output);
  dialog.addEventListener("click", (event) => {
    if (event.target === dialog) dialog.close();
  });
  dialog.addEventListener("close", () => dialog.remove());
  document.body.append(dialog);
  dialog.showModal();
}
