# Identidad personal · Fase 10.2

## Preparación

Usar PostgreSQL 15 o superior. Reconstruir la imagen de desarrollo para instalar bcrypt. El servicio web ejecuta db:prepare al arrancar. Las pruebas utilizan su propia base. No se generan usuarios ni contraseñas de demostración.

```sh
docker compose up --build --wait web
docker compose exec web bin/rails db:migrate:status
docker compose run --rm --build test
```

En desarrollo, abrir /register, crear una cuenta personal y consultar /letter_opener. Solid Queue procesa el correo en el servicio web. Confirmar con la contraseña elegida e iniciar sesión en /login. /account permite revocar dispositivos y cambiar datos de acceso. Para solicitar un enlace nuevo usar /forgot-password.

## Alcance de los datos

- User posee un perfil y una configuración. El correo normalizado permanece reservado después de una baja lógica. La restauración deja la cuenta inactiva. Las operaciones de baja usan destroy! para ejecutar los callbacks.
- UserProfile comparte teléfonos y direcciones polimórficos. Solo este tipo exige company_id nulo. Las claves foráneas de las columnas generadas comprueban la existencia del propietario y la pertenencia empresarial cuando corresponde. Las consultas de datos personales deben partir del perfil autenticado.
- UserSetting permite preferencias de presentación. Las unidades clínicas, la moneda y la hora de operación no dependen del usuario.
- Session persiste el digest del secreto. La cookie cifrada contiene el secreto aleatorio y se limita al host. El UUID público únicamente identifica un dispositivo en /account.
- LoginAttempt registra el resultado interno y una huella HMAC del identificador. No incluir el correo recibido ni tokens en logs. PasswordHistory conserva hasta cinco verificadores anteriores. Ambos registros son de solo lectura en Active Record.
- Las cuentas no otorgan membresías. La [fase 10.3](accesos.md) comprueba el acceso antes de mostrar cada panel. El acceso a Mission Control conserva su protección independiente hasta disponer de la autorización administrativa.

## Operación

Los límites se encuentran en config/security.yml. Las contraseñas deben tener al menos 15 caracteres y ocupar hasta 72 bytes en UTF-8. El control local de patrones comunes se complementa con COMPROMISED_PASSWORDS_FILE, una ruta a un archivo privado de huellas SHA-256 hexadecimales, una por línea. Sin ese archivo solo se aplica la lista incluida y la detección de repeticiones. No enviar contraseñas a servicios externos.

En producción y staging configurar MAIL_FROM, la entrega SMTP y la dirección pública HTTPS como primer nombre de ALLOWED_HOSTS. Ejecutar [Solid Queue](trabajos.md) con `bin/jobs` para consumir la cola `identity`. Los enlaces se generan en el worker a partir del ID, propósito y versión. No se encolan contraseñas ni enlaces. Los enlaces caducan a los 15 minutos para recuperación, 30 minutos para cambio de correo y 24 horas para verificación desde su generación. Mantener el planificador de Solid Queue para la limpieza diaria de sesiones e intentos tras 90 días.

## Actualización y reversión

Las seis primeras migraciones crean las entidades de identidad. Las dos últimas reemplazan las restricciones de phones y addresses en transacciones independientes. Cada columna generada almacenada puede reescribir la tabla y requiere un bloqueo. Programar la actualización en una ventana de mantenimiento con respaldo verificado. El tiempo de espera para obtener el bloqueo está limitado por la configuración de Strong Migrations.

Probar la reversión de ocho pasos únicamente en una base descartable. La fase anterior exige empresa y no acepta perfiles personales. Si existen teléfonos o direcciones personales, incluso con borrado lógico, la reversión de las restricciones fallará. Conservar esos datos y preparar un plan de recuperación antes de revertir. Revertir las migraciones de creación elimina sus tablas.
