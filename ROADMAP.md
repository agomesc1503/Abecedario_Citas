# Roadmap: Abecedario de citas

Sin fechas. Cada fase empieza cuando la anterior está usada y asentada.

Leyenda: ✅ hecho · 🟡 a medias · ⬜ pendiente

---

## Fase 0: Base ✅

- ✅ Rejilla de 27 letras con plan, marca de hecha, fecha, foto y nota.
- ✅ "Sorpréndenos" para sortear una letra.
- ✅ Salas con nombre y contraseña, sincronizadas entre los dos móviles (Supabase).
- ✅ Fotos guardadas en Supabase Storage.

## Fase 1: Roscos y opciones (primera gran actualización) ✅

La app permite jugar de dos formas, y se cambia de una a otra en cualquier momento desde el engranaje:

- **Por roscos:** cada rosco es un abecedario completo y cada letra se hace una vez por rosco.
- **Por letras:** una sola rejilla; las letras se repiten y cada una cuenta cuántas veces se ha hecho.

### 1.1 Cambio de datos ✅
- ✅ Tabla `entrada`: una fila por cada cita hecha (letra, fecha, foto, nota, idea y rosco opcional).
- ✅ Tabla `ajustes` por sala: nombres de los roscos e ideas propias por letra.
- ✅ Una letra solo puede hacerse una vez por rosco (índice único en la base de datos).
- ✅ Misma política de seguridad que la tabla antigua (cada sala solo ve y escribe lo suyo).
- ✅ Migración automática: al abrir la versión nueva, las citas de la tabla antigua `cita` pasan al "Rosco 1". La tabla antigua se conserva como copia de seguridad.

### 1.2 Modo por roscos ✅
- ✅ Selector de rosco con su progreso (por ejemplo, 14 de 27).
- ✅ Botón "Nuevo rosco".
- ✅ Aviso al completar las 27 letras, con opción de empezar otro.
- ✅ "Sorpréndenos" sortea solo entre las letras que faltan del rosco abierto.

### 1.3 Modo por letras ✅
- ✅ Contador en cada letra y total de citas arriba.
- ✅ Historial dentro de cada letra, con "Hacer otra vez".
- ✅ Citas sueltas (sin rosco) que se pueden asignar a un rosco después.
- ✅ "Sorpréndenos" sortea entre todas, con más suerte para las menos hechas.

### 1.4 Varias ideas por letra ✅
- ✅ Cada letra puede tener varias ideas; al hacerla se elige cuál.
- ✅ El sorteo también elige una idea al azar.
- ✅ Editar las ideas desde la propia letra o desde las opciones.

### 1.5 Engranaje de opciones ✅
- ✅ Elegir modo (por roscos o por letras). Se guarda en cada móvil.
- ✅ Renombrar roscos y crear roscos nuevos.
- ✅ Editar las ideas de las 27 letras en una sola pantalla.
- ✅ Tema automático, claro u oscuro.
- ✅ Datos de la sala y botón para salir.
- ✅ Archivar y desarchivar roscos. Los archivados no salen en el selector, pero sus citas siguen contando en el modo por letras. Siempre queda al menos uno sin archivar.
- ✅ Borrar un rosco entero con sus citas y fotos, con doble toque para confirmar. Las citas sueltas y las de otros roscos no se tocan.

### 1.6 Publicación ✅
- ✅ Web publicada en Cloudflare Pages: https://abecedario-citas.pages.dev
- ✅ Se publica sola con cada push a `main` (carpeta `public/`).
- ✅ Web antigua de Netlify borrada.
- ✅ Tarea de GitHub que consulta Supabase cada 3 días para que no se pause por inactividad.

### 1.7 Entrada a la sala ⬜
- ✅ Botón para ver la contraseña mientras se escribe.
- ✅ Botón para crear una contraseña segura y copiarla o compartirla.
- ⬜ Máximo 3 dispositivos por sala, con «Liberar plaza» en Opciones (`plazas.sql`, se aplica después de publicar la web).

### 1.8 Comprobación final ⬜
- ⬜ Entrar los dos en la web nueva y confirmar que se ven las citas y las fotos del Rosco 1.

---

## Fase 2: Mejoras de uso ⬜

Se decide después de usar la Fase 1 un tiempo. Ideas:

- ⬜ Filtros en "Sorpréndenos" (presupuesto, duración, interior o exterior).
- ⬜ Valoración de cada cita y ranking de las mejores.
- ⬜ Fecha prevista o recordatorio ("esta letra la hacemos el sábado").
- ⬜ Resumen del año con las fotos.
- ⬜ Instalar como app en el móvil (PWA).

## Fase 3: Más personas ⬜

A largo plazo:

- ⬜ Espacios separados: pareja, amigos, familia.
- ⬜ Banco de ideas con etiquetas, que se pueda compartir entre espacios.
- ⬜ Cuentas reales e invitaciones, en lugar de nombre de sala y contraseña.

---

## Notas técnicas

- **Archivos:** `public/index.html` es la app completa. `migracion.sql` es el SQL de la Fase 1 (ya ejecutado). `index.v1.backup.html` es la versión anterior.
- **Supabase (plan gratuito):** si se pausa, se reactiva desde el panel del proyecto con "Resume project". Si la tarea de GitHub falla, llega un correo.
- **GitHub Actions:** GitHub desactiva las tareas programadas tras 60 días sin cambios en el repositorio. Se reactivan desde la pestaña Actions.
