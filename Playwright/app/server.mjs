// Sample app for the tutorial. Zero dependencies: `node app/server.mjs`.
//
// Pages:   /  /login  /dashboard  /todos  /playground
// API:     GET/POST /api/todos   PATCH/DELETE /api/todos/:id   POST /api/reset
//          POST /api/login   POST /api/logout   GET /api/me   GET /api/slow
//
// State is kept per session cookie (`sid`), so every Playwright browser context —
// and every test — starts with its own fresh todo list. Parallel tests never collide.

import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { randomUUID } from 'node:crypto';
import { extname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const PORT = Number(process.env.PORT ?? 3100);
const PUBLIC = fileURLToPath(new URL('./public/', import.meta.url));

const USERS = { demo: 'secret', admin: 'admin123' };
const seed = () => [
  { id: 1, title: 'Read the Playwright docs', done: true },
  { id: 2, title: 'Write a first test', done: false },
];

/** sid -> { user: string|null, todos: Todo[], nextId: number } */
const sessions = new Map();

function session(req, res) {
  const sid = /(?:^|;\s*)sid=([^;]+)/.exec(req.headers.cookie ?? '')?.[1];
  if (sid && sessions.has(sid)) return sessions.get(sid);
  const id = randomUUID();
  const s = { user: null, todos: seed(), nextId: 3 };
  sessions.set(id, s);
  res.setHeader('Set-Cookie', `sid=${id}; Path=/; HttpOnly; SameSite=Lax`);
  return s;
}

const json = (res, status, body) => {
  res.writeHead(status, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(body));
};

async function body(req) {
  let raw = '';
  for await (const chunk of req) raw += chunk;
  if (!raw) return {};
  if (req.headers['content-type']?.includes('application/json')) return JSON.parse(raw);
  return Object.fromEntries(new URLSearchParams(raw));
}

const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css' };
const PAGES = { '/': 'index.html', '/login': 'login.html', '/dashboard': 'dashboard.html',
                '/todos': 'todos.html', '/playground': 'playground.html', '/frame': 'frame.html' };

async function serveFile(res, file) {
  try {
    const data = await readFile(join(PUBLIC, file));
    res.writeHead(200, { 'Content-Type': TYPES[extname(file)] ?? 'application/octet-stream' });
    res.end(data);
  } catch {
    res.writeHead(404, { 'Content-Type': 'text/plain' });
    res.end('Not found');
  }
}

const server = createServer(async (req, res) => {
  const url = new URL(req.url, `http://${req.headers.host}`);
  const path = url.pathname;
  const s = session(req, res);

  try {
    // ---- auth ----------------------------------------------------------------
    if (path === '/api/login' && req.method === 'POST') {
      const { username, password } = await body(req);
      if (USERS[username] && USERS[username] === password) {
        s.user = username;
        return json(res, 200, { user: username });
      }
      return json(res, 401, { error: 'Invalid username or password' });
    }
    if (path === '/api/logout' && req.method === 'POST') {
      s.user = null;
      return json(res, 200, { ok: true });
    }
    if (path === '/api/me') {
      return s.user ? json(res, 200, { user: s.user }) : json(res, 401, { error: 'Not signed in' });
    }
    if (path === '/dashboard' && !s.user) {
      res.writeHead(302, { Location: '/login?next=/dashboard' });
      return res.end();
    }

    // ---- todos ---------------------------------------------------------------
    if (path === '/api/todos' && req.method === 'GET') return json(res, 200, s.todos);
    if (path === '/api/todos' && req.method === 'POST') {
      const { title } = await body(req);
      if (typeof title !== 'string' || !title.trim()) {
        return json(res, 400, { error: 'title is required' });
      }
      const todo = { id: s.nextId++, title: title.trim(), done: false };
      s.todos.push(todo);
      return json(res, 201, todo);
    }
    const m = /^\/api\/todos\/(\d+)$/.exec(path);
    if (m) {
      const todo = s.todos.find(t => t.id === Number(m[1]));
      if (!todo) return json(res, 404, { error: 'Not found' });
      if (req.method === 'PATCH') {
        Object.assign(todo, await body(req));
        return json(res, 200, todo);
      }
      if (req.method === 'DELETE') {
        s.todos = s.todos.filter(t => t !== todo);
        res.writeHead(204);
        return res.end();
      }
    }
    if (path === '/api/reset' && req.method === 'POST') {
      s.todos = seed();
      s.nextId = 3;
      return json(res, 200, s.todos);
    }

    // ---- deliberately slow endpoint, for the auto-waiting section ------------
    if (path === '/api/slow') {
      const ms = Math.min(Number(url.searchParams.get('ms') ?? 1500), 10_000);
      await new Promise(r => setTimeout(r, ms));
      return json(res, 200, { message: `Loaded after ${ms} ms` });
    }

    // ---- static --------------------------------------------------------------
    if (PAGES[path]) return serveFile(res, PAGES[path]);
    if (path.startsWith('/static/') && !path.includes('..')) return serveFile(res, path.slice('/static/'.length));
    return serveFile(res, '__404__');
  } catch (err) {
    return json(res, 500, { error: String(err) });
  }
});

server.listen(PORT, () => console.log(`Sample app on http://localhost:${PORT}`));
