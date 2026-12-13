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
