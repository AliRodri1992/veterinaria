# Fase 10.3 · Acceso a espacios

Una cuenta verificada puede tener varios accesos. El registro público y las semillas no conceden ninguno. Las cuentas anteriores conservan su identidad y pueden administrar sesiones en `/account`.

| Espacio | Condiciones verificadas en el servidor |
| --- | --- |
| `/admin/dashboard` | Membresía activa en la plataforma. No concede acceso clínico. |
| `/portal/dashboard` | Tutor activo. La relación futura con cada mascota determinará qué información puede consultar. |
| `/app/dashboard` | Empresa y sucursal activas, con ambas membresías explícitas, activas y vigentes. |

Los paneles de desarrollo y pruebas conservan los ejemplos ficticios. En otros entornos solo se muestra el espacio autorizado y la identidad. No hay permisos clínicos implícitos. El rol técnico `member` no concede operaciones a través de BranchPolicy. Reservamos las acciones administrativas, los roles granulares, las invitaciones y MFA para sus fases respectivas. Mission Control conserva su protección independiente.

## Instalación

Desde la rama actualizada ejecutar en desarrollo con Docker Compose.

```sh
docker compose up --build --wait web
docker compose exec web bin/rails db:migrate:status
docker compose run --rm --build test
```

Las cuatro migraciones de creación preceden a dos ampliaciones reversibles. Las columnas nuevas de preferencias y sesiones admiten valores nulos. Los índices sobre tablas existentes se construyen de forma concurrente. Antes de revertir, respaldar los datos y retirar el código que usa las columnas nuevas. La reversión de los seis pasos elimina las asignaciones.

No se infiere la propiedad de veterinarias existentes a partir de correos. Hay que verificar la identidad del propietario y asignarle la membresía antes de operar. Para incorporar una empresa nueva, preparar la empresa inactiva, la sucursal operativa, la membresía de propietario para una cuenta verificada y la asignación de sucursal. Activar la empresa al final de la transacción. La validación de empresa activa exige un propietario vigente.

## Ciclo de vida

- Una identidad mantiene una sola relación por ámbito, incluso después de la baja lógica. Usar los métodos de Active Record con validaciones y callbacks. Una restauración requiere activación explícita.
- `starts_at` es inclusivo y `ends_at` exclusivo. Los límites nulos son abiertos. Los propietarios activos no vencen. La transferencia entre miembros vigentes de la misma empresa bloquea la empresa y promueve al sucesor antes de retirar la propiedad anterior.
- Para suspender o revocar registrar actor y motivo mediante `suspend!` o `revoke!`. Las operaciones se reservan a código administrativo autorizado. No hay endpoints públicos de asignación.
- Las claves compuestas de PostgreSQL comprueban la empresa de origen. La vigencia y la protección del último propietario se comprueban en la aplicación. Las escrituras masivas o por SQL omiten estas reglas y los callbacks de invalidación.
- La cuenta personal permanece disponible al perder un espacio. Las sesiones revocadas conservan el contexto histórico.

## Selección y autorización

`Access::Resolver` usa una preferencia válida o una opción única. Si hay varias opciones, el usuario selecciona el portal, empresa o sucursal pendiente. El menú de perfil permite cambiar de espacio. La opción de recordar guarda la preferencia entre dispositivos. Se puede borrar desde Mi cuenta.

Solo se acepta una selección completa al cambiar de espacio. El formulario envía identificadores públicos y la versión observada de la sesión. Una pestaña desactualizada recibe 403. Cada nueva operación de escritura clínica deberá exigir la versión observada, comprobar el contexto vigente y aplicar la política del recurso en la misma transacción.

Las suspensiones y las bajas invalidan los contextos afectados. El vencimiento se comprueba al consultar permisos sin depender de procesos programados. La preferencia caducada se descarta al resolver el siguiente inicio de sesión. Las solicitudes sin sesión se redirigen al login. Los paneles ajenos devuelven 403 y las empresas o sucursales ajenas se buscan únicamente dentro del alcance permitido.
