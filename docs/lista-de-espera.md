# Acceso anticipado de PawCare Vet

La lista de espera es global y está separada de las identidades y las veterinarias. El registro no crea usuarios, empresas, sucursales ni suscripciones. No se realizan cargos.

## Desarrollo

Con Docker Compose en la rama actualizada, inicia los servicios y aplica los cambios de base de datos. Actualiza también el catálogo de permisos de una base existente.

```bash
docker compose up -d --wait web
docker compose exec web bin/rails db:migrate
docker compose exec web bin/rails db:seed
docker compose restart web
```

1. Abre [la portada](http://localhost:3000/) y usa datos ficticios. Desde una tarjeta se preselecciona el plan. Repetir el correo no modifica la ficha ni genera otro mensaje.
2. Revisa el acuse en [Letter Opener](http://localhost:3000/letter_opener). El servicio web ejecuta Solid Queue con Puma. Consulta los trabajos fallidos en Mission Control si está configurado.
3. Inicia sesión con el administrador de plataforma y abre [Comercial · Lista de espera](http://localhost:3000/admin/waitlist). El permiso de plataforma `waitlist.manage` se asigna a `super_admin` al sincronizar las plantillas y no se puede delegar. Un usuario de clínica o un tutor no tiene acceso.
4. Filtra y exporta los resultados. Los indicadores cuentan todas las solicitudes por estado actual. Abre una clínica y registra un contacto. Evita incluir información sensible en las notas auditadas.
5. Guardar el estado **Invitado** envía un enlace individual válido siete días. Repetir la acción reemplaza el enlace. Abrirlo no consume la invitación. El botón de activación la canjea una vez y habilita la demo de clínica ficticia en ese navegador por un máximo de 30 días. Perder la sesión requiere otra invitación.
6. Salir de **Acceso habilitado** desactiva la demo. **Convertido en cliente** registra un resultado comercial manual. **Cancelado** es definitivo y conserva el historial. Los registros no se borran automáticamente.

## Activación comercial

La captura está cerrada por defecto fuera de desarrollo y pruebas. Para habilitarla, configura las tres variables siguientes en el entorno del servidor web y reinícialo.

| Variable | Valor |
| --- | --- |
| WAITLIST_ENABLED | true |
| WAITLIST_PRIVACY_URL | URL HTTPS del aviso de privacidad publicado |
| WAITLIST_PRIVACY_VERSION | Identificador de la versión publicada |

La aplicación registra la versión y la fecha de consentimiento. Cambia la versión cuando actualices el aviso. Desactivar la captura cierra los formularios y el endpoint de registro. Las invitaciones emitidas se administran por separado.

Antes de habilitar la captura pública configura un remitente real en `MAIL_FROM`, el transporte de correo, el dominio HTTPS, Redis y el [trabajador de Solid Queue](trabajos.md). Define la política de conservación de los datos. Los reportes CSV y XLSX contienen información personal y deben compartirse solo con personal autorizado.

## Pruebas

```bash
docker compose run --rm test-local spec/requests/waitlist_spec.rb spec/system/waitlist_spec.rb spec/services/waitlist
```
