# Convención de formularios y validaciones

Aplica a todos los formularios de la aplicación. Usa como ejemplos el alta de roles en `app/views/roles/index.html.erb` y la vista previa **PawCare Vet → Validaciones de formularios** en [Lookbook](http://localhost:3000/lookbook).

## Responsabilidades

- **Modelo o formulario de Active Model.** Define las reglas en Rails. Reutiliza el modelo de dominio para guardar y un objeto de formulario cuando intervengan varios modelos o pasos. Valida también las solicitudes sin JavaScript.
- **Controlador.** Autoriza la operación, limita los parámetros y conserva el objeto con errores. Ante datos inválidos vuelve a renderizar la vista con estado HTTP 422 (`status: :unprocessable_content`). Mantén abierta la sección afectada. Conserva los valores no sensibles y deja vacías las contraseñas.
- **I18n.** Define los nombres de los atributos y las validaciones en `config/locales/<módulo>/es-MX.yml` y `en.yml`. Usa `activerecord` o `activemodel` según el objeto. Cada traducción de error aporta el motivo, con concordancia y puntuación. Rails agrega el nombre traducido mediante `errors.full_messages_for`. El resultado debe leerse como «Correo electrónico no puede estar vacío.». Evita concatenar textos o repetir el atributo.
- **Vista y ViewComponents.** Usa `ui_form` para abrir el formulario y `ui_field` para cada campo con validaciones. El segundo renderiza `Ui::FormFieldComponent`. En un ViewComponent llama a los helpers mediante `helpers`. Si el control necesita iconos u otra composición especial, reutiliza el componente dentro de su plantilla, como hace `Auth::FieldComponent`.
- **Stimulus.** El controlador `validation` enfoca el primer campo inválido y limpia únicamente el aviso del campo editado. El servidor vuelve a validar en cada envío. Evita duplicar las reglas de negocio en JavaScript.

## Espacio reservado para las validaciones

Todos los formularios deben reservar desde el primer render el espacio que ocuparán sus mensajes de validación. Los campos, las etiquetas y los botones deben conservar su posición al aparecer, cambiar o desaparecer los errores, incluso cuando varios campos fallan a la vez.

- Usa `ui_field` o `Ui::FormFieldComponent`. El componente conserva un contenedor `.pc-field-feedback` debajo de cada control y reserva dos líneas por defecto. El espacio ya forma parte de la separación entre campos.
- Ajusta `--pc-feedback-lines` en el contenedor del campo si sus traducciones necesitan más espacio. Por ejemplo, el consentimiento de la lista de espera reserva hasta cuatro líneas en móviles. Comprueba el mensaje más largo admitido en cada idioma y ancho. Usa altura mínima y permite que el texto crezca con el zoom. Evita alturas fijas, recortes y mensajes superpuestos.
- Solo el mensaje real lleva `role="alert"`, el identificador de error y la clase `invalid-feedback`. Al corregir el campo, elimina el mensaje y su referencia `aria-describedby` y conserva el contenedor vacío. Las validaciones locales de Stimulus siguen la misma regla.
- Si el formulario presenta errores generales de validación, reserva también su espacio desde el inicio. Los campos ocultos y las acciones sin validación individual no necesitan un contenedor por control.

## Un campo por fila en móviles

En todos los formularios, incluidos filtros, diálogos y vistas previas, cada campo visible ocupa una fila completa por debajo de 576 px. Esta regla se aplica también a parciales y ViewComponents nuevos.

- `ui_form` incluye la rejilla Bootstrap `row row-cols-1 g-0`. Usa `gx-3` o `g-3` cuando se necesite separación entre columnas.
- Agrupa etiqueta, control, ayuda y espacio de validación en una misma columna. Usa `col-12 col-sm-6` para pasar a dos columnas desde 576 px o un prefijo mayor si falta espacio. En grupos anidados usa `row row-cols-1 row-cols-sm-2`.
- Cada casilla o interruptor ocupa una fila con su etiqueta. Un grupo de opciones de una misma pregunta constituye un único campo. Los iconos y el botón para mostrar una contraseña permanecen dentro del control. Coloca las acciones del formulario en otra fila en móvil.
- Verifica a 390 y 575 px que los campos ocupen el ancho disponible sin desplazamiento horizontal ni saltos al validar. A 576 px comprueba la distribución prevista para pantallas más anchas.

## Ejemplo de un formulario con errores

El controlador suministra `draft`, la instancia de `Role` que se está creando. Al fallar, pasa la misma instancia a la vista. El contrato de esta ruta utiliza parámetros sin anidar.

```erb
<%= ui_form url: roles_path, data: { turbo: false } do |form| %>
  <%= form.hidden_field :version, value: Current.session.context_version %>
  <% %i[name code].each do |attribute| %>
    <div class="col-12 col-sm-6">
      <%= ui_field draft, attribute, id: "role-#{attribute}", required: true do |field| %>
        <%= form.text_field attribute, value: draft[attribute], **field.input_options %>
      <% end %>
    </div>
  <% end %>
  <div class="col-12">
    <%= ui_field draft, :scope_type, id: 'role-scope', required: true do |field| %>
      <%= form.select :scope_type, [[t('roles.company'), 'company'], [t('roles.branch'), 'branch']],
                      { selected: draft.scope_type }, field.input_options(base: 'form-select') %>
    <% end %>
  </div>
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

En RSpec, compara la posición de los controles y del botón de envío antes del envío inválido, con los errores visibles y después de corregirlos. Prueba en móvil y escritorio. En diálogos con desplazamiento, mide las posiciones respecto al formulario para distinguir el movimiento del contenido del desplazamiento al primer error. Consulta `spec/system/authentication_layout_spec.rb` y `spec/system/waitlist_spec.rb`.

```sh
docker compose run --rm test-local spec/conventions/ui_helper_spec.rb spec/components/ui/form_field_component_spec.rb \
  spec/system/authentication_layout_spec.rb spec/system/waitlist_spec.rb spec/system/workspace_spec.rb
```

La suite de RSpec que ejecutan Overcommit antes del push y GitHub Actions detecta formularios que omiten el helper en vistas, componentes y helpers. El control de estructura complementa las pruebas de comportamiento de cada pantalla. Valida las traducciones con `bundle exec i18n-tasks health`. Para claves que Rails resuelve dinámicamente, limita cualquier excepción de detección al modelo correspondiente.
