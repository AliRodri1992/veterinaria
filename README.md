# Veterinaria

Rails 8.1, Ruby 3.3.14, PostgreSQL 16 y Node.js 24.14.1. Para trabajar en local basta con Docker y Docker Compose v2.24 o posterior.

## Responsabilidades y convenciones

| Ubicación | Responsabilidad |
| --- | --- |
| `app/controllers` | Validar parámetros permitidos, autorizar con Pundit, delegar la operación y responder en HTTP. |
| `app/policies` | Decidir permisos por acción y limitar los registros visibles con `Scope#resolve`. Denegar por defecto. |
| `app/models` | Mantener asociaciones, validaciones y reglas del dominio. Respaldar la integridad con restricciones de PostgreSQL. |
| `app/services` | Coordinar operaciones con varios modelos cuando sea necesario. Delimitar la transacción y exponer `call`. |
| `app/jobs` y `app/mailers` | Ejecutar tareas que toleren reintentos y preparar correos, respectivamente. Encolar efectos externos tras confirmar la transacción. |
| `app/views`, `app/components` y `app/helpers` | Componer páginas, encapsular interfaz reutilizable con ViewComponent y dar formato a datos ya cargados. |
| `app/javascript/controllers` | Gestionar interacciones del navegador con Stimulus. Validar las reglas también en el servidor. |

Usa nombres en inglés, clases en `CamelCase` y archivos y métodos en `snake_case`. Respeta las rutas de Zeitwerk. Por ejemplo, `Appointments::Schedule` corresponde a `app/services/appointments/schedule.rb`. Crea los directorios opcionales al introducir su primera clase.

En listados usa `policy_scope` y en acciones sobre registros usa `authorize`. Prueba tanto el acceso permitido como el denegado. Coloca los ejemplos RSpec en el directorio equivalente de `spec/` con sufijo `_spec.rb`. Cubre las respuestas HTTP en `spec/requests` y reserva `spec/system` para flujos de usuario. Usa `js: true` cuando el flujo requiera navegador.

## Catálogos y direcciones

Las 13 migraciones de la base principal se aplican con `docker compose up --build --wait web`. Para cargar o completar los catálogos en una base existente, ejecuta `docker compose exec web bin/rails db:seed`. La carga usa una transacción, busca por claves naturales y conserva las ediciones locales. Las semillas son un conjunto inicial de referencia.

