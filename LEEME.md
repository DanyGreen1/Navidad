# Árbol de regalos

Cada persona decora su árbol, comparte el enlace en sus historias o en su biografía, y sus contactos decoran una caja de regalo con un mensaje de hasta 1000 caracteres. Solo la persona dueña del árbol puede abrir los regalos.

## Ponerlo en línea (unos 15 minutos, gratis)

1. **Base de datos.** Crea un proyecto en supabase.com. Abre *SQL Editor*, pega todo `supabase.sql` y presiona *Run*.
2. **Conectar.** En Supabase, *Project Settings > API*: copia la *Project URL* y la clave *anon public*. Pégalas al inicio del script de `index.html` (`SUPABASE_URL` y `SUPABASE_ANON_KEY`). Desaparece la franja amarilla de demostración.
3. **Publicar.** Sube la carpeta `navidad` a Netlify (arrastrar y soltar en app.netlify.com/drop), Vercel o GitHub Pages. El enlace que te den es el que va en tu biografía.

Sin el paso 2 funciona en modo demostración: todo se guarda solo en el navegador donde se abre.

## Cómo protege los mensajes

- Las tablas están cerradas; todo pasa por funciones que revisan límites (nombre ≤ 30, remitente ≤ 40, mensaje de 1 a 1000 caracteres, 1000 regalos por árbol).
- Cualquiera ve el árbol y las cajas, pero no los mensajes ni quién los mandó.
- Al crear el árbol se genera una clave privada; la base guarda solo su huella. Con el "enlace privado" la dueña abre sus regalos desde cualquier teléfono.
- No hay límite por persona: alguien podría mandar muchos regalos seguidos. Si pasa, se borran desde *Table Editor > gifts* en Supabase.
