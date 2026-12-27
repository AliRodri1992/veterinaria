# Convenciones de seguridad

Estas reglas se aplican a los cambios de aplicación y al despliegue en staging y producción. El equipo que introduce una ruta también mantiene sus pruebas de seguridad.

## Responsabilidades

| Responsable | Antes de integrar o desplegar |
| --- | --- |
| Desarrollo | Usa consultas parametrizadas, declara el límite de cada operación sensible y conserva la protección CSRF. Incluye casos permitidos y rechazados en RSpec. |
| Revisión | Comprueba el origen de parámetros, revisa consultas dinámicas, excepciones CSP y alcance de permisos. Investiga cualquier advertencia de Brakeman. |
| Operaciones | Configura DNS, TLS, proxy, dominios, secretos y Redis por ambiente. Vigila los errores de Redis, los 429, los tiempos de espera y el estado de las réplicas. |
| Administración de PostgreSQL | Separa la identidad propietaria de la identidad de ejecución. Aplica permisos y valida las cuatro bases después de migrar. |

## 1. HTTPS y hosts

Define `ALLOWED_HOSTS` con nombres exactos separados por comas, por ejemplo `app.example.org,portal.example.org`. El primer nombre se usa en enlaces de correo. Rails rechaza listas vacías, comodines, esquemas y puertos. Usa un dominio distinto en staging.

Instala certificados válidos antes de publicar. El proxy debe sustituir las cabeceras reenviadas por valores confiables, informar el esquema HTTPS y conservar un Host autorizado. Impide conexiones directas al origen desde Internet. Verifica que la IP que identifica Rails sea la del cliente. Configura el monitor de `/up` con un host permitido y HTTPS, también detrás de Kamal. Una petición HTTP se redirige incluso en esa ruta. HSTS dura un año y se limita al host. Las cookies de sesión usan Secure, HttpOnly y SameSite Lax.

## 2. Límites por IP

Define `REDIS_URL` en staging y producción. Reserva una instancia o base por entorno. Los contadores se comparten entre procesos. En Compose las pruebas usan `THROTTLE_TEST_REDIS_URL` en la base 15 con prefijo aleatorio por ejecución. En desarrollo y pruebas sin Redis se usa memoria local.

| Solicitudes | Máximo | Ventana |
| --- | ---: | ---: |
| Generales salvo `/up` y `/assets/` | 300 | 1 min |
| Panel `/jobs` y subrutas | 60 | 1 min |
| POST `/login` | 10 | 1 min |
| POST `/register` | 5 | 1 h |
| POST `/passwords` | 5 | 15 min |
| POST `/otp` | 5 | 10 min |
| POST `/uploads` y `/rails/active_storage/direct_uploads` | 20 | 1 min |
| `/reports/exports` | 5 | 1 min |

El límite general y el específico se acumulan. El cliente debe respetar los segundos de `Retry-After` ante HTTP 429. Ajusta estos valores con datos de uso real. La caché Redis puede dejar de contabilizar durante una caída. Mantén límites de tráfico, tamaño de peticiones y conexiones en el proxy y protección DDoS con el proveedor.

Los límites reservados para rutas futuras no crean endpoints. Al implementar autenticación, añade una espera progresiva tras cinco fallos por cuenta en quince minutos. Cuenta solo fallos verificados y evita guardar correos o contraseñas en las claves. Mantén independientes los límites por IP.

## 3. Contenido y cabeceras

En pruebas y despliegues carga scripts, estilos y fuentes desde el propio origen. Usa los helpers de Importmap y el nonce de la respuesta. Evita eventos HTML en línea, `html_safe` sobre datos externos y excepciones globales de CSP. Prefiere controladores Stimulus y clases CSS. Prueba la navegación Turbo y los paneles en navegador. El entorno de desarrollo conserva compatibilidad con Spark y Lookbook.

## 4. Consultas SQL

