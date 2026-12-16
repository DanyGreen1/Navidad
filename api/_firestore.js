// Lectura pública de Firestore (las mismas reglas que usa la página).
const PROJECT = 'arbol-de-regalos';
const KEY = 'AIzaSyAKqn4AkPVGyvka3ovdj3NWxT5F-4PE3Bw';
const DOCS = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents/`;
const validId = id => typeof id === 'string' && /^[a-f0-9]{10}$/.test(id);
async function getDoc(path) {
  const r = await fetch(DOCS + path + '?key=' + KEY);
  if (!r.ok) return null;
  return (await r.json()).fields || null;
}
module.exports = { getDoc, validId };
