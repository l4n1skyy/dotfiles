// Puts my styles on the page. The CSS is re-read every few seconds, so a
// theme switch (skyyapptheme rewrites palette.css) shows without a reload.
const app = location.hostname === 'calendar.google.com' ? 'calendar' : 'todoist';
const files = ['palette.css', 'pixel.css', `${app}.css`];
const style = document.createElement('style');
style.id = 'skyyskin';
let last = '';

async function load() {
  try {
    const parts = await Promise.all(files.map(async (file) => {
      const reply = await fetch(chrome.runtime.getURL(file), { cache: 'no-store' });
      return reply.text();
    }));
    const css = parts.join('\n');
    if (css !== last) style.textContent = last = css;
    // last in the document, so it comes after the page's own styles
    const root = document.documentElement;
    if (root.lastElementChild !== style) root.append(style);
  } catch {
    // the extension was reloaded: this page keeps the look it has
  }
}

load();
document.addEventListener('DOMContentLoaded', load);
setInterval(load, 3000);

// Calendar is week view only: any other view (a stray d or m key, an old
// default) goes back to the week of the same date.
if (app === 'calendar') {
  const other = /\/r\/(day|month|year|agenda|customday|customweek)(?=\/|$)/;
  setInterval(() => {
    if (other.test(location.pathname)) {
      location.replace(location.pathname.replace(other, '/r/week') + location.search);
    }
  }, 400);
}