Usa hashes de Active Record o parámetros enlazados para valores externos. Escapa los comodines de LIKE cuando la búsqueda sea literal. Traduce columnas y direcciones de ordenamiento mediante listas cerradas. Rechaza identificadores desconocidos.

```ruby
Language.where(code: params[:code])
term = Language.sanitize_sql_like(params[:q].to_s)
Language.where('name ILIKE ?', "%#{term}%")
column = { 'nombre' => :name, 'codigo' => :code }.fetch(params[:sort], :name)
Language.order(column => :asc)
```

Nunca interpoles parámetros en fragmentos SQL, nombres de tabla, funciones, `order` o `Arel.sql`. Revisa el SQL fijo de mantenimiento con el mismo cuidado. Añade pruebas con comillas, caracteres Unicode y resultados fuera del alcance permitido. Los parámetros permitidos del controlador y el análisis estático complementan las consultas parametrizadas.

## 5. PostgreSQL

Las conexiones Rails tienen un máximo de 15 segundos por sentencia, 3 segundos de espera de bloqueo y 60 segundos de inactividad dentro de transacciones. Las migraciones conservan los límites específicos de Strong Migrations. Divide exportaciones grandes en lotes antes de aumentar los límites.

1. Crea un login exclusivo por ambiente, sin membresías, propiedad de objetos, CREATE sobre la base o el esquema public, ni atributos administrativos. Usa un gestor de secretos. Revisa permisos heredados de PUBLIC en bases antiguas.
2. Ejecuta `bin/rails db:prepare` como propietario en un proceso de migraciones separado. El contenedor web de producción ya no aplica migraciones al iniciar.
3. Después de preparar las bases, ejecuta el siguiente comando como propietario en cada una de ellas (principal, cache, queue y cable). Define `DB_NAME` y `RUNTIME_ROLE` para el destino. El script concede permisos de datos en el esquema public de una base exclusiva de la aplicación. No lo uses en esquemas compartidos. Revisa permisos anteriores por separado.

   ```sh
   psql -X -1 -d "$DB_NAME" -v runtime_role="$RUNTIME_ROLE" -f db/security/runtime.sql
   ```
4. Configura `POSTGRES_HOST`, `POSTGRES_USER` y `POSTGRES_PASSWORD` con el login restringido. Revisa también cualquier URL de conexión que sustituya estos valores. Kamal requiere estos secretos, `ALLOWED_HOSTS`, `REDIS_URL` y `RAILS_MASTER_KEY`.
5. Con las credenciales de ejecución verifica `bin/rails runner 'DatabaseRole.verify_all!'`. El punto de entrada de Docker ejecuta el control para el servidor y trabajadores habituales. Repite el control si usas otro lanzador. La comprobación rechaza privilegios excesivos comunes. Confirma además el acceso de lectura y escritura necesario en cada base.

## 6. Verificación automática

Overcommit valida el código preparado en pre-commit. El trabajo de CI `quality (overcommit)` usa Git y Overcommit en un repositorio temporal con Docker simulado. Comprueba que un fallo de seguridad detenga el push. El trabajo `test` ejecuta los controles reales con Docker. En pre-push y GitHub Actions se ejecutan Brakeman, auditorías de dependencias, `bin/security-check`, las pruebas de permisos en una transacción revertida y la suite RSpec con PostgreSQL y Redis. El control HTTP arranca Rails con un host reservado en modo producción, sin usar credenciales de despliegue. El umbral global de SimpleCov sigue en 90 % de líneas.

Para repetir las pruebas desde la raíz del proyecto usa Docker con las bases de pruebas configuradas en Compose.

```sh
docker compose --profile test build test
docker compose run --rm --no-deps test bin/security-check
docker compose run --rm test
```

La validación automática cubre la aplicación y los servicios de prueba. Antes de publicar comprueba también el certificado, el reenvío del proxy, los permisos reales y la protección de red.
