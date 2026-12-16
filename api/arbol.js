// Sirve la página de un árbol con su propia vista previa (título e imagen) para WhatsApp, Facebook, etc.
const fs = require('fs');
const path = require('path');
const { getDoc, validId } = require('./_firestore');

let page;
const esc = s => String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const setMeta = (html, attr, key, value) => {
  const re = new RegExp(`<meta ${attr}="${key}" content="[^"]*">`);
  const tag = `<meta ${attr}="${key}" content="${esc(value)}">`;
  return re.test(html) ? html.replace(re, tag) : html.replace('</head>', tag + '\n</head>');
};

module.exports = async (req, res) => {
  page = page || fs.readFileSync(path.join(process.cwd(), 'index.html'), 'utf8');
  const id = req.query.t;
  let html = page;
  if (validId(id)) {
    try {
      const [tree, prev] = await Promise.all([getDoc('trees/' + id), getDoc('previews/' + id)]);
      if (tree && tree.name) {
        const origin = 'https://' + req.headers.host;
        const name = tree.name.stringValue;
        const n = prev && prev.n ? Number(prev.n.integerValue) : 0;
        const title = `Déjale un regalo a ${name} bajo su árbol 🎄`;
        html = setMeta(html, 'property', 'og:title', title);
        html = setMeta(html, 'property', 'og:description', n ? `Ya tiene ${n} ${n === 1 ? 'regalo' : 'regalos'}. Decora una caja, escríbele un mensaje de Navidad y luego crea tu propio árbol.` : 'Decora una caja, escríbele un mensaje de Navidad y luego crea tu propio árbol.');
        html = setMeta(html, 'property', 'og:url', `${origin}/?t=${id}`);
        if (prev) {
          html = setMeta(html, 'property', 'og:image', `${origin}/api/og?t=${id}&n=${n}`);
          html = setMeta(html, 'property', 'og:image:alt', `El árbol de Navidad de ${name}`);
        }
        html = html.replace(/<title>[^<]*<\/title>/, `<title>${esc('El árbol de ' + name)}</title>`);
      }
    } catch {}
  }
  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.setHeader('Cache-Control', 'public, max-age=0, s-maxage=60, stale-while-revalidate=300');
  res.end(html);
};
