# Veterinaria

Rails 8.1, Ruby 3.3.14, PostgreSQL 16 y Node.js 24.14.1. Para trabajar en local basta con Docker y Docker Compose v2.20 o posterior.

## Desarrollo

Desde la raíz del repositorio, copia la plantilla solo si aún no existe un archivo local.

```sh
cp -n .env.example .env
docker compose up --build --wait web
curl -fsS http://localhost:3000/up
```

Abre [la página de salud](http://localhost:3000/up). La aplicación todavía no define una ruta raíz. Si el puerto está ocupado, cambia WEB_PORT en .env y ajusta la URL. PostgreSQL solo se expone en la red interna. El usuario y la contraseña de la plantilla son exclusivos para desarrollo y se aplican al inicializar el volumen por primera vez.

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

## Pruebas y calidad

El servicio test usa una copia del código incluida en la imagen. Reconstruye la imagen con el siguiente comando después de editar el código:

```sh
docker compose run --build --rm test
```

La suite prepara veterinaria_test y ejecuta Rails y RSpec con Chromium sin interfaz gráfica. Reserva una base que termine en _test exclusivamente para las pruebas. DatabaseCleaner revierte las transacciones y borra los datos de prueba tras los ejemplos con JavaScript. La cobertura queda en coverage/index.html y las capturas de fallos en tmp/screenshots/.

Para ejecutar controles individuales con web en marcha:

```sh
docker compose exec web bin/rubocop
docker compose exec web bin/brakeman --no-pager
docker compose exec web bin/bundler-audit check --update
docker compose exec web bin/importmap audit
```

## GitHub Actions

El flujo CI se ejecuta en pull requests, en pushes a main, develop y feature/** y mediante ejecución manual. Comprueba el estilo y las dependencias, construye la imagen de desarrollo, espera a que PostgreSQL y Rails estén saludables y ejecuta las pruebas. Los resultados disponibles se guardan en el artefacto test-results. El volumen de PostgreSQL del runner se elimina al terminar.

Dockerfile.dev corresponde a desarrollo y pruebas. Dockerfile se reserva para producción.
