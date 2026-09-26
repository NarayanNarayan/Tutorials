// Shared header, injected on every page.
const links = [['/', 'Home'], ['/todos', 'Todos'], ['/playground', 'Playground'], ['/dashboard', 'Dashboard']];
const header = document.createElement('header');
header.innerHTML = '<strong>Acme Tasks</strong><nav aria-label="Main">' +
  links.map(([href, text]) =>
    `<a href="${href}"${location.pathname === href ? ' aria-current="page"' : ''}>${text}</a>`
  ).join(' · ') + '</nav>';
document.body.prepend(header);
