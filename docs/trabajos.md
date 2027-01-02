# Trabajos en segundo plano

Active Job publica en Solid Queue y PostgreSQL. El proceso de desarrollo se inicia desde Puma. El rol independiente `job` de Kamal ejecuta `bin/jobs` con la misma imagen y configuración de Rails que el rol web. No habilites ambos supervisores en la misma instalación. En las pruebas unitarias Rails conserva su adaptador de prueba.

| Trabajo | Ejecución |
| --- | --- |
| Verificación, recuperación y cambio de correo | `AccountLinkJob` en `identity` tras confirmar la transacción |
| Acuses e invitaciones de la lista de espera | `deliver_later` con el adaptador de Active Job |
| Limpieza de identidad | `IdentityRetentionJob` a las 03:00 en staging y producción |
| Limpieza de trabajos terminados | Cada hora en el minuto 12 en staging y producción |

El trabajador de `config/queue.yml` escucha todas las colas, incluida `default` para los trabajos antiguos de Solid Queue. Tiene tres hilos por proceso y un proceso por defecto. Ajusta `JOB_CONCURRENCY` y el presupuesto de conexiones PostgreSQL antes de aumentar capacidad. La cola de identidad separa la observación de correos y no reserva hilos exclusivos.

Los enlaces se generan al ejecutar el trabajo. Cada intento vuelve a comprobar la versión de la cuenta. Un rechazo SMTP temporal, una conexión rechazada o un tiempo de apertura agotado permiten hasta tres intentos en total, separados por 15 segundos. Ante un fallo ambiguo de lectura, verifica la entrega antes de reintentar desde `/jobs`. Los trabajos fallidos quedan en Solid Queue para revisión. No se registran argumentos del trabajo de identidad.

## Transición desde Sidekiq

Realiza el inventario por entorno **antes de actualizar el código o retirar la imagen anterior**. Si nunca se ejecutaron productores de Sidekiq ni se usó ese perfil en desarrollo, pasa a la actualización local. Conserva la versión y configuración anteriores hasta verificar la transición.

1. Prepara las bases con el rol de migración y confirma la conectividad del nuevo trabajador con PostgreSQL, Redis y SMTP. En Kamal configura `KREDIS_URL` además de `REDIS_URL`, con bases o instancias independientes. Sustituye los hosts de ejemplo en ambos roles.
2. Pausa temporalmente las solicitudes que generan enlaces de cuenta y cualquier otro productor antiguo. Deja que los trabajadores anteriores procesen la cola. Si se requiere un trabajador local, usa el Compose anterior con `docker compose --profile sidekiq up -d sidekiq`.
3. En el entorno anterior, con el bundle anterior y el `REDIS_URL` correcto, ejecuta esta consulta de solo lectura. En Compose puedes anteponer `docker compose exec -T web` al comando mientras el contenedor anterior siga activo. No imprimas los argumentos ni los enlaces.

```bash
bundle exec ruby -rsidekiq -rsidekiq/api -e '
  Sidekiq.configure_client { |c| c.redis = { url: ENV.fetch("REDIS_URL") } }
  counts = {
    queued: Sidekiq::Queue.all.sum(&:size),
    running: Sidekiq::WorkSet.new.size,
    scheduled: Sidekiq::ScheduledSet.new.size,
    retries: Sidekiq::RetrySet.new.size,
    dead: Sidekiq::DeadSet.new.size
  }
  puts counts
  abort "Revisar trabajos pendientes" unless counts.values.all?(&:zero?)
'
```

4. Revisa los trabajos programados, fallidos y en reintento. Resuelve cada caso en la versión anterior. Ante un enlace obsoleto solicita una nueva emisión controlada. Evita copiar cargas serializadas o reenviar mensajes en bloque. Si quedan trabajos sin resolver, pospón el cambio. Repite la consulta después de dos ciclos de latido y confirma que no hay productores activos. Solid Queue no importa trabajos de Redis.
5. Detén ordenadamente el proceso antiguo y verifica de nuevo los contadores. Si usaste el perfil local, ejecuta con el archivo anterior `docker compose --profile sidekiq stop -t 60 sidekiq` y, tras verificar, `docker compose --profile sidekiq rm -f sidekiq`. Conserva Redis y sus volúmenes. No vacíes la base ni las claves de Rack::Attack o Kredis.

## Actualización local

Desde la rama actualizada, reconstruye una vez por el cambio de Gemfile. No hay migraciones nuevas para este cambio.

```bash
docker compose --profile test --profile local config --quiet
docker compose up -d --build --wait web
docker compose ps
docker compose exec web bin/rails runner 'puts AccountLinkJob.queue_adapter_name, AccountLinkJob.queue_name'
docker compose logs --tail 100 web
docker compose run --rm test-local spec/jobs/account_link_job_spec.rb spec/requests/identity_spec.rb
```

El comando de Rails debe mostrar `solid_queue` e `identity`. Comprueba el flujo con una cuenta ficticia en `/letter_opener` y consulta `/jobs` con las credenciales de Mission Control. Para los arranques posteriores basta `docker compose up -d`.

## Despliegue y reversión

En staging y después en producción, ejecuta `bin/rails db:prepare` con el rol de migración. El rol web y el rol job necesitan las mismas variables de bases y secretos de aplicación, incluido el dominio y la configuración de entrega de correo. Usa las credenciales restringidas de ejecución. Comprueba en los logs de `bin/jobs` el arranque de trabajador, despachador y planificador. Verifica una entrega de prueba autorizada y las colas en Mission Control antes de reabrir el tráfico.

Para volver atrás, pausa los productores. Deja que la versión nueva procese los trabajos de identidad pendientes o mantén su trabajador aislado hasta resolverlos. Evita dos planificadores simultáneos. Restaura el código y la configuración anteriores juntos, incluidos el trabajador de Sidekiq para identidad y el supervisor de Solid Queue para las demás tareas. Comprueba ambos motores antes de reanudar solicitudes. Nunca borres volúmenes ni traslades automáticamente las cargas entre motores.
