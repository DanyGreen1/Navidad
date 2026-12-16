// La imagen de vista previa de un árbol (la guarda su dueña desde la página).
const { getDoc, validId } = require('./_firestore');

module.exports = async (req, res) => {
  const id = req.query.t;
  let prev = null;
  if (validId(id)) { try { prev = await getDoc('previews/' + id); } catch {} }
  if (!prev || !prev.img) {
    res.statusCode = 302; res.setHeader('Location', '/og.jpg'); res.setHeader('Cache-Control', 'public, s-maxage=60');
    return res.end();
  }
  res.setHeader('Content-Type', 'image/jpeg');
  res.setHeader('Cache-Control', 'public, max-age=300, s-maxage=600, stale-while-revalidate=86400');
  res.end(Buffer.from(prev.img.stringValue, 'base64'));
};
