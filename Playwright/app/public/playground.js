const $ = sel => document.querySelector(sel);

// ---- form: Submit is enabled only once terms are accepted ------------------
$('#terms').addEventListener('change', e => { $('#submit-form').disabled = !e.target.checked; });
$('#submit-form').addEventListener('click', () => {
  const plan = document.querySelector('input[name=plan]:checked').value;
  $('#form-result').textContent =
    `Submitted: ${$('#full-name').value} / ${$('#country').value || '-'} / ${plan} / ${$('#start-date').value || '-'}`;
});

// ---- timing ----------------------------------------------------------------
$('#load-data').addEventListener('click', async () => {
  $('#data-result').textContent = 'Loading…';
  const { message } = await (await fetch('/api/slow?ms=1500')).json();
  $('#data-result').textContent = message;
});
setTimeout(() => $('#late-button').classList.remove('hidden'), 2000);
$('#toast-button').addEventListener('click', () => {
  $('#toast').classList.remove('hidden');
  setTimeout(() => $('#toast').classList.add('hidden'), 3000);
});
const tick = () => {
  const now = new Date();
  $('#clock').dateTime = now.toISOString();
  $('#clock').textContent = now.toISOString().slice(0, 19).replace('T', ' ');
};
tick();
setInterval(tick, 1000);

// ---- mouse & keyboard ------------------------------------------------------
$('#dbl').addEventListener('dblclick', () => { $('#dbl-result').textContent = 'Double-clicked'; });
$('#ctx').addEventListener('contextmenu', e => { e.preventDefault(); $('#ctx-result').textContent = 'Context menu'; });
$('#keys').addEventListener('keydown', e => {
  const mods = ['Control', 'Shift', 'Alt', 'Meta'].filter(m => e.getModifierState(m) && m !== e.key);
  $('#last-key').textContent = [...mods, e.key].join('+');
});
document.querySelectorAll('[draggable]').forEach(card =>
  card.addEventListener('dragstart', e => e.dataTransfer.setData('text/plain', card.id)));
for (const col of [$('#backlog'), $('#done-column')]) {
  col.addEventListener('dragover', e => e.preventDefault());
  col.addEventListener('drop', e => {
    e.preventDefault();
    col.append(document.getElementById(e.dataTransfer.getData('text/plain')));
  });
}

// ---- files -----------------------------------------------------------------
$('#upload').addEventListener('change', e => {
  $('#upload-list').replaceChildren(...[...e.target.files].map(f =>
    Object.assign(document.createElement('li'), { textContent: `${f.name} (${f.size} bytes)` })));
});
$('#download').addEventListener('click', () => {
  const blob = new Blob(['name,done\nWrite a first test,false\n'], { type: 'text/csv' });
  const a = Object.assign(document.createElement('a'), { href: URL.createObjectURL(blob), download: 'report.csv' });
  a.click();
});

// ---- dialogs ---------------------------------------------------------------
$('#alert-btn').addEventListener('click', () => { alert('Heads up!'); $('#dialog-result').textContent = 'Alert dismissed'; });
$('#confirm-btn').addEventListener('click', () => {
  $('#dialog-result').textContent = confirm('Really delete your account?') ? 'Account deleted' : 'Deletion cancelled';
});
$('#prompt-btn').addEventListener('click', () => {
  const name = prompt('New name?', 'untitled');
  $('#dialog-result').textContent = name === null ? 'Rename cancelled' : `Renamed to ${name}`;
});

// ---- shadow DOM ------------------------------------------------------------
customElements.define('user-card', class extends HTMLElement {
  connectedCallback() {
    const root = this.attachShadow({ mode: 'open' });
    root.innerHTML = `<strong>${this.getAttribute('name')}</strong>
      <button>Follow</button> <span class="state"></span>`;
    root.querySelector('button').addEventListener('click', () => {
      root.querySelector('.state').textContent = 'Following';
    });
  }
});

// ---- table -----------------------------------------------------------------
document.querySelectorAll('tbody tr').forEach(tr => tr.querySelector('button').addEventListener('click', () => {
  $('#table-result').textContent = `Editing ${tr.cells[0].textContent}`;
}));

// ---- environment -----------------------------------------------------------
const env = () => {
  document.querySelector('[data-testid=viewport]').textContent = `Viewport: ${innerWidth}x${innerHeight}`;
  document.querySelector('[data-testid=locale]').textContent =
    `Locale: ${navigator.language}, ${new Intl.NumberFormat().format(1234567.89)}`;
  document.querySelector('[data-testid=color-scheme]').textContent =
    `Scheme: ${matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'}`;
};
env();
addEventListener('resize', env);
$('#locate').addEventListener('click', () => navigator.geolocation.getCurrentPosition(
  p => { document.querySelector('[data-testid=position]').textContent = `Lat ${p.coords.latitude}, Lon ${p.coords.longitude}`; },
  e => { document.querySelector('[data-testid=position]').textContent = `Location error: ${e.message}`; },
));
