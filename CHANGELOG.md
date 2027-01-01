# Cambios

Las versiones siguen [versionado semántico](https://semver.org/lang/es/): el primer número sube con cambios grandes, el segundo con novedades y el tercero con arreglos.

## 1.1.0 · 2027-01-01

- **Plazas que caducan:** si la sala está llena, las plazas que llevan más de 30 días sin usarse se liberan solas para dejar entrar al nuevo dispositivo. Necesita `plazas-2.sql` en Supabase.
- **La app instalada se distingue:** en la lista de dispositivos sale como «iPhone · App», y Safari como «iPhone · Safari». En el iPhone cuentan como dos dispositivos distintos.
- **Último uso** de cada dispositivo en Opciones, en lugar de la fecha de entrada.

## 1.0.0 · 2027-01-01

Primera versión completa. Corresponde a la Fase 0 y la Fase 1 del [roadmap](ROADMAP.md).

- **Rejilla de 27 letras** (A–Z y Ñ) con plan, fecha, foto y nota en cada cita, y «Sorpréndenos» para sortear una letra.
- **Salas** con nombre y contraseña, sincronizadas entre móviles con Supabase. Máximo 3 dispositivos por sala, con «Liberar plaza».
- **Dos formas de jugar:** por roscos (cada letra una vez por rosco) o por letras (se repiten y se cuentan).
- **Roscos:** crear, renombrar, archivar y borrar.
- **Ideas:** banco de 216 ideas (8 por letra, todas empiezan por su letra), ideas propias por letra y prioridad a las que aún no habéis hecho.
- **Aspecto:** tema claro pastel y oscuro cálido, pensado para el móvil.
- **Logo** de imanes de nevera e icono para la pantalla de inicio.
- **Sin conexión:** se instala como app, abre sin internet y sube sola los cambios al volver la conexión.
- **Código abierto** con licencia MIT.
