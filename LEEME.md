# Árbol de regalos

Cada persona decora su árbol, comparte el enlace en sus historias o en su biografía, y sus contactos decoran una caja de regalo con un mensaje de hasta 1000 caracteres. Solo la persona dueña del árbol puede abrir los regalos.

En línea: https://arbol-de-regalos.vercel.app (también en https://arbol-de-regalos.web.app y https://danygreen1.github.io/Navidad/).
Los enlaces que se comparten siempre usan la dirección de Vercel, porque ahí cada árbol tiene su propia vista previa.

## Cómo está armado

- **Página:** un solo archivo, `index.html`. Se publica en Vercel (proyecto `arbol-de-regalos`, se actualiza solo al subir al repo Navidad), Firebase Hosting y GitHub Pages.
- **Vista previa de cada árbol:** la dueña guarda en Firestore (`previews/{id}`) una imagen de su árbol al verlo, y se renueva al redecorar o al llegar regalos. En Vercel, `api/arbol.js` sirve `/?t=ID` con el título y la imagen de ese árbol, y `api/og.js` entrega la imagen. La dirección para compartir está en `SHARE_BASE`, al inicio del script.
- **Datos:** Cloud Firestore del proyecto de Firebase `arbol-de-regalos` (plan Spark, gratis).
  Los datos de conexión están al inicio del script de `index.html` (`FIREBASE`). No son secretos: la seguridad está en las reglas.
- **Reglas de seguridad:** `firestore.rules`. Si las cambias, pégalas en Firebase console > Firestore > Reglas y presiona *Publicar*.
- **Inicio de sesión anónimo** (Firebase Authentication): nadie crea cuenta. Solo se usa cuando alguien crea o abre su propio árbol.

Si dejas vacíos los datos de `FIREBASE`, funciona en modo demostración: todo se guarda solo en el navegador donde se abre.

## Cómo protege los mensajes

- `trees/{id}`: nombre y diseño del árbol, más la huella (sha256) de su clave privada. Cualquiera puede ver un árbol si conoce su enlace, pero nadie puede listar todos.
- `trees/{id}/boxes`: la caja que se ve bajo el árbol. Es pública.
- `trees/{id}/notes`: el mensaje y quién lo manda. Solo lo lee quien demostró tener la clave del árbol (el «enlace privado»): al abrirlo, la página guarda la clave en `trees/{id}/readers/{su sesión}` y las reglas comprueban que su huella coincide.
- Las reglas revisan los límites: nombre de 1 a 30 caracteres, remitente hasta 40, mensaje de 1 a 1000, y la fecha la pone el servidor. Nadie puede borrar ni cambiar regalos ya enviados.
- No hay límite de regalos por persona: alguien podría mandar muchos seguidos. Si pasa, se borran desde Firebase console > Firestore > Datos.

## Límites del plan gratis (Spark)

50 000 lecturas y 20 000 escrituras al día, y 1 GB guardado. Cada regalo son 2 escrituras. La página revisa si hay regalos nuevos cada 20 segundos pidiendo solo los nuevos, así que gasta muy poco.

## Publicar cambios

- **Firebase Hosting:** desde esta carpeta, `npx firebase-tools deploy --only hosting` (usa `firebase.json` y `.firebaserc`).
- **Vercel y GitHub Pages:** se publican solos al subir los cambios al repo Navidad.
- **Reglas:** `npx firebase-tools deploy --only firestore:rules`.
