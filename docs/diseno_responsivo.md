# Diseño responsivo de PawCare

Bootstrap 5.3.9 se carga desde la hoja de entrada de la aplicación. La versión instalada queda registrada en yarn.lock.

- En móvil cada campo ocupa una fila completa de Bootstrap. Sigue la [convención de formularios](formularios.md#un-campo-por-fila-en-móviles).
- Parte de la pantalla más estrecha. Usa filas y columnas de Bootstrap para distribuir campos, filtros y paneles. Coloca el contenido de las tarjetas dentro de cada columna para conservar los márgenes.
- Usa Flexbox para alinear acciones en un eje. Permite que pasen a otra línea cuando se alargue una traducción.
- Reserva CSS Grid para las proporciones de autenticación, la barra lateral, los indicadores alineados y las tarjetas que se ajustan al ancho disponible.
- Reutiliza los tokens de espaciado y ancho de `_tokens.scss`. Los colores de texto, fondo y borde se heredan del tema mediante las variables semánticas de PawCare.
- Usa `Ui::CardGridComponent` para grupos de tres tarjetas que se apilan antes de lg. Mantén el contenido en el componente de cada sección. Los helpers calculan clases de presentación y los parciales reciben sus datos como variables locales.

## Verificación

Ejecuta `bundle exec rspec spec/system/responsive_layout_spec.rb spec/system/authentication_layout_spec.rb spec/system/workspace_menus_spec.rb` con los estilos compilados. Comprueba los dos temas, el espacio reservado para errores, la navegación con teclado y la impresión de la agenda. Las tablas anchas admiten desplazamiento horizontal dentro de su contenedor.
