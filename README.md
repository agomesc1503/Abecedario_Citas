<p align="center"><img src="logo/logo.svg" width="128" alt="Logo de Abecedario de citas"></p>

<h1 align="center">Abecedario de citas</h1>

<p align="center">Una letra, una cita. 27 letras (de la A a la Z, con la Ñ), una cita por letra.</p>

<p align="center"><a href="https://abecedario-citas.pages.dev">abecedario-citas.pages.dev</a> · versión 1.1.0 · <a href="CHANGELOG.md">cambios</a> · <a href="LICENSE">MIT</a></p>

---

## Qué es

Una web para el móvil con la que hacer citas por orden alfabético. Cada letra tiene ideas de plan que empiezan por ella («Atardecer: coged algo para picar y subid a un mirador…»). Cuando hacéis una, la marcáis y guardáis la fecha, una foto y cómo fue.

Todo se guarda en una **sala** compartida: con el mismo nombre de sala y la misma contraseña, cada uno ve lo mismo en su móvil.

## Cómo se usa

1. Abrid la web y entrad con un nombre de sala y una contraseña. Si la sala no existe, se crea. Hay un botón para generar una contraseña segura.
2. Tocad una letra para ver sus ideas, o pulsad **Sorpréndenos** para que la app elija una.
3. Cuando hagáis la cita, marcadla y añadid la foto y una nota.
4. Para que entre otra persona, la contraseña se ve y se comparte desde **Opciones** (el engranaje).

Cada sala admite hasta **3 dispositivos**. Desde Opciones se puede liberar una plaza.

Para tenerla como app, guardadla en la pantalla de inicio: en iPhone, Safari → Compartir → Añadir a pantalla de inicio.

**Sin conexión** también funciona: abre con lo último guardado, y lo que marquéis (notas y fotos incluidas) se queda en el móvil y se sube solo cuando vuelve internet. Lo único que necesita conexión es entrar en una sala y liberar plazas.

## Formas de jugar

Se cambia en cualquier momento desde Opciones.

- **Por roscos:** cada rosco es un abecedario completo y cada letra se hace una vez. Al terminar, se empieza otro, y en el rosco nuevo salen primero las ideas que no habéis hecho. Los roscos se pueden renombrar, archivar o borrar.
- **Por letras:** una sola rejilla en la que las letras se repiten y cada una cuenta cuántas veces se ha hecho.

## Ideas

La app trae un banco de **216 ideas**, 8 por letra, y todas empiezan por su letra. Están en [IDEAS.md](IDEAS.md). Cada sala puede cambiar las ideas de cualquier letra desde la propia letra o desde Opciones, y volver a las de serie cuando quiera.

## Cómo está hecha

- **Una sola página:** toda la app está en [`public/index.html`](public/index.html), con HTML, CSS y JavaScript sin librerías ni proceso de compilación.
- **Datos:** en [Supabase](https://supabase.com). Las tablas son `entrada` (las citas), `ajustes` (roscos e ideas propias) y `miembro` (dispositivos de cada sala). Las fotos van en Storage.
- **Seguridad:** el identificador de la sala se calcula en el móvil a partir del nombre y la contraseña (PBKDF2). Las políticas de la base de datos (RLS) hacen que cada sala solo pueda leer y escribir lo suyo.
- **Publicación:** en Cloudflare Pages. Cada push a `main` publica la carpeta `public/`.
- **Sin conexión:** [`public/sw.js`](public/sw.js) guarda una copia de la app. La app guarda en el móvil una copia de la sala y una cola con los cambios pendientes, que sube en orden al volver la conexión.
- **Mantenimiento:** una tarea de GitHub Actions ([`mantener-supabase.yml`](.github/workflows/mantener-supabase.yml)) consulta Supabase cada 3 días para que el proyecto gratuito no se pause.

## Archivos

| Archivo | Qué es |
| --- | --- |
| `public/` | La web publicada: la app, los iconos y el manifest. |
| `migracion.sql` | SQL de las tablas de roscos y ajustes (ya aplicado). |
| `plazas.sql` | SQL del límite de 3 dispositivos por sala (ya aplicado). |
| `plazas-2.sql` | SQL del último uso y de las plazas que caducan a los 30 días. |
| `IDEAS.md` | El banco de ideas, letra por letra. |
| `ROADMAP.md` | Lo hecho y lo que viene. |
| `CHANGELOG.md` | Qué trae cada versión. |
| `logo/` | El logo en SVG y las pruebas de diseño. |
| `index.v1.backup.html` | La primera versión de la app, como copia de seguridad. |
| `LICENSE` | Licencia MIT. |

## Probarla en local

Basta con servir la carpeta `public/`. Por ejemplo, con Python:

```powershell
python -m http.server 8000 --directory public
```

Y abrir http://localhost:8000. Usa la misma base de datos que la web publicada.

## Lo que viene

Filtros para Sorpréndenos, valorar las citas, recordatorios, un resumen del año con las fotos y, más adelante, espacios para amigos y familia. El detalle está en [ROADMAP.md](ROADMAP.md).

## Licencia

Código abierto con licencia [MIT](LICENSE): se puede usar, copiar y modificar libremente, manteniendo el aviso de autoría.

La clave de Supabase que aparece en el código es la pública (*publishable*), pensada para ir en el navegador. Lo que protege los datos son las políticas RLS: sin el nombre y la contraseña de una sala no se puede leer ni escribir en ella. Si haces tu propia copia, crea tu propio proyecto de Supabase y cambia la URL y la clave en `CFG` dentro de `public/index.html`.
