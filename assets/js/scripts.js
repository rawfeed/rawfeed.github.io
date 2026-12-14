const brandWord = /(?<![\p{L}\p{N}_])RAWFeed(?![\p{L}\p{N}_])/u;
const brandText = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT, {
  acceptNode(node) {
    const excluded = node.parentElement.closest(
      '.brand-word, a, pre, code, kbd, samp, script, style, svg, math, form, button, select, textarea, [hidden]'
    );
    return !excluded && brandWord.test(node.data)
      ? NodeFilter.FILTER_ACCEPT
      : NodeFilter.FILTER_REJECT;
  },
});

const brandNodes = [];
while (brandText.nextNode()) brandNodes.push(brandText.currentNode);

for (const node of brandNodes) {
  const parts = node.data.split(brandWord);
  const fragment = document.createDocumentFragment();
  fragment.append(parts[0]);

  for (const text of parts.slice(1)) {
    const word = document.createElement('span');
    word.className = 'brand-word';
    word.textContent = 'RAWFeed';
    fragment.append(word, text);
  }

  node.replaceWith(fragment);
}

document.querySelectorAll('.prose table').forEach(table => {
  if (table.closest('pre')) return;
  const wrapper = document.createElement('div');
  wrapper.className = 'table-scroll';
  table.before(wrapper);
  wrapper.append(table);
  if (wrapper.scrollWidth > wrapper.clientWidth) {
    wrapper.tabIndex = 0;
    wrapper.setAttribute('role', 'region');
    wrapper.setAttribute('aria-label', 'Scrollable table');
  }
});

document.querySelectorAll('.prose pre').forEach(pre => {
  pre.tabIndex = 0;
  if (!navigator.clipboard) return;

  const wrapper = document.createElement('div');
  wrapper.className = 'code-block';
  const button = document.createElement('button');
  button.type = 'button';
  button.className = 'copy-button';
  button.textContent = 'Copy code';
  button.setAttribute('aria-live', 'polite');

  let reset;
  button.addEventListener('click', async () => {
    clearTimeout(reset);
    try {
      await navigator.clipboard.writeText((pre.querySelector('code') || pre).textContent);
      button.textContent = 'Copied';
    } catch {
      button.textContent = 'Copy failed';
    }
    reset = setTimeout(() => { button.textContent = 'Copy code'; }, 2000);
  });

  pre.before(wrapper);
  wrapper.append(button, pre);
});
document.querySelectorAll('.theme-toggle').forEach(button => {
  const syncTheme = () => {
    const dark = document.documentElement.dataset.theme === 'dark';
    button.setAttribute('aria-pressed', String(dark));
    button.querySelector('.theme-label').textContent = dark ? 'light' : 'dark';
  };
  syncTheme();
  button.addEventListener('click', () => {
  const theme = document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark';
  document.documentElement.dataset.theme = theme;
  try { localStorage.setItem('theme', theme); } catch {}
  syncTheme();
  });
});
