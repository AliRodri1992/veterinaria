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

Usa nombres en inglés, clases en `CamelCase` y archivos y métodos en `snake_case`. Respeta las rutas de Zeitwerk. Por ejemplo, `Appointments::Schedule` corresponde a `app/services/appointments/schedule.rb`. Crea los directorios opcionales al introducir su primera clase. Mantén los textos visibles en `es-MX` y `en` con las mismas claves de traducción.

En listados usa `policy_scope` y en acciones sobre registros usa `authorize`. Prueba tanto el acceso permitido como el denegado. Coloca los ejemplos RSpec en el directorio equivalente de `spec/` con sufijo `_spec.rb`. Cubre las respuestas HTTP en `spec/requests` y reserva `spec/system` para flujos de usuario. Usa `js: true` cuando el flujo requiera navegador.

## Cobertura de pruebas

SimpleCov exige **90 % de cobertura global de líneas** con el perfil Rails, que incluye archivos Ruby de `app/` y `lib/` aunque la suite no los cargue. Si el resultado queda por debajo del mínimo, el proceso falla incluso cuando pasan los ejemplos.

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

Abre [la página de salud](http://localhost:3000/up). La aplicación todavía no define una ruta raíz. Si el puerto está ocupado, cambia WEB_PORT en .env y ajusta la URL. PostgreSQL solo se expone en la red interna. El usuario y la contraseña de la plantilla son exclusivos para desarrollo y se aplican al inicializar el volumen por primera vez.

Compose carga `.env.development` en `web` y `db`, y `.env.test` en `test`. Si faltan los archivos locales, usa las plantillas versionadas. Ambos entornos comparten servidor, usuario y contraseña. Define `POSTGRES_DB=veterinaria_development` en desarrollo y `POSTGRES_DB=veterinaria_test` en pruebas. Reserva el sufijo `_test` para pruebas. Deja solo los ajustes comunes como `WEB_PORT` en `.env`.

Para ejecutar pruebas usa el servicio `test`. El servicio `web` recibe las variables de desarrollo y Rails rechaza ese nombre de base al cambiar al entorno de pruebas.

El servicio web monta el código local, prepara la base de datos y compila CSS. Para recompilar al editar SCSS, ejecuta en otra terminal:

```sh
docker compose exec web yarn watch:css
```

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
- Overcommit está disponible con `bundle exec overcommit --version`. Para activar los hooks de Git en tu copia local, ejecuta `bundle exec overcommit --install` desde la raíz del repositorio con las gemas de desarrollo instaladas.

## Pruebas y calidad

El servicio test usa una copia del código incluida en la imagen. Reconstruye la imagen con el siguiente comando después de editar el código:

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
