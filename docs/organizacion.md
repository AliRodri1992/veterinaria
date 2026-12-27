# Organización clínica · Fase 10.1

## Instalación

Con PostgreSQL 15 o superior, aplicar las doce migraciones de dominio y la migración de Active Storage para los logotipos. Si cambió el Gemfile, reconstruir las imágenes antes de ejecutar Rails.

```sh
docker compose run --rm --build web bin/rails db:prepare
docker compose run --rm web bin/rails db:seed
docker compose run --rm --build test
```

El servicio de pruebas prepara su propia base. Las semillas incluyen unidades, idiomas, monedas, zonas horarias y redes sociales. La geografía mexicana queda pendiente de SEPOMEX. No se crean empresas ni sucursales de ejemplo.

## Alta y alcance

1. Crear una empresa pendiente con país, código, nombre y un correo. La configuración se crea automáticamente. El contexto de validación `billing` exige razón social e identificador fiscal.
2. Crear una sucursal con país y zona horaria. Usar `branch.make_headquarters` para activarla y transferir la sede en una transacción.
3. Activar la empresa. Mientras siga activa debe conservar al menos una sucursal activa.
4. Antes de publicar una sucursal, registrar una dirección y, si brinda urgencias, un teléfono de emergencias público y activo.

Las operaciones de alta conjunta se deben ejecutar dentro de `Company.transaction`. Usar `public_id` en las rutas y obtener la empresa del contexto autorizado. Construir los hijos mediante la asociación del propietario y asignar la misma empresa. No aceptar identificadores de empresa ni tipos polimórficos directamente desde formularios.

| Tabla | Propietarios permitidos | Regla |
| --- | --- | --- |
| contacts | Company, Branch | Un correo como máximo y al menos un canal de contacto. Un principal activo por tipo. |
| addresses | Company, Branch, Contact | Una principal por tipo. Validar con config/address_formats.yml. Elegir catálogo o texto para cada nivel. |
| phones | Company, Branch, Contact | Número E.164 y extensión opcional. Un principal activo. Los teléfonos personales son privados. |
| social_profiles | Company, Branch | Un perfil por red. Un registro local privado o inactivo oculta el heredado. |
| social_networks | Catálogo compartido | Solo se admiten URL HTTPS con dominios de config/social_networks.yml. |

Las columnas generadas de propietario permiten a PostgreSQL comprobar las claves externas compuestas con la empresa. Los índices únicos parciales excluyen los registros borrados cuando corresponde. Para conservar las validaciones de publicación y disponibilidad, usar las operaciones de instancia de Active Record y evitar actualizaciones y borrados masivos.

## Operación

- `branch.settings.fetch(:appointment_duration)` consulta primero la sucursal. Solo NULL hereda el valor de la empresa. Cero y falso se conservan.
- `Branches::Availability.new(branch).open?(at: Time.current, service: :regular)` evalúa la zona local de la sucursal. Los días van del lunes 1 al domingo 7. La hora final queda fuera del turno. La vigencia incluye la fecha del último inicio de turno.
- Un cierre extraordinario vigente prevalece sobre el festivo de sucursal, después se consulta el festivo de empresa y finalmente el horario semanal o la atención continua de urgencias. Los cierres solo afectan urgencias si se indica expresamente. Cancelar exige un motivo.
- Los horarios permiten turnos partidos y nocturnos. Marcar `ends_next_day` cuando el cierre corresponda al día siguiente. Apertura y cierre iguales con esa marca representan 24 horas.
- Los contactos son personas de referencia. La autenticación y las asignaciones de permisos quedan fuera de esta fase.
