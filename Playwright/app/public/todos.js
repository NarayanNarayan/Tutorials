const list = document.querySelector('.todo-list');
const input = document.getElementById('new-todo');
const error = document.getElementById('todo-error');
const loading = document.getElementById('loading');
const count = document.querySelector('[data-testid="todo-count"]');
let todos = [];
let filter = 'all';

const api = async (method, url, data) => {
  const res = await fetch(url, {
    method,
    headers: data ? { 'Content-Type': 'application/json' } : {},
    body: data ? JSON.stringify(data) : undefined,
  });
  if (!res.ok) throw new Error((await res.json().catch(() => ({}))).error ?? `HTTP ${res.status}`);
  return res.status === 204 ? null : res.json();
};

function render() {
  const visible = todos.filter(t =>
    filter === 'all' || (filter === 'completed' && t.done) || (filter === 'active' && !t.done));
  list.replaceChildren(...visible.map(t => {
    const li = document.createElement('li');
    li.className = t.done ? 'completed' : '';
    li.dataset.id = t.id;
    const box = Object.assign(document.createElement('input'), { type: 'checkbox', checked: t.done });
    box.setAttribute('aria-label', `Toggle ${t.title}`);
    box.addEventListener('change', () => update(t, { done: box.checked }));
    const span = Object.assign(document.createElement('span'), { textContent: t.title });
    const del = Object.assign(document.createElement('button'), { textContent: 'Delete' });
    del.setAttribute('aria-label', `Delete ${t.title}`);
    del.addEventListener('click', () => remove(t));
    li.append(box, span, del);
    return li;
  }));
  const left = todos.filter(t => !t.done).length;
  count.textContent = `${left} ${left === 1 ? 'item' : 'items'} left`;
}

const guard = fn => async (...args) => {
  error.textContent = '';
  try { await fn(...args); } catch (e) { error.textContent = `Something went wrong: ${e.message}`; }
  render();
};

const load = guard(async () => {
  try { todos = await api('GET', '/api/todos'); } finally { loading.classList.add('hidden'); }
});
const add = guard(async title => { todos.push(await api('POST', '/api/todos', { title })); });
const update = guard(async (t, patch) => { Object.assign(t, await api('PATCH', `/api/todos/${t.id}`, patch)); });
const remove = guard(async t => { await api('DELETE', `/api/todos/${t.id}`); todos = todos.filter(x => x !== t); });

document.getElementById('new-todo-form').addEventListener('submit', e => {
  e.preventDefault();
  const title = input.value;
  input.value = '';
  add(title);
});
document.querySelectorAll('[data-filter]').forEach(btn => btn.addEventListener('click', () => {
  filter = btn.dataset.filter;
  document.querySelectorAll('[data-filter]').forEach(b => b.setAttribute('aria-pressed', String(b === btn)));
  render();
}));
document.getElementById('clear-completed').addEventListener('click', guard(async () => {
  for (const t of todos.filter(t => t.done)) await api('DELETE', `/api/todos/${t.id}`);
  todos = todos.filter(t => !t.done);
}));

load();
