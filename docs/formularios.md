# Convención de formularios y validaciones

Aplica a todos los formularios nuevos y a los que se modifiquen en la aplicación. Usa como ejemplos el alta de roles en `app/views/roles/index.html.erb` y la vista previa **PawCare Vet → Validaciones de formularios** en [Lookbook](http://localhost:3000/lookbook).

## Responsabilidades

- **Modelo o formulario de Active Model.** Define las reglas en Rails. Reutiliza el modelo de dominio para guardar y un objeto de formulario cuando intervengan varios modelos o pasos. Valida también las solicitudes sin JavaScript.
- **Controlador.** Autoriza la operación, limita los parámetros y conserva el objeto con errores. Ante datos inválidos vuelve a renderizar la vista con estado HTTP 422 (`status: :unprocessable_content`). Mantén abierta la sección afectada. Conserva los valores no sensibles y deja vacías las contraseñas.
- **I18n.** Define los nombres de los atributos y las validaciones en `config/locales/<módulo>/es-MX.yml` y `en.yml`. Usa `activerecord` o `activemodel` según el objeto. Cada traducción de error aporta el motivo, con concordancia y puntuación. Rails agrega el nombre traducido mediante `errors.full_messages_for`. El resultado debe leerse como «Correo electrónico no puede estar vacío.». Evita concatenar textos o repetir el atributo.
- **Vista y ViewComponents.** Usa `ui_form` para abrir el formulario y `ui_field` para cada campo con validaciones. El segundo renderiza `Ui::FormFieldComponent`. En un ViewComponent llama a los helpers mediante `helpers`. Si el control necesita iconos u otra composición especial, reutiliza el componente dentro de su plantilla, como hace `Auth::FieldComponent`.
- **Stimulus.** El controlador `validation` enfoca el primer campo inválido y limpia únicamente el aviso del campo editado. El servidor vuelve a validar en cada envío. Evita duplicar las reglas de negocio en JavaScript.

## Ejemplo de un formulario con errores

El controlador suministra `draft`, la instancia de `Role` que se está creando. Al fallar, pasa la misma instancia a la vista. El contrato de esta ruta utiliza parámetros sin anidar.

```erb
<%= ui_form url: roles_path, data: { turbo: false } do |form| %>
  <%= form.hidden_field :version, value: Current.session.context_version %>
  <% %i[name code].each do |attribute| %>
    <%= ui_field draft, attribute, id: "role-#{attribute}", required: true do |field| %>
      <%= form.text_field attribute, value: draft[attribute], **field.input_options %>
    <% end %>
  <% end %>
  <%= ui_field draft, :scope_type, id: 'role-scope', required: true do |field| %>
    <%= form.select :scope_type, [[t('roles.company'), 'company'], [t('roles.branch'), 'branch']],
                    { selected: draft.scope_type }, field.input_options(base: 'form-select') %>
  <% end %>
  <%= form.submit t('roles.create'), class: 'btn btn-primary' %>
<% end %>
```

- Para rutas con parámetros anidados usa `ui_form model: record` y los helpers del constructor de Rails. En listas y formularios repetidos usa identificadores únicos por instancia y campo.
- `ui_form` conserva los atributos y acciones de Stimulus y añade `novalidate`. Mantén tipos semánticos como `email` y `password`. Evita los avisos emergentes del navegador, `reportValidity()` y las validaciones manuales con `alert()`.
- `required: true` en `ui_field` indica obligatoriedad a las tecnologías de asistencia. Omítelo en campos opcionales. Las reglas de presencia pertenecen al modelo.
- `field.input_options` configura el identificador, la clase Bootstrap y los atributos ARIA. Usa `form-control` para texto, `form-select` para listas y `form-check-input` para casillas. Los errores usan `is-invalid` e `invalid-feedback`, con un mensaje visible por campo enlazado mediante `aria-describedby`. Para errores generales usa una alerta de Bootstrap. Mantén genéricas las respuestas que podrían revelar la existencia de una cuenta.
- Los formularios de búsqueda, selección o acciones sin campos editables también usan `ui_form`. Los controles ocultos y botones no necesitan una etiqueta de error individual. Solo los formularios con `method="dialog"` dedicados a cerrar un diálogo pueden usar la etiqueta HTML directamente. Las demostraciones locales sin persistencia usan mensajes traducidos y el mismo estilo.

## Verificación antes de integrar

Agrega pruebas de solicitud para envíos válidos e inválidos, estado 422, texto traducido, campos conservados y ausencia de secretos. Cubre en pruebas de sistema el foco, la corrección de errores y el envío posterior. Verifica en ambos temas que los mensajes sean legibles y no se superpongan.

```sh
docker compose run --rm test-local spec/conventions/ui_helper_spec.rb spec/components/ui/form_field_component_spec.rb
```

La suite de RSpec que ejecutan Overcommit antes del push y GitHub Actions detecta formularios que omiten el helper en vistas, componentes y helpers. El control de estructura complementa las pruebas de comportamiento de cada pantalla. Valida las traducciones con `bundle exec i18n-tasks health`. Para claves que Rails resuelve dinámicamente, limita cualquier excepción de detección al modelo correspondiente.
