# Fase 10.4 · Autorización y administración de la plataforma

## Superadministrador de desarrollo

Con el servicio web activo y la base migrada, ejecuta el siguiente comando desde el proyecto.

```sh
docker compose exec web bin/rails platform:seed_development
```

La tarea genera una contraseña aleatoria en `.env.development` bajo la clave `DEVELOPMENT_SUPERADMIN_PASSWORD` y conserva las demás variables. El archivo es local, con permisos 0600, y queda fuera de Git. No copies esa clave a los archivos de ejemplo. La tarea usa únicamente las semillas de autorización y del administrador, prueba el formulario de inicio de sesión, comprueba el panel y cierra la sesión de prueba.

Usa `superadmin@pawcare.test` en `/login`. La cuenta Administrador Sistema se crea activa y verificada, con acceso a la plataforma y sin membresías clínicas. Si la clave ya está configurada, `db:seed` también procesa esta semilla en desarrollo. Repetirla conserva la contraseña. Si existe otra cuenta con el mismo correo, otro administrador inicial o la contraseña ya cambió, revisa la configuración. La semilla nunca recupera ni sobrescribe credenciales.

## Primer superadministrador con cuenta personal

Ejecuta estos comandos desde el proyecto en el entorno que quieras inicializar.

```sh
docker compose exec web bin/rails db:migrate
docker compose exec web bin/rails db:seed
```

Registra tu cuenta en `/register` si aún no existe. Confirma el correo y, desde una terminal interactiva de confianza, ejecuta el siguiente comando.

```sh
docker compose exec web bin/rails platform:bootstrap_super_admin
```

Introduce tu correo verificado y la contraseña actual en la terminal. La contraseña se lee sin eco. No la pases como argumento ni la guardes en semillas. El comando instala las plantillas si faltan, bloquea el rol protegido y exige una identidad activa y desbloqueada. Si ya existe una asignación histórica de superadministrador, termina sin conceder otra. Una membresía suspendida requiere revisión.

Vuelve a iniciar sesión en `/login`. Las sesiones previas quedan revocadas. Si tienes varios espacios, selecciona administración de plataforma. Comprueba el catálogo en `/roles`. El primer otorgamiento queda registrado con el actor `platform:bootstrap`. Solo otro superadministrador puede delegar ese rol y debe quedar al menos uno activo.

## Alcances y persistencia

| Tabla | Responsabilidad |
| --- | --- |
| roles | Plantillas globales y roles propios de cada empresa, con alcance y versión |
| role_permissions | Claves concedidas a cada rol |
| platform_membership_roles | Asignaciones de administración del SaaS |
| company_membership_roles | Asignaciones de empresa |
| branch_membership_roles | Asignaciones de una sucursal y empresa concretas |
| permission_overrides | Una excepción motivada para una sola membresía y clave |

Dos migraciones auxiliares agregan el índice de referencia compuesto en `branch_memberships` y el historial técnico de Audited en `audits`. Las claves externas compuestas validan el alcance y la pertenencia. Los identificadores públicos se usan en las rutas.

## Convenciones

- Declara cada recurso en `config/permissions/<alcance>/<recurso>.yml`. Cada acción produce una clave `recurso.acción`. El booleano indica si puede delegarse. Revisa los permisos predeterminados antes de publicar una clave nueva. Reinicia Rails y actualiza las semillas.
- Las semillas completan las plantillas y sus concesiones iniciales de forma aditiva. Las plantillas sin permisos iniciales quedan inactivas. Revisa explícitamente las concesiones antiguas cuando retires o renombres claves.
- Usa `Current.authorization.allowed?(clave)` en las políticas y limita las consultas al espacio autorizado. El portal de tutores conserva su propio control de pertenencia. Ser propietario de una empresa da el rol derivado `company_owner` dentro de esa empresa.
- Una clave desconocida o una sesión inválida deniega acceso. Una excepción vigente prevalece sobre los roles. Los permisos individuales positivos requieren vencimiento. El inicio es inclusivo y el fin exclusivo.
- Usa `Authorization::RoleEditor` para cambios de roles y `Authorization::Delegation` para asignar, revocar o registrar excepciones. Valida siempre al actor y al destinatario en el servidor. Evita escrituras directas que omiten esas comprobaciones.
- En `/roles`, los interruptores editan los permisos de roles personalizados con control de versión. Las plantillas son de consulta. La asignación a personas y las excepciones se gestionan mediante el servicio Ruby.
- Ejecuta `docker compose run --rm test` para verificar la integración completa en PostgreSQL.