- Las traducciones de datos son únicas por espacio de nombres, idioma y clave. Los textos de la interfaz siguen en `config/locales/`.
- Cada categoría de medida comparte una escala base. `unit.to_base(cantidad)` multiplica por el factor y suma el desplazamiento decimal. Las bases iniciales son kg, L, m y °C.
- Los países definen idioma y moneda predeterminados. Una división admite una división superior del mismo país. Usa códigos de división únicos en el país, incluyendo la clave de la división superior cuando las claves locales se repitan.
- Cada ciudad pertenece a una división y tiene una zona IANA. El código postal es texto único dentro del país. Cada asentamiento enlaza ciudad, código postal y tipo. Un código postal admite varios asentamientos. Las claves de país y los vínculos geográficos de ciudades, divisiones y códigos postales quedan fijos una vez creados.
- México queda reservado para la futura importación de SEPOMEX. Las semillas incluyen el idioma `es-MX` y la moneda `MXN`, sin crear el país MX ni registros de su geografía. La jerarquía inicial de España procede del [ejemplo postal de la UPU](https://www.upu.int/UPU/media/upu/PostalEntitiesFiles/addressingUnit/espEn.pdf).

### Formatos postales

`config/address_formats.yml` contiene campos obligatorios, patrón postal y líneas de dirección para MX, US, CA, ES y BR. Las reglas validan sintaxis. La existencia y cobertura real de una dirección requieren un catálogo postal. Usa `street` para la vía y el número. Tras editar el YAML reinicia Rails.

```ruby
format = AddressFormat.new('ES')
format.required_fields
format.valid_postal_code?('09692')
format.lines_for(street: 'Calle Mayor 1', postal_code: '28001', city: 'Madrid', administrative_division: 'Madrid')
```

Un país sin reglas genera `KeyError` al construir el formato. Un código inválido o un campo obligatorio vacío genera `ArgumentError` al formar las líneas. Los modelos rechazan códigos sin formato configurado.

## Traducciones por módulo

El idioma predeterminado es español de México (`es-MX`). Cada módulo guarda sus traducciones en `config/locales/<modulo>/es-MX.yml` y `config/locales/<modulo>/en.yml`. Crea ambos archivos cuando el módulo necesite su primer texto. Mantén las mismas claves y variables de interpolación en los dos idiomas.

| Ruta dentro de `config/locales/` | Contenido | Ejemplo de clave |
| --- | --- | --- |
| `es-MX.yml` y `en.yml` | Datos generales de la aplicación | `application.name` |
| `common/` | Acciones y mensajes con el mismo significado en varios módulos | `common.actions.save` |
| `activerecord/` | Nombres de modelos, atributos y errores de validación | `activerecord.attributes.patient.name` |
| `patients/`, `appointments/` y otros módulos | Títulos, instrucciones y resultados de cada operación | `patients.index.title` |

Usa nombres en inglés y `snake_case`. La raíz del YAML debe coincidir con el idioma del archivo. Declara el nombre del módulo dentro del YAML porque Rails no agrega el nombre del directorio a la clave.

Por ejemplo, la vista `app/views/patients/index.html.erb` puede usar `t('.title')` con estos dos archivos.

```yaml
# config/locales/patients/es-MX.yml
es-MX:
  patients:
    index:
      title: Pacientes
```

```yaml
# config/locales/patients/en.yml
en:
  patients:
    index:
      title: Patients
```

- Usa claves relativas en vistas y acciones de controladores, y claves completas para textos compartidos como `t('common.actions.save')`.
- Obtén las etiquetas de atributos con `Patient.human_attribute_name(:name)`. Define cada clave en un solo archivo por idioma.
- Traduce frases completas. Usa `%{name}` para interpolar valores y las formas `one` y `other` con `count` para pluralizar. En Stimulus, recibe los mensajes traducidos desde la vista mediante atributos `data-*`.
- Rails carga los subdirectorios automáticamente. Con el servicio `web` en marcha, ejecuta `docker compose exec web bundle exec i18n-tasks health` para detectar claves faltantes, textos sin uso e interpolaciones inconsistentes antes de subir cambios.

## Cobertura de pruebas

SimpleCov exige **90 % de líneas globales**, 80 % de ramas, 80 % por archivo, 100 % de líneas en los controles críticos y ninguna caída frente a la referencia versionada con el perfil Rails, que incluye archivos Ruby de `app/` y `lib/` aunque la suite no los cargue. Si el resultado queda por debajo del mínimo, el proceso falla incluso cuando pasan los ejemplos.

- Ejecuta `docker compose run --build --rm test` para validar la suite y consultar `coverage/index.html`. El servicio define `CI=true`, también en GitHub Actions.
- Con el entorno local de pruebas preparado, usa `CI=true bundle exec rspec` para aplicar el mismo mínimo que `bin/ci`.
- Para depurar un archivo usa `bundle exec rspec spec/policies/application_policy_spec.rb` sin definir `CI`. El informe parcial no representa la cobertura de la suite completa.

## Desarrollo

Desde la raíz del repositorio, copia las plantillas sin sobrescribir tus archivos locales.

```sh
cp -n .env.example .env
cp -n .env.development.example .env.development
cp -n .env.test.example .env.test
docker compose up --build --wait web
curl -fsS http://localhost:3000/up
```

Abre [la página de salud](http://localhost:3000/up). La [página de inicio](http://localhost:3000/) presenta PawCare Vet a las clínicas. Si el puerto está ocupado, cambia WEB_PORT en .env y ajusta la URL. PostgreSQL solo se expone en la red interna. El usuario y la contraseña de la plantilla son exclusivos para desarrollo y se aplican al inicializar el volumen por primera vez.

Compose carga `.env.development` en `web` y `db`, y `.env.test` en `test`. Si faltan los archivos locales, usa las plantillas versionadas. Ambos entornos comparten servidor, usuario y contraseña. Define `POSTGRES_DB=veterinaria_development` en desarrollo y `POSTGRES_DB=veterinaria_test` en pruebas. Reserva el sufijo `_test` para pruebas. Deja solo los ajustes comunes como `WEB_PORT` en `.env`.

### Recarga automática en desarrollo

Tras la primera construcción, inicia el entorno con `docker compose up -d --wait web`. Compose levanta PostgreSQL, Redis y `css` automáticamente. Si ya tenías el entorno anterior, ejecuta ese mismo comando una vez para aplicar los cambios de servicios y volúmenes. Reconstruye con `docker compose up --build --wait web` al cambiar las dependencias o Dockerfile.dev.

- `css` genera los estilos al arrancar, incluso después de cambiar de rama con los servicios detenidos. `web` espera a que la primera compilación termine correctamente. Docker guarda el resultado en el volumen compartido `dev_builds`, de solo lectura para Rails. El archivo generado en el Mac puede diferir del que sirve Docker.
- Chokidar revisa `app/assets/stylesheets` cada 300 ms y agrupa guardados consecutivos. Si cambias un archivo durante la compilación, vuelve a compilar al terminar. Sass escribe en `tmp/application.css` y PostCSS publica `app/assets/builds/application.css`. Si hay un error de Sass, corrige el archivo y guárdalo. Si falló el arranque inicial de Compose, vuelve a iniciar `web` tras corregirlo.
- Hotwire Spark actualiza el CSS publicado, las vistas, los componentes, los helpers, las imágenes, las traducciones, los controladores Stimulus y las vistas previas de Lookbook. Para probarlo, abre `/app/dashboard`, cambia un color en `app/assets/stylesheets/pawcare/_tokens.scss`, guarda y después revierte el cambio. No hace falta compilar a mano.
- Comprueba el estado con `docker compose ps` y sigue el proceso con `docker compose logs -f css web`. Para probar el observador de forma aislada usa `docker compose exec css sh test/watch_css.sh`. Para ver los mensajes de Spark en la consola del navegador agrega `SPARK_LOGGING=true` en `.env.development` y vuelve a ejecutar `docker compose up -d --wait web`.
- Los módulos JS fuera de los controladores Stimulus pueden requerir recargar el navegador. Si cambias un initializer, reinicia web.

Para abrir la consola, migrar o detener los servicios conservando los datos:

```sh
docker compose exec web bin/rails console
docker compose exec web bin/rails db:migrate
docker compose down
```

### Herramientas de desarrollo

Después de cambiar las gemas, reconstruye el servicio con `docker compose up --build -d web`.

- Abre `docker compose exec web bin/rails console` para usar Pry. Ejecuta `ap objeto` para inspeccionarlo con Awesome Print.
- Better Errors y Binding of Caller permiten inspeccionar errores locales. Conserva las restricciones de acceso de la consola de depuración.
- Los correos de desarrollo se guardan en `tmp/letter_opener`. Consulta la [bandeja local](http://localhost:3000/letter_opener) en el puerto configurado para el servicio. Usa datos de prueba y evita exponer el servidor de desarrollo a terceros.

### Controles locales de Git con Overcommit

Git ejecuta los hooks en el equipo donde haces commit y push. Necesitas Docker Compose v2.24 o posterior en ese equipo y Overcommit 0.76.0 en el PATH de Git. Si usas Ruby solo dentro de Docker para Rails, puedes instalar la gema del hook en el equipo con `gem install overcommit -v 0.76.0` sin instalar Rails.

Desde la raíz de cada clon, revisa `.overcommit.yml`, `bin/quality-hooks` y `bin/quality-checks`. Después ejecuta una vez los siguientes comandos. Si usas el bundle local, antepón `bundle exec` a cada comando.

```sh
overcommit --install
overcommit --sign
overcommit --sign pre-commit
overcommit --sign pre-push
```

Cuando cambie una firma, revisa el cambio antes de volver a firmar. Los hooks se instalan en el clon local y no se distribuyen con Git.

| Momento | Controles bloqueantes |
| --- | --- |
| Antes del commit | RuboCop, Reek, ERB Lint, i18n-tasks, ESLint, Stylelint y Prettier sobre la versión preparada en el índice. |
| Antes del push | Repite los controles anteriores por cada árbol distinto que se envía. Añade Brakeman, Bundler Audit, Importmap Audit, Yarn Audit y `bin/docker-test` con PostgreSQL, Database Consistency, compilación de CSS, RSpec y cobertura mínima de líneas del 90 %. Las eliminaciones de referencias se omiten. |

Cada revisión se exporta a un directorio temporal y Compose construye el servicio de pruebas con las plantillas de entorno versionadas. La base de desarrollo queda fuera del proceso. No necesitas levantar el servicio web. El primer build puede tardar y las auditorías requieren red. Si falla un comando, revisa la salida, corrige el problema y vuelve a intentarlo.

Para probar los hooks sin levantar contenedores ejecuta `sh test/quality_hooks.sh`. La prueba usa Git y Overcommit en un repositorio temporal y simula Docker, incluidos los fallos esperados.

## Pruebas y calidad

Para iterar sobre archivos locales con la imagen ya construida usa el servicio `test-local`. Puedes pasar archivos, líneas u opciones de RSpec. No hace falta levantar web.

```sh
docker compose run --rm test-local
docker compose run --rm test-local spec/components/ui/button_component_spec.rb
docker compose run --rm test-local spec/system/pawcare_spec.rb --fail-fast
```

El servicio monta el código local con volúmenes separados para módulos, temporales y CSS compilado. Usa la configuración de prueba y la misma base PostgreSQL de `test`. No ejecutes ambos servicios en paralelo sobre esa base. La cobertura se registra sin exigir el umbral de CI. Una ejecución con argumentos omite la auditoría global de esquema. Se mantienen la preparación de la base, las comprobaciones de aislamiento y la compilación de estilos.

GitHub Actions y los hooks siguen usando `test`, con código de la imagen, auditoría de esquema y cobertura mínima del 90 %. Para reproducir la suite completa sobre una imagen actualizada:

```sh
docker compose run --build --rm test
```

La suite prepara veterinaria_test y ejecuta RSpec con Chromium sin interfaz gráfica. Reserva una base que termine en _test exclusivamente para las pruebas. DatabaseCleaner revierte las transacciones y borra los datos de prueba tras los ejemplos con JavaScript. La cobertura queda en coverage/index.html y las capturas de fallos en tmp/screenshots/.

Para ejecutar controles individuales con web en marcha:

```sh
docker compose exec web bin/rubocop
docker compose exec web bin/brakeman --no-pager
docker compose exec web bin/bundler-audit check --update
docker compose exec web bin/importmap audit
docker compose exec web bundle exec erb_lint --lint-all
docker compose exec web bundle exec i18n-tasks health
docker compose exec web bundle exec reek app
docker compose exec web yarn lint
```

El comando `yarn lint` ejecuta ESLint, Stylelint y Prettier sin modificar archivos. Las traducciones se revisan en `es-MX` y `en`. El control obligatorio `quality (reek)` falla si Reek detecta alguna advertencia en `app/`. El servicio `test` revisa la consistencia de PostgreSQL después de preparar el esquema. Bullet registra consultas en `log/bullet.log` en desarrollo y genera excepciones en pruebas. Strong Migrations usa PostgreSQL 16 como referencia.

En desarrollo abre [Lookbook](http://localhost:3000/lookbook) para consultar las vistas previas de ViewComponent en `spec/components/previews`. Ajusta el puerto según WEB_PORT. Para RSpec usa `type: :component` con `render_inline` o `type: :policy` con los matchers de Pundit. En pruebas de sistema con `js: true`, visita una página HTML y usa `expect(page).to be_axe_clean` para revisar accesibilidad.

## Borrado lógico con Paranoia

Después de actualizar las dependencias, reconstruye el servicio con `docker compose up --build --wait web`. El borrado lógico se activa por modelo. Agrega una columna `deleted_at` de tipo `datetime`, que admita nulos, y un índice en la migración del módulo. Incluye el concern solo en modelos que deban admitir restauración.

```ruby
class Patient < ApplicationRecord
  include SoftDeletable
end
```

- `patient.destroy!` marca la fecha de baja y las consultas normales ocultan el registro. `Patient.with_deleted` incluye todas las filas y `Patient.only_deleted` devuelve las dadas de baja.
- `Patient.restore(id)` recupera el registro original. Autoriza con Pundit tanto la consulta de bajas como la restauración. Revisa las restricciones de unicidad y las asociaciones antes de habilitarlas.
- `delete_all` sobre una relación del modelo realiza una baja lógica sin callbacks. Usa `destroy!` cuando necesites callbacks. `really_destroy!` elimina físicamente el registro.
- El concern no se incluye en `ApplicationRecord`. Las tablas de otros modelos conservan su comportamiento habitual.

## Auditoría de cambios

Audited conserva su inicializador y la exclusión de credenciales. El proyecto no crea una tabla permanente de auditoría. Retirar la migración no elimina tablas ni datos de instalaciones que ya la ejecutaron. Las pruebas usan tablas temporales dentro de una transacción.

Antes de activar `audited` en un modelo, provisiona la tabla `audits` en todos los entornos correspondientes. Selecciona explícitamente los atributos que deben registrarse y excluye secretos. Audited consulta `current_user` cuando está disponible. En procesos en segundo plano usa `Audited::Audit.as_user(actor) { ... }` con un responsable conocido.

## Mission Control Jobs

El [panel local](http://localhost:3000/jobs) permite consultar colas, revisar fallos y reintentar o descartar trabajos de Solid Queue. Solo se carga en desarrollo, staging y producción. No está disponible en pruebas.

Para habilitarlo en desarrollo, define `MISSION_CONTROL_JOBS_USER` y `MISSION_CONTROL_JOBS_PASSWORD` en `.env.development.local` (ignorado por Git). Usa una contraseña exclusiva y reinicia el servicio web. La primera vez ejecuta `docker compose up --build --wait web`. Compose prepara la base independiente `veterinaria_development_queue` y ejecuta el trabajador con Puma. Puedes cambiar el nombre de la base con `POSTGRES_DB_QUEUE` en `.env.development`.

En staging y producción configura ambos secretos en el entorno del servicio o usa las credenciales cifradas de Rails bajo `mission_control.http_basic_auth_user` y `mission_control.http_basic_auth_password`. Las variables de entorno tienen prioridad. Sin credenciales el panel rechaza el acceso. Publica `/jobs` únicamente mediante HTTPS y limita el acceso al personal de operaciones. Si usas un proxy, configura el protocolo reenviado para que Rails reconozca HTTPS.

En cada despliegue prepara las bases con `bin/rails db:prepare` en un proceso separado con el rol de migración. Ejecuta `bin/jobs` como proceso separado o activa `SOLID_QUEUE_IN_PUMA=true` en el servidor web. Evita enviar secretos como argumentos de los trabajos. El filtro del panel solo cubre las claves configuradas.

## Servicios y bibliotecas

### Redis y trabajos en segundo plano

El servicio web de desarrollo arranca Redis dentro de la red de Compose. Redis usa un volumen persistente y no publica puertos en el equipo. Después de actualizar las dependencias ejecuta `docker compose up --build --wait web`.

- Active Job sigue usando Solid Queue. El panel `/jobs` muestra esos trabajos.
- Sidekiq procesa trabajos que incluyen `Sidekiq::Job` en la cola `default`. Inicia el proceso opcional con `docker compose --profile sidekiq up -d sidekiq` y consulta su salida con `docker compose logs -f sidekiq`. La concurrencia predeterminada es 5 y se ajusta mediante `SIDEKIQ_CONCURRENCY`. Dimensiona también el pool de PostgreSQL.
- Fuera de Compose ejecuta `bundle exec sidekiq -C config/sidekiq.yml` con el mismo `REDIS_URL` que el servidor web. Asigna instancias o bases independientes a cada ambiente. Usa una política de memoria `noeviction` para las colas.
- Kredis usa `KREDIS_URL` y el prefijo `veterinaria:<entorno>`. En desarrollo Compose asigna la base 0 a Sidekiq y la 1 a Kredis. Para pruebas con Redis reserva una base exclusiva mediante `KREDIS_TEST_URL`.

### HTTP y archivos

Consulta las [convenciones de seguridad y responsabilidades](docs/seguridad.md) antes de añadir rutas o desplegar. Incluyen HTTPS, hosts permitidos, límites por IP con Redis, CSP, consultas parametrizadas, permisos de PostgreSQL y controles automáticos.

- Wicked PDF usa wkhtmltopdf con UTF-8, JavaScript y lectura de archivos locales desactivados. Usa únicamente plantillas propias y escapa los datos dinámicos. No le entregues HTML ni direcciones remotas de terceros. Fuera de Docker instala wkhtmltopdf y, si hace falta, indica el ejecutable con `WKHTMLTOPDF_PATH`.
- MiniMagick usa ImageMagick con un límite de 15 segundos. Las variantes de Active Storage conservan su procesador habitual.
- Para importar XLSX o XLS carga `require 'roo-xls'`, que registra también Roo. Para exportar XLSX carga `require 'caxlsx'` y usa `Axlsx::Package`. Valida tamaño, formato y origen de los archivos antes de procesarlos.
- Active Storage continúa en disco local hasta definir `AWS_BUCKET` en staging o producción. Configura también `AWS_REGION` y una identidad de AWS con acceso al bucket privado. El SDK resuelve las credenciales. Cambiar el servicio no migra archivos anteriores.
- Faraday usa 3 segundos para abrir conexiones y 10 segundos de espera. Para usar SSH carga `require 'net/ssh'`, configura claves fuera del repositorio y conserva la verificación de la clave del servidor.

### Formularios, datos y gráficas

| Función | Uso |
| --- | --- |
| Pasos y campos anidados | Incluye `Wicked::Wizard` en el controlador correspondiente. Cocoon usa `link_to_add_association` y `link_to_remove_association` con jQuery local. |
| Correo y teléfono | Usa `validates :email, 'valid_email_2/email': true` y `Phonelib.parse`. El país predeterminado es México. |
| Personas y enumeraciones | Usa `has_person_name` con `first_name` y `last_name`. EnumHelp busca traducciones bajo `enums.<modelo>.<atributo>.<valor>`. |
| Direcciones legibles | Agrega FriendlyId al modelo que tenga una columna slug e índice único. Se reservan las rutas de administración y servicios. |
| Importes y zonas | Money usa MXN e I18n. Groupdate inicia la semana el lunes. Geocoder usa kilómetros y HTTPS con un límite de cuatro segundos. Revisa el proveedor antes de enviar domicilios privados. |
| Gráficas | Usa `line_chart` con Chartkick y Chart.js, o `apex_line_chart` con ApexCharts. El prefijo `apex_` evita conflictos entre los helpers. |
| Dependencias directas | Rack, JSON y ERB quedan declarados explícitamente. Conservan las versiones ya resueltas por Bundler. |

## Registros HTTP en producción

Lograge escribe en la salida estándar una línea JSON por acción de controlador a nivel `info`. El nivel se controla con `RAILS_LOG_LEVEL`. Si se configura en `warn` o superior se omiten estos resúmenes. La comprobación de salud `/up` queda excluida. Desarrollo y pruebas conservan los registros habituales de Rails.

Para investigar una petición, busca el valor de la cabecera de respuesta `X-Request-Id` en el campo `request_id`. Cada resumen incluye la fecha UTC, método, controlador, acción y estado. Los tiempos `duration`, `db` y `view` se expresan en milisegundos cuando están disponibles. Si Rails informa una excepción, se conserva solo su clase.

`lib/request_log.rb` limita los campos del resumen. Omite rutas, parámetros, destinos de redirección y mensajes de excepción. Los registros independientes de Rails y de otras bibliotecas mantienen su propio formato y filtrado.

## GitHub Actions

El flujo CI se ejecuta en pull requests, en pushes a main, develop y feature/** y mediante ejecución manual. Comprueba el estilo y las dependencias, construye la imagen de desarrollo, espera a que PostgreSQL y Rails estén saludables y ejecuta las pruebas. Los resultados disponibles se guardan en el artefacto test-results. El volumen de PostgreSQL del runner se elimina al terminar.

Dockerfile.dev corresponde a desarrollo y pruebas. Dockerfile se reserva para producción.

## RuboCop

Después de cambiar el Gemfile, reconstruye el servicio con `docker compose up --build -d web`. El paso de RuboCop de GitHub Actions revisa todo el repositorio con la misma configuración que estos comandos locales.

```sh
docker compose exec web bin/rubocop
docker compose exec web bin/rubocop spec
docker compose exec web bin/rubocop -a
```

El último comando aplica las correcciones que RuboCop clasifica como seguras. Revisa el diff antes de confirmar los cambios. Con Ruby instalado en el equipo puedes ejecutar los mismos comandos sin `docker compose exec web` después de `bundle install`.

- Mantén las líneas en 120 caracteres y los métodos en 15 líneas como máximo. El límite de complejidad ciclomática es 7 y se permiten hasta 4 parámetros posicionales.
- En RSpec, limita cada ejemplo a 10 líneas y 2 expectativas. Evita ejemplos enfocados, pendientes o sin expectativas, y usa dobles verificados.
- Si una regla requiere una excepción, limita la directiva a la sección afectada y documenta el motivo. No se excluyen directorios completos de pruebas del análisis.

## PawCare Vet · Cobalto y marino

Los layouts usan una plantilla HTML común y el selector de tema de Stimulus. La primera visita respeta la preferencia del sistema. El navegador guarda la elección manual en `pawcare.theme`.

| Layout | Acceso |
| --- | --- |
| marketing | `/` con ejemplos interactivos y `/pricing` con recomendaciones por tipo de clínica, sin contratación |
| authentication | `/login`, `/register` y `/forgot-password` comparten la identidad visual y los campos de acceso |
| app | `/app/dashboard` para personal veterinario, con búsqueda, agenda filtrable y detalle de pacientes |
| portal | `/portal/dashboard` para tutores, con filtro por mascota |
| admin | `/admin/dashboard` para administración de la plataforma, con planes, sesiones y casos de soporte |

El resumen clínico usa `Ui::ClinicOverviewComponent`, `Ui::MetricsComponent` y `Ui::WorkspaceToolsComponent`. La agenda alimenta los detalles, las próximas citas y los avisos. El selector guarda la preferencia de idioma en el navegador. El chat y el asistente son demostraciones locales con datos ficticios, sin envío a terceros ni persistencia de mensajes. La impresión respeta el filtro de la agenda.

Las tres rutas de paneles solo se registran en desarrollo y pruebas. En desarrollo, abre directamente las rutas de la tabla para consultar datos ficticios. La pantalla de acceso es común a todos los perfiles. En desarrollo usa solo datos ficticios para probar la visibilidad de contraseña y la casilla Recordar sesión. No se envían credenciales ni se guarda una sesión. En desarrollo, el registro valida la veterinaria y la cuenta en dos pasos. La recuperación revisa el formato del correo. Ninguna de estas vistas previas crea cuentas ni envía mensajes. Antes de habilitarlas en producción se necesitan autenticación, autorización por perfil y consultas acotadas a la empresa, sucursal o tutor. El directorio público y las urgencias quedan fuera de estas rutas.

En [Lookbook](http://localhost:3000/lookbook) abre **PawCare Vet** para probar los botones, iconos, etiquetas, gráfica semanal y navegación. Actualiza las propiedades CSS en `app/assets/stylesheets/pawcare/_tokens.scss` con el servicio `css` activo. El modo oscuro hereda las propiedades comunes. Las fuentes locales son subconjuntos latinos de Inter y Manrope con sus licencias en `app/assets/fonts`.

```erb
<%= ui_button('Guardar', type: :submit, icon: :check) %>
<%= ui_button('Eliminar', family: :danger, variant: :outline, icon: :trash) %>
<%= render Ui::StatusComponent.new('Confirmada', tone: :success) %>
```

Usa etiquetas de texto en los controles. Los símbolos SVG de `app/assets/images/pawcare/icons.svg` son decorativos y heredan el color del texto. Para sumar un icono, añade su símbolo y registra el nombre en `Ui::IconComponent::NAMES`.

## Controles de integración

Consulta las [convenciones de seguridad, arquitectura y autorización](docs/seguridad.md) y el [procedimiento de reporte privado](SECURITY.md).
