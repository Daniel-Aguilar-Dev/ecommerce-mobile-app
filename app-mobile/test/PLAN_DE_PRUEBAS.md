# ECOMMERCE MOBILE APP

## PLAN DE PRUEBAS

## Esquema de pruebas

### Módulo 1. Autenticación y usuarios

Se comprobarán autenticación, permisos por rol, administración de usuarios, cambio seguro de contraseña y auto-registro de clientes.

**Historias de usuario:**

- HU-1.1 Iniciar sesión

- HU-1.2 Gestionar usuarios internos (ADMIN/EMPLEADO)

- HU-1.3 Cambiar contraseña propia

- HU-1.4 Auto-registro de cuenta CLIENTE

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-1.1 | AuthViewModel acepta la sesión ADMINISTRADOR devuelta por autenticación y conserva el usuario | Unitaria | AuthViewModel acepta la sesión ADMINISTRADOR devuelta por autenticación y conserva el usuario. | CP-001<br>`test/unitarias/hu_1_1_test.dart` |
| HU-1.1 | Con un correo válido y contraseña incorrecta se muestra Usuario o contraseña incorrectos | Interfaz | Con un correo válido y contraseña incorrecta se muestra Usuario o contraseña incorrectos; no se establece sesión. | CP-002<br>`test/interfaz/hu_1_1_test.dart` |
| HU-1.1 | El servicio autentica con correo y contraseña válidos y devuelve token y rol CLIENTE | Integración | El servicio autentica con correo y contraseña válidos y devuelve token y rol CLIENTE. | CP-003<br>`integracion/hu_1_1_test.dart` |
| HU-1.2 | Las operaciones de crear, desactivar y cambiar rol propagan el rechazo HTTP 403 al ViewModel y devuelven false | Unitaria | Las operaciones de crear, desactivar y cambiar rol propagan el rechazo HTTP 403 al ViewModel y devuelven false. | CP-004<br>`test/unitarias/hu_1_2_test.dart` |
| HU-1.2 | La navegación del ADMINISTRADOR muestra Usuarios en el menú | Interfaz | La navegación del ADMINISTRADOR muestra Usuarios en el menú; la de EMPLEADO no muestra esa opción. | CP-005<br>`test/interfaz/hu_1_2_test.dart` |
| HU-1.2 | El administrador crea una cuenta EMPLEADO y la recupera por correo con rol y estado activo | Integración | El administrador crea una cuenta EMPLEADO y la recupera por correo con rol y estado activo. | CP-006<br>`integracion/hu_1_2_test.dart` |
| HU-1.3 | El cliente autenticado envía contraseña actual y nueva al endpoint de cambio | Unitaria | El cliente autenticado envía contraseña actual y nueva al endpoint de cambio; propaga un rechazo de contraseña actual incorrecta. | CP-007<br>`test/unitarias/hu_1_3_test.dart` |
| HU-1.3 | El diálogo Cambiar contraseña muestra los campos Contraseña actual y Nueva contraseña, ambos ocultos | Interfaz | El diálogo Cambiar contraseña muestra los campos Contraseña actual y Nueva contraseña, ambos ocultos. | CP-008<br>`test/interfaz/hu_1_3_test.dart` |
| HU-1.3 | La cuenta cambia su contraseña, puede autenticarse con la nueva y el servidor rechaza la anterior | Integración | La cuenta cambia su contraseña, puede autenticarse con la nueva y el servidor rechaza la anterior. | CP-009<br>`integracion/hu_1_3_test.dart` |
| HU-1.4 | El registro envía nombre, apellidos, teléfono, correo y contraseña | Unitaria | El registro envía nombre, apellidos, teléfono, correo y contraseña. Un rechazo de teléfono faltante produce false sin mensaje de éxito. | CP-010<br>`test/unitarias/hu_1_4_test.dart` |
| HU-1.4 | Registro muestra nombre, apellidos, correo, teléfono, contraseña y confirmación | Interfaz | Registro muestra nombre, apellidos, correo, teléfono, contraseña y confirmación. Sin correo presenta Ingresa tu correo; no ofrece selección de rol. | CP-011<br>`test/interfaz/hu_1_4_test.dart` |
| HU-1.4 | El auto-registro crea una cuenta CLIENTE que puede iniciar sesión | Integración | El auto-registro crea una cuenta CLIENTE que puede iniciar sesión; un correo duplicado es rechazado. | CP-012<br>`integracion/hu_1_4_test.dart` |
| HU-1.1 | Ante una cuenta inactiva rechazada por la API, no se establece sesión | Unitaria | Ante una cuenta inactiva rechazada por la API, no se establece sesión. Las listas de navegación separan ADMINISTRADOR, EMPLEADO y CLIENTE. | CP-013<br>`test/unitarias/hu_1_1_test.dart` |
| HU-1.2 | El administrador no puede desactivarse ni cambiar su propio rol | Integración | El administrador no puede desactivarse ni cambiar su propio rol; desactivar otra cuenta impide su acceso y conserva su registro. | CP-014<br>`integracion/hu_1_2_test.dart` |
| HU-1.4 | El registro no envía una selección de rol y comunica el rechazo por correo duplicado | Unitaria | El registro no envía una selección de rol y comunica el rechazo por correo duplicado. | CP-015<br>`test/unitarias/hu_1_4_test.dart` |

### Módulo 2. Gestión de productos

Se comprobarán alta, consulta, búsqueda, modificación y estado de productos, así como administración y restricciones de categorías.

**Historias de usuario:**

- HU-2.1 Registrar producto

- HU-2.2 Consultar productos

- HU-2.3 Consultar detalle de un producto

- HU-2.4 Buscar un producto por código de barras

- HU-2.5 Modificar producto

- HU-2.6 Cambiar estado de un producto

- HU-2.7 Eliminar producto

- HU-2.8 Registrar categoria de productos

- HU-2.9 Consultar categorias de productos

- HU-2.10 Modificar categoria de productos

- HU-2.11 Eliminar categorias de productos

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-2.1 | Las validaciones reutilizables aceptan Coca Cola 600 ml y precio 22.00 | Unitaria | Las validaciones reutilizables aceptan Coca Cola 600 ml y precio 22.00; rechazan el guion, precios 0 y negativos y campos numéricos vacíos. | CP-016<br>`test/unitarias/hu_2_1_test.dart` |
| HU-2.1 | El primer paso del alta muestra nombre, marca, categoría y descripción | Interfaz | El primer paso del alta muestra nombre, marca, categoría y descripción. Validar con nombre vacío muestra su error; nombre y descripción tienen límite visual de 150. | CP-017<br>`test/interfaz/hu_2_1_test.dart` |
| HU-2.1 | El alta multipart persiste SKU, precio y stock | Integración | El alta multipart persiste SKU, precio y stock; un segundo producto con el mismo SKU es rechazado. | CP-018<br>`integracion/hu_2_1_test.dart` |
| HU-2.2 | Los parámetros públicos envían nombre y categoría sin filtros internos | Unitaria | Los parámetros públicos envían nombre y categoría sin filtros internos. Los parámetros del personal incluyen stock bajo y vigencia. | CP-019<br>`test/unitarias/hu_2_2_test.dart` |
| HU-2.2 | El listado vacío del personal presenta una vista de estado sin tarjetas de productos | Interfaz | El listado vacío del personal presenta una vista de estado sin tarjetas de productos. | CP-020<br>`test/interfaz/hu_2_2_test.dart` |
| HU-2.2 | El personal consulta el inventario | Integración | El personal consulta el inventario; una solicitud sin token al inventario privado es rechazada. | CP-021<br>`integracion/hu_2_2_test.dart` |
| HU-2.3 | El DTO público conserva Agotado y stock 0 | Unitaria | El DTO público conserva Agotado y stock 0. El DTO interno conserva stock actual, mínimo y reservado para la vista del personal. | CP-022<br>`test/unitarias/hu_2_3_test.dart` |
| HU-2.3 | El cliente visualiza nombre y precio del detalle público | Interfaz | El cliente visualiza nombre y precio del detalle público; el detalle de gestión muestra el mismo producto con datos internos. Un 404 presenta el estado de error. | CP-023<br>`test/interfaz/hu_2_3_test.dart` |
| HU-2.3 | El detalle público devuelve nombre, precio y stock disponible del producto consultado | Integración | El detalle público devuelve nombre, precio y stock disponible del producto consultado. | CP-024<br>`integracion/hu_2_3_test.dart` |
| HU-2.4 | La búsqueda por SKU devuelve el producto asociado a 7501055300075 | Unitaria | La búsqueda por SKU devuelve el producto asociado a 7501055300075. Un 404 produce null y conserva un mensaje de no encontrado. | CP-025<br>`test/unitarias/hu_2_4_test.dart` |
| HU-2.4 | La vista posterior al escaneo muestra el producto encontrado y sus acciones de consulta/venta | Interfaz | La vista posterior al escaneo muestra el producto encontrado y sus acciones de consulta/venta. Un código inexistente muestra Producto no encontrado. | CP-026<br>`test/interfaz/hu_2_4_test.dart` |
| HU-2.4 | La consulta privada por SKU devuelve el mismo producto identificado por su id | Integración | La consulta privada por SKU devuelve el mismo producto identificado por su id. | CP-027<br>`integracion/hu_2_4_test.dart` |
| HU-2.5 | Una actualización con nombre propio se acepta por el repositorio | Unitaria | Una actualización con nombre propio se acepta por el repositorio; el rechazo de un nombre duplicado se devuelve como error y no como éxito. | CP-028<br>`test/unitarias/hu_2_5_test.dart` |
| HU-2.5 | La edición precarga el nombre y la descripción del producto | Interfaz | La edición precarga el nombre y la descripción del producto; el stock actual se conserva como dato de consulta, sin campo editable Stock actual. | CP-029<br>`test/interfaz/hu_2_5_test.dart` |
| HU-2.5 | La modificación multipart conserva el id y persiste el nuevo precio de venta | Integración | La modificación multipart conserva el id y persiste el nuevo precio de venta. | CP-030<br>`integracion/hu_2_5_test.dart` |
| HU-2.6 | El ViewModel envía PATCH al producto y conserva el mensaje correspondiente a descontinuación o reactivación | Unitaria | El ViewModel envía PATCH al producto y conserva el mensaje correspondiente a descontinuación o reactivación. | CP-031<br>`test/unitarias/hu_2_6_test.dart` |
| HU-2.6 | El diálogo de estado identifica la descontinuación del producto y, al confirmar la acción, presenta Producto descontinuado correctamente | Interfaz | El diálogo de estado identifica la descontinuación del producto y, al confirmar la acción, presenta Producto descontinuado correctamente. | CP-032<br>`test/interfaz/hu_2_6_test.dart` |
| HU-2.6 | Descontinuar conserva el registro privado y lo retira del catálogo público activo | Integración | Descontinuar conserva el registro privado y lo retira del catálogo público activo. | CP-033<br>`integracion/hu_2_6_test.dart` |
| HU-2.7 | La eliminación aceptada devuelve true | Unitaria | La eliminación aceptada devuelve true. Los rechazos por movimientos asociados y falta de permiso devuelven false y conservan el mensaje. | CP-034<br>`test/unitarias/hu_2_7_test.dart` |
| HU-2.7 | Antes de eliminar se muestra ¿Eliminar producto? | Interfaz | Antes de eliminar se muestra ¿Eliminar producto?; al confirmar una respuesta aceptada se muestra Producto eliminado correctamente. | CP-035<br>`test/interfaz/hu_2_7_test.dart` |
| HU-2.7 | La eliminación lógica retira el producto del catálogo público | Integración | La eliminación lógica retira el producto del catálogo público. | CP-036<br>`integracion/hu_2_7_test.dart` |
| HU-2.8 | nombreValidator acepta Bebidas y rechaza Bebidas123 y un nombre vacío | Unitaria | nombreValidator acepta Bebidas y rechaza Bebidas123 y un nombre vacío. | CP-037<br>`test/unitarias/hu_2_8_test.dart` |
| HU-2.8 | El alta de categoría muestra nombre y descripción | Interfaz | El alta de categoría muestra nombre y descripción; vacíos presentan mensajes. Los límites visuales son 25 para nombre y 50 para descripción. | CP-038<br>`test/interfaz/hu_2_8_test.dart` |
| HU-2.8 | El servicio registra una categoría y rechaza el nombre duplicado | Integración | El servicio registra una categoría y rechaza el nombre duplicado. | CP-039<br>`integracion/hu_2_8_test.dart` |
| HU-2.9 | La consulta personal devuelve las categorías recibidas | Unitaria | La consulta personal devuelve las categorías recibidas. Un rechazo de acceso se comunica en el ViewModel. | CP-040<br>`test/unitarias/hu_2_9_test.dart` |
| HU-2.9 | La página de categorías muestra Bebidas cuando existe y una vista de lista vacía al recibir cero registros | Interfaz | La página de categorías muestra Bebidas cuando existe y una vista de lista vacía al recibir cero registros. | CP-041<br>`test/interfaz/hu_2_9_test.dart` |
| HU-2.9 | El listado de categorías incluye las tres categorías creadas, con id y nombre | Integración | El listado de categorías incluye las tres categorías creadas, con id y nombre. | CP-042<br>`integracion/hu_2_9_test.dart` |
| HU-2.10 | La actualización propaga el rechazo de nombre duplicado sin establecer mensaje de éxito | Unitaria | La actualización propaga el rechazo de nombre duplicado sin establecer mensaje de éxito. | CP-043<br>`test/unitarias/hu_2_10_test.dart` |
| HU-2.10 | La edición de categoría precarga nombre y descripción | Interfaz | La edición de categoría precarga nombre y descripción; borrar el nombre y guardar presenta El nombre es obligatorio. | CP-044<br>`test/interfaz/hu_2_10_test.dart` |
| HU-2.10 | La modificación conserva el id de categoría y persiste su descripción actualizada | Integración | La modificación conserva el id de categoría y persiste su descripción actualizada. | CP-045<br>`integracion/hu_2_10_test.dart` |
| HU-2.11 | Una eliminación aceptada devuelve true | Unitaria | Una eliminación aceptada devuelve true. El rechazo de una categoría con productos asociados devuelve false. | CP-046<br>`test/unitarias/hu_2_11_test.dart` |
| HU-2.11 | Eliminar categoría solicita confirmación y muestra Categoría eliminada correctamente al recibir una respuesta aceptada | Interfaz | Eliminar categoría solicita confirmación y muestra Categoría eliminada correctamente al recibir una respuesta aceptada. | CP-047<br>`test/interfaz/hu_2_11_test.dart` |
| HU-2.11 | Se elimina una categoría vacía | Integración | Se elimina una categoría vacía; el servidor rechaza eliminar una categoría con productos. | CP-048<br>`integracion/hu_2_11_test.dart` |
| HU-2.1 | Los límites reutilizables rechazan importes superiores a 999999 y cantidades fuera de rango | Unitaria | Los límites reutilizables rechazan importes superiores a 999999 y cantidades fuera de rango. El ViewModel expone el rechazo de SKU duplicado o categoría requerida recibido del servidor. | CP-049<br>`test/unitarias/hu_2_1_test.dart` |
| HU-2.5 | La edición conserva los valores de stock enviados y propaga la validación de SKU único del servidor | Unitaria | La edición conserva los valores de stock enviados y propaga la validación de SKU único del servidor. | CP-050<br>`test/unitarias/hu_2_5_test.dart` |
| HU-2.8 | La capa de presentación propaga el rechazo de una categoría duplicada y no informa éxito | Unitaria | La capa de presentación propaga el rechazo de una categoría duplicada y no informa éxito. Los límites visuales de nombre y descripción se verifican en interfaz. | CP-051<br>`test/unitarias/hu_2_8_test.dart` |

### Módulo 3. Gestión de entradas

Se comprobarán el registro de entradas, la actualización de existencias, las validaciones del formulario y la consulta del historial por producto.

**Historias de usuario:**

- HU-3.1 Registrar entrada de mercancía

- HU-3.2 Consultar historial de entradas

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-3.1 | La entrada envía producto 8, cantidad 10, costos, proveedor y fecha | Unitaria | La entrada envía producto 8, cantidad 10, costos, proveedor y fecha. Ante cantidad inválida rechazada por la API, el ViewModel devuelve false y deja de guardar. | CP-052<br>`test/unitarias/hu_3_1_test.dart` |
| HU-3.1 | El formulario de entrada muestra fecha, cantidad, precio de compra, precio de venta y proveedor requerido | Interfaz | El formulario de entrada muestra fecha, cantidad, precio de compra, precio de venta y proveedor requerido. Cantidad vacía devuelve un mensaje de validación. | CP-053<br>`test/interfaz/hu_3_1_test.dart` |
| HU-3.1 | Registrar diez unidades de entrada incrementa el stock de diez a veinte y conserva proveedor y detalle en el historial | Integración | Registrar diez unidades de entrada incrementa el stock de diez a veinte y conserva proveedor y detalle en el historial. | CP-054<br>`integracion/hu_3_1_test.dart` |
| HU-3.2 | El repositorio de entradas envía el identificador del producto y convierte proveedor, fecha, usuario y cantidades de la respuesta | Unitaria | El repositorio de entradas envía el identificador del producto y convierte proveedor, fecha, usuario y cantidades de la respuesta. | CP-055<br>`test/unitarias/hu_3_2_test.dart` |
| HU-3.2 | La pantalla de historial identifica el producto seleccionado mediante el texto Historial de entradas para 8 | Interfaz | La pantalla de historial identifica el producto seleccionado mediante el texto Historial de entradas para 8. | CP-056<br>`test/interfaz/hu_3_2_test.dart` |
| HU-3.2 | El historial filtrado por producto contiene sus entradas y excluye los detalles de otro producto | Integración | El historial filtrado por producto contiene sus entradas y excluye los detalles de otro producto. | CP-057<br>`integracion/hu_3_2_test.dart` |
| HU-3.1 | Un rechazo por datos requeridos o falta de autorización devuelve false y expone el mensaje de la API | Unitaria | Un rechazo por datos requeridos o falta de autorización devuelve false y expone el mensaje de la API. | CP-058<br>`test/unitarias/hu_3_1_test.dart` |

### Módulo 4. Gestión de salidas

En este módulo se revisará el registro de pérdidas por merma y la actualización automática del inventario cuando se realiza una venta presencial o se entrega un pedido. También se comprobará que las reservas se respeten y que las anulaciones reviertan los movimientos sin duplicarlos.

**Historias de usuario:**

- HU-4.1 Registrar salida por pérdida o merma

- HU-4.2 Generar salida automática por venta presencial

- HU-4.3 Generar salida automática por entrega de pedido

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-4.1 | El ViewModel envía cantidad, motivo y observaciones | Unitaria | El ViewModel envía cantidad, motivo y observaciones. La aceptación devuelve true y los rechazos por cantidad, motivo o permisos devuelven false. | CP-059<br>`test/unitarias/hu_4_1_test.dart` |
| HU-4.1 | El formulario de merma muestra cantidad, motivo, fecha y observaciones | Interfaz | El formulario de merma muestra cantidad, motivo, fecha y observaciones. Confirmar sin motivo presenta Selecciona un motivo. | CP-060<br>`test/interfaz/hu_4_1_test.dart` |
| HU-4.1 | La merma descuenta tres unidades, conserva motivo y responsable, e incrementa las pérdidas del día en 36 pesos | Integración | La merma descuenta tres unidades, conserva motivo y responsable, e incrementa las pérdidas del día en 36 pesos. | CP-061<br>`integracion/hu_4_1_test.dart` |
| HU-4.2 | El ViewModel conserva una venta aceptada y comunica stock insuficiente sin devolver una venta | Unitaria | El ViewModel conserva una venta aceptada y comunica stock insuficiente sin devolver una venta. | CP-062<br>`test/unitarias/hu_4_2_test.dart` |
| HU-4.2 | Con disponibilidad de una unidad, el formulario de venta impide agregar una segunda y muestra No hay más unidades disponibles | Interfaz | Con disponibilidad de una unidad, el formulario de venta impide agregar una segunda y muestra No hay más unidades disponibles. | CP-063<br>`test/interfaz/hu_4_2_test.dart` |
| HU-4.2 | Una venta presencial de dos unidades descuenta stock y genera una salida vinculada a esa venta | Integración | Una venta presencial de dos unidades descuenta stock y genera una salida vinculada a esa venta. | CP-064<br>`integracion/hu_4_2_test.dart` |
| HU-4.3 | La confirmación devuelve estado Confirmado y conserva el identificador del pedido | Unitaria | La confirmación devuelve estado Confirmado y conserva el identificador del pedido; la reserva y el stock físico se comprueban contra el backend en integración. | CP-065<br>`test/unitarias/hu_4_3_test.dart` |
| HU-4.3 | EMPLEADO ve Escanear QR para entregar | Interfaz | EMPLEADO ve Escanear QR para entregar. CLIENTE no ve la acción de escaneo. | CP-066<br>`test/interfaz/hu_4_3_test.dart` |
| HU-4.3 | Confirmar reserva dos unidades sin descontar stock físico | Integración | Confirmar reserva dos unidades sin descontar stock físico; entregar libera la reserva y genera la salida vinculada a la venta. | CP-067<br>`integracion/hu_4_3_test.dart` |

### Módulo 5. Gestión de carrito de compras

En este módulo se probará el uso del carrito de compras desde la selección de productos hasta la confirmación. Se revisarán los cálculos de cantidades y subtotales, la validación del stock y la creación del pedido.

**Historias de usuario:**

- HU-5.1 Agregar producto al carrito

- HU-5.2 Consultar mi carrito de compras

- HU-5.3 Ajustar cantidad de unidades de un producto

- HU-5.4 Remover producto del carrito

- HU-5.5 Confirmar carrito

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-5.1 | Se agrega una unidad con stock disponible | Unitaria | Se agrega una unidad con stock disponible. Con disponibilidad 5, pedir 6 no agrega; un producto agotado tampoco se agrega. | CP-068<br>`test/unitarias/hu_5_1_test.dart` |
| HU-5.1 | Al agregar desde el detalle público se muestra el mensaje de confirmación con el nombre del producto y el carrito actualiza su total | Interfaz | Al agregar desde el detalle público se muestra el mensaje de confirmación con el nombre del producto y el carrito actualiza su total. | CP-069<br>`test/interfaz/hu_5_1_test.dart` |
| HU-5.1 | Agregar un producto público al carrito Hive persiste cantidad y total sin descontar inventario en el servidor | Integración | Agregar un producto público al carrito Hive persiste cantidad y total sin descontar inventario en el servidor. | CP-070<br>`integracion/hu_5_1_test.dart` |
| HU-5.2 | Los subtotales son precio por cantidad | Unitaria | Los subtotales son precio por cantidad; el total suma las líneas. La actualización consulta nuevamente los productos y la validación consulta el stock del carrito. | CP-071<br>`test/unitarias/hu_5_2_test.dart` |
| HU-5.2 | El carrito muestra producto, cantidad, subtotal y total correspondiente a dos unidades de 22.00 | Interfaz | El carrito muestra producto, cantidad, subtotal y total correspondiente a dos unidades de 22.00. | CP-072<br>`test/interfaz/hu_5_2_test.dart` |
| HU-5.2 | El carrito se conserva al cerrar y reabrir la caja Hive del mismo dispositivo | Integración | El carrito se conserva al cerrar y reabrir la caja Hive del mismo dispositivo; otra caja local inicia vacía. | CP-073<br>`integracion/hu_5_2_test.dart` |
| HU-5.3 | copyWith cambia la cantidad y recalcula el subtotal manteniendo el producto | Unitaria | copyWith cambia la cantidad y recalcula el subtotal manteniendo el producto. La comprobación de stock permite detectar una cantidad mayor a la disponible. | CP-074<br>`test/unitarias/hu_5_3_test.dart` |
| HU-5.3 | CantidadInput cambia de 1 a 2 al aumentar y permite disminuir nuevamente a 1 | Interfaz | CantidadInput cambia de 1 a 2 al aumentar y permite disminuir nuevamente a 1. | CP-075<br>`test/interfaz/hu_5_3_test.dart` |
| HU-5.3 | Actualizar la cantidad a tres persiste en Hive y recalcula el total a 66 pesos | Integración | Actualizar la cantidad a tres persiste en Hive y recalcula el total a 66 pesos. | CP-076<br>`integracion/hu_5_3_test.dart` |
| HU-5.4 | Al quitar un producto de un carrito con dos productos se conserva el restante y el total se recalcula | Unitaria | Al quitar un producto de un carrito con dos productos se conserva el restante y el total se recalcula. | CP-077<br>`test/unitarias/hu_5_4_test.dart` |
| HU-5.4 | Remover el producto desde la tarjeta lo elimina de la vista y presenta Tu carrito está vacío | Interfaz | Remover el producto desde la tarjeta lo elimina de la vista y presenta Tu carrito está vacío. | CP-078<br>`test/interfaz/hu_5_4_test.dart` |
| HU-5.4 | Remover el único producto persiste un carrito vacío con total y contador en cero | Integración | Remover el único producto persiste un carrito vacío con total y contador en cero. | CP-079<br>`integracion/hu_5_4_test.dart` |
| HU-5.5 | La validación del carrito distingue disponibilidad insuficiente de una respuesta válida | Unitaria | La validación del carrito distingue disponibilidad insuficiente de una respuesta válida. La falta de autenticación rechazada al crear pedido no produce éxito. | CP-080<br>`test/unitarias/hu_5_5_test.dart` |
| HU-5.5 | Una confirmación aceptada muestra Pedido 00021 registrado y Estado: pendiente, y vacía el carrito | Interfaz | Una confirmación aceptada muestra Pedido 00021 registrado y Estado: pendiente, y vacía el carrito. | CP-081<br>`test/interfaz/hu_5_5_test.dart` |
| HU-5.5 | Confirmar el carrito crea un pedido pendiente del cliente y permite vaciar el carrito local después de la respuesta exitosa | Integración | Confirmar el carrito crea un pedido pendiente del cliente y permite vaciar el carrito local después de la respuesta exitosa. | CP-082<br>`integracion/hu_5_5_test.dart` |

### Módulo 6. Gestión de pedidos

En este módulo se comprobará el ciclo de vida de los pedidos, desde su creación y consulta hasta su preparación y entrega. También se revisarán las reservas de inventario, los permisos por rol y la identificación mediante código QR.

**Historias de usuario:**

- HU-6.1 Generar pedido

- HU-6.2 Consultar mis pedidos

- HU-6.3 Cancelar pedido pendiente

- HU-6.4 Consultar pedidos entrantes

- HU-6.5 Confirmar pedido

- HU-6.6 Rechazar pedido

- HU-6.7 Marcar pedido como listo para recoger

- HU-6.8 Generar código QR para pedido listo para recoger

- HU-6.9 Escanear código QR del pedido

- HU-6.10 Confirmar entrega mediante código QR

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-6.1 | El DTO del pedido conserva dos unidades a precio 22.00, total 44.00 y estado Pendiente | Unitaria | El DTO del pedido conserva dos unidades a precio 22.00, total 44.00 y estado Pendiente. | CP-083<br>`test/unitarias/hu_6_1_test.dart` |
| HU-6.1 | El listado del pedido generado muestra su folio 00021, artículos, cantidad, estado Pendiente y total 44.00 | Interfaz | El listado del pedido generado muestra su folio 00021, artículos, cantidad, estado Pendiente y total 44.00. | CP-084<br>`test/interfaz/hu_6_1_test.dart` |
| HU-6.1 | Crear el pedido asocia el cliente autenticado, conserva dos unidades en su carrito y no modifica el stock físico | Integración | Crear el pedido asocia el cliente autenticado, conserva dos unidades en su carrito y no modifica el stock físico. | CP-085<br>`integracion/hu_6_1_test.dart` |
| HU-6.2 | La consulta del cliente usa /cliente y conserva cada estado recibido | Unitaria | La consulta del cliente usa /cliente y conserva cada estado recibido; un rechazo de pedido ajeno se propaga sin devolver datos. | CP-086<br>`test/unitarias/hu_6_2_test.dart` |
| HU-6.2 | El listado conserva pedidos Pendiente, Confirmado, Listo para recoger, Entregado y Cancelado y muestra sus artículos | Interfaz | El listado conserva pedidos Pendiente, Confirmado, Listo para recoger, Entregado y Cancelado y muestra sus artículos. | CP-087<br>`test/interfaz/hu_6_2_test.dart` |
| HU-6.2 | Mis pedidos devuelve el pedido del cliente y excluye un pedido perteneciente a otra cuenta | Integración | Mis pedidos devuelve el pedido del cliente y excluye un pedido perteneciente a otra cuenta. | CP-088<br>`integracion/hu_6_2_test.dart` |
| HU-6.3 | Cancelar un pedido aceptado devuelve éxito | Unitaria | Cancelar un pedido aceptado devuelve éxito. Los rechazos de pedido ajeno o de estado no permitido se comunican al ViewModel. | CP-089<br>`test/unitarias/hu_6_3_test.dart` |
| HU-6.3 | El cliente puede cancelar un pedido Pendiente | Interfaz | El cliente puede cancelar un pedido Pendiente; tras una respuesta aceptada se vuelve a cargar y se muestra Cancelado sin acción de cancelar. | CP-090<br>`test/interfaz/hu_6_3_test.dart` |
| HU-6.3 | Cancelar un pedido pendiente conserva su historial con estado cancelado y no descuenta stock físico | Integración | Cancelar un pedido pendiente conserva su historial con estado cancelado y no descuenta stock físico. | CP-091<br>`integracion/hu_6_3_test.dart` |
| HU-6.4 | La bandeja personal envía el filtro de estado | Unitaria | La bandeja personal envía el filtro de estado. Una respuesta sin permiso comunica error y apaga la carga. | CP-092<br>`test/unitarias/hu_6_4_test.dart` |
| HU-6.4 | La bandeja del personal muestra cliente Carlos López y folio 00021 para identificar el pedido | Interfaz | La bandeja del personal muestra cliente Carlos López y folio 00021 para identificar el pedido. | CP-093<br>`test/interfaz/hu_6_4_test.dart` |
| HU-6.4 | El empleado consulta pedidos pendientes y el cliente no puede consultar el listado del personal | Integración | El empleado consulta pedidos pendientes y el cliente no puede consultar el listado del personal. | CP-094<br>`integracion/hu_6_4_test.dart` |
| HU-6.5 | La confirmación aceptada devuelve Confirmado | Unitaria | La confirmación aceptada devuelve Confirmado; los rechazos de stock insuficiente o estado incorrecto devuelven null. | CP-095<br>`test/unitarias/hu_6_5_test.dart` |
| HU-6.5 | Un pedido Pendiente del personal ofrece Confirmar y, tras aceptar el servidor, se muestra Confirmado | Interfaz | Un pedido Pendiente del personal ofrece Confirmar y, tras aceptar el servidor, se muestra Confirmado. | CP-096<br>`test/interfaz/hu_6_5_test.dart` |
| HU-6.5 | Confirmar un pedido persiste estado confirmado y reserva dos unidades | Integración | Confirmar un pedido persiste estado confirmado y reserva dos unidades. | CP-097<br>`integracion/hu_6_5_test.dart` |
| HU-6.6 | El motivo se envía al rechazar | Unitaria | El motivo se envía al rechazar. Una respuesta aceptada conserva Cancelado y una respuesta rechazada por motivo vacío devuelve null. | CP-098<br>`test/unitarias/hu_6_6_test.dart` |
| HU-6.6 | Rechazar abre el diálogo Motivo | Interfaz | Rechazar abre el diálogo Motivo. Al enviar Sin existencias y recibir éxito se actualiza el pedido a Cancelado. | CP-099<br>`test/interfaz/hu_6_6_test.dart` |
| HU-6.6 | Rechazar con motivo cancela el pedido y conserva el motivo en la consulta del cliente | Integración | Rechazar con motivo cancela el pedido y conserva el motivo en la consulta del cliente. | CP-100<br>`integracion/hu_6_6_test.dart` |
| HU-6.7 | Marcar listo devuelve PED_LISTO y su QR | Unitaria | Marcar listo devuelve PED_LISTO y su QR; un rechazo por estado previo incorrecto no produce éxito. | CP-101<br>`test/unitarias/hu_6_7_test.dart` |
| HU-6.7 | Un pedido Confirmado permite Marcar listo | Interfaz | Un pedido Confirmado permite Marcar listo; después de la respuesta se muestra Listo para recoger. | CP-102<br>`test/interfaz/hu_6_7_test.dart` |
| HU-6.7 | El pedido confirmado puede marcarse listo | Integración | El pedido confirmado puede marcarse listo; el cliente obtiene estado listo y código QR. | CP-103<br>`integracion/hu_6_7_test.dart` |
| HU-6.8 | El DTO conserva el QR de un pedido listo y no inventa códigos para pedidos pendientes o confirmados | Unitaria | El DTO conserva el QR de un pedido listo y no inventa códigos para pedidos pendientes o confirmados. | CP-104<br>`test/unitarias/hu_6_8_test.dart` |
| HU-6.8 | Mostrar código QR aparece para un pedido Listo para recoger con código | Interfaz | Mostrar código QR aparece para un pedido Listo para recoger con código; no aparece para Pendiente ni Confirmado. | CP-105<br>`test/interfaz/hu_6_8_test.dart` |
| HU-6.8 | El QR no se expone mientras el pedido está pendiente y sí cuando está listo para el propietario | Integración | El QR no se expone mientras el pedido está pendiente y sí cuando está listo para el propietario. | CP-106<br>`integracion/hu_6_8_test.dart` |
| HU-6.9 | La búsqueda por QR devuelve el pedido identificado | Unitaria | La búsqueda por QR devuelve el pedido identificado. Un código inválido o un rechazo de acceso produce null y un mensaje claro. | CP-107<br>`test/unitarias/hu_6_9_test.dart` |
| HU-6.9 | Simulando el resultado de lectura de QR, se muestra el pedido para verificar cliente, productos y estado | Interfaz | Simulando el resultado de lectura de QR, se muestra el pedido para verificar cliente, productos y estado. Un QR inválido produce un mensaje claro. | CP-108<br>`test/interfaz/hu_6_9_test.dart` |
| HU-6.9 | El personal consulta un pedido listo por su QR | Integración | El personal consulta un pedido listo por su QR; el cliente no tiene acceso a la consulta del personal por QR. | CP-109<br>`integracion/hu_6_9_test.dart` |
| HU-6.10 | La entrega envía el QR y método de pago | Unitaria | La entrega envía el QR y método de pago. La respuesta aceptada conserva Entregado y ventaId; un rechazo no devuelve pedido. | CP-110<br>`test/unitarias/hu_6_10_test.dart` |
| HU-6.10 | La revisión del QR requiere Continuar, seleccionar Efectivo y Confirmar entrega | Interfaz | La revisión del QR requiere Continuar, seleccionar Efectivo y Confirmar entrega. La petición de entrega solo ocurre tras la confirmación explícita. | CP-111<br>`test/interfaz/hu_6_10_test.dart` |
| HU-6.10 | Entregar por QR genera una venta y una salida | Integración | Entregar por QR genera una venta y una salida; repetir la entrega es rechazado y no duplica la salida. | CP-112<br>`integracion/hu_6_10_test.dart` |

### Módulo 7. Ventas

En este módulo se probarán el registro de ventas presenciales y a crédito, la consulta del historial, la anulación y los abonos. Se verificará la consistencia de importes, saldos, responsables e inventario.

**Historias de usuario:**

- HU-7.1 Registrar venta presencial

- HU-7.2 Consultar historial de ventas

- HU-7.3 Anular venta

- HU-7.4 Registrar venta a crédito

- HU-7.5 Registrar pago de venta pendiente

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-7.1 | El DTO de venta conserva líneas, cantidad, precio, subtotal, total y método de pago sin modificar sus importes | Unitaria | El DTO de venta conserva líneas, cantidad, precio, subtotal, total y método de pago sin modificar sus importes. | CP-113<br>`test/unitarias/hu_7_1_test.dart` |
| HU-7.1 | Registrar venta muestra productos | Interfaz | Registrar venta muestra productos; al agregar una unidad y continuar al pago ofrece Efectivo, Tarjeta y Transferencia y el total correspondiente. | CP-114<br>`test/interfaz/hu_7_1_test.dart` |
| HU-7.1 | La venta presencial persiste dos unidades, total de 44 pesos y pago registrado por 44 pesos | Integración | La venta presencial persiste dos unidades, total de 44 pesos y pago registrado por 44 pesos. | CP-115<br>`integracion/hu_7_1_test.dart` |
| HU-7.2 | El ViewModel carga el historial y conserva el origen mediante pedidoId: null para venta directa y un identificador para venta por pedido | Unitaria | El ViewModel carga el historial y conserva el origen mediante pedidoId: null para venta directa y un identificador para venta por pedido. | CP-116<br>`test/unitarias/hu_7_2_test.dart` |
| HU-7.2 | La pestaña Historial muestra las ventas cargadas, folio, productos, total y saldo | Interfaz | La pestaña Historial muestra las ventas cargadas, folio, productos, total y saldo. | CP-117<br>`test/interfaz/hu_7_2_test.dart` |
| HU-7.2 | El historial del personal incluye la venta creada y su detalle se recupera por id | Integración | El historial del personal incluye la venta creada y su detalle se recupera por id. | CP-118<br>`integracion/hu_7_2_test.dart` |
| HU-7.3 | El rechazo de anulación sin motivo devuelve null | Unitaria | El rechazo de anulación sin motivo devuelve null. Una anulación aceptada conserva la venta con estado Anulada y su motivo. | CP-119<br>`test/unitarias/hu_7_3_test.dart` |
| HU-7.3 | Desde el detalle de venta se abre Anular venta y se solicita Motivo de anulación antes de confirmar | Interfaz | Desde el detalle de venta se abre Anular venta y se solicita Motivo de anulación antes de confirmar. | CP-120<br>`test/interfaz/hu_7_3_test.dart` |
| HU-7.3 | Anular conserva la venta con estado ANULADA, restituye stock y marca su salida como revertida | Integración | Anular conserva la venta con estado ANULADA, restituye stock y marca su salida como revertida. | CP-121<br>`integracion/hu_7_3_test.dart` |
| HU-7.4 | La creación a crédito envía cliente, fecha estimada y monto inicial | Unitaria | La creación a crédito envía cliente, fecha estimada y monto inicial; la respuesta conserva saldo y cliente asociados. | CP-122<br>`test/unitarias/hu_7_4_test.dart` |
| HU-7.4 | En el paso de pago, activar venta a crédito muestra selector de cliente, fecha estimada y monto pendiente | Interfaz | En el paso de pago, activar venta a crédito muestra selector de cliente, fecha estimada y monto pendiente. | CP-123<br>`test/interfaz/hu_7_4_test.dart` |
| HU-7.4 | La venta a crédito queda asociada al cliente, fecha esperada y saldo pendiente de 44 pesos | Integración | La venta a crédito queda asociada al cliente, fecha esperada y saldo pendiente de 44 pesos. | CP-124<br>`integracion/hu_7_4_test.dart` |
| HU-7.5 | El modelo distingue pago Pendiente, Parcial y Pagada según el saldo | Unitaria | El modelo distingue pago Pendiente, Parcial y Pagada según el saldo. El ViewModel conserva la misma venta tras un abono. | CP-125<br>`test/unitarias/hu_7_5_test.dart` |
| HU-7.5 | El detalle de venta muestra Historial de abonos y permite abrir Registrar abono a venta con monto, método y Liquidar deuda | Interfaz | El detalle de venta muestra Historial de abonos y permite abrir Registrar abono a venta con monto, método y Liquidar deuda. | CP-126<br>`test/interfaz/hu_7_5_test.dart` |
| HU-7.5 | Un abono de diez pesos reduce el saldo de 44 a 34 y se agrega al historial de la misma venta | Integración | Un abono de diez pesos reduce el saldo de 44 a 34 y se agrega al historial de la misma venta. | CP-127<br>`integracion/hu_7_5_test.dart` |

### Módulo 8. Control de pagos pendientes

En este módulo se revisará el seguimiento de ventas con saldo pendiente para el personal y para cada cliente. Se comprobarán los filtros, los saldos y el historial de pagos, respetando el acceso a la información de cada rol.

**Historias de usuario:**

- HU-8.1 Actualizar una venta pendiente a “Pagada”

- HU-8.2 Consultar ventas con pago pendiente

- HU-8.3 Consultar mis compras con pago pendiente

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-8.1 | Liquidar envía liquidar=true a la venta original, devuelve éxito y vuelve a consultar los pagos pendientes | Unitaria | Liquidar envía liquidar=true a la venta original, devuelve éxito y vuelve a consultar los pagos pendientes. | CP-128<br>`test/unitarias/hu_8_1_test.dart` |
| HU-8.1 | Liquidar saldo completo desde Pagos permite guardar el abono y vuelve a cargar la lista, que deja de mostrar la venta ya pagada | Interfaz | Liquidar saldo completo desde Pagos permite guardar el abono y vuelve a cargar la lista, que deja de mostrar la venta ya pagada. | CP-129<br>`test/interfaz/hu_8_1_test.dart` |
| HU-8.1 | Liquidar la venta deja su saldo en cero y la retira de los pagos pendientes sin crear otra venta | Integración | Liquidar la venta deja su saldo en cero y la retira de los pagos pendientes sin crear otra venta. | CP-130<br>`integracion/hu_8_1_test.dart` |
| HU-8.2 | El filtro local por cliente restringe la cartera recibida | Unitaria | El filtro local por cliente restringe la cartera recibida; las fechas de vencimiento se envían en la consulta del repositorio. | CP-131<br>`test/unitarias/hu_8_2_test.dart` |
| HU-8.2 | El personal ve cliente, total, pagado, saldo y vencimiento | Interfaz | El personal ve cliente, total, pagado, saldo y vencimiento; al abrir la venta ve Historial de pagos y al empleado responsable. | CP-132<br>`test/interfaz/hu_8_2_test.dart` |
| HU-8.2 | El listado de pagos pendientes filtrado por cliente incluye la venta a crédito y su saldo | Integración | El listado de pagos pendientes filtrado por cliente incluye la venta a crédito y su saldo. | CP-133<br>`integracion/hu_8_2_test.dart` |
| HU-8.3 | La consulta del cliente utiliza mis-pendientes y envía el rango de vencimiento, conservando importes e historial recibidos | Unitaria | La consulta del cliente utiliza mis- pendientes y envía el rango de vencimiento, conservando importes e historial recibidos. | CP-134<br>`test/unitarias/hu_8_3_test.dart` |
| HU-8.3 | El cliente visualiza Venta #31, importes e historial propio | Interfaz | El cliente visualiza Venta #31, importes e historial propio; no tiene el botón Registrar abono del personal. | CP-135<br>`test/interfaz/hu_8_3_test.dart` |
| HU-8.3 | Mis pagos pendientes incluye la deuda propia y excluye la deuda creada para otro cliente | Integración | Mis pagos pendientes incluye la deuda propia y excluye la deuda creada para otro cliente. | CP-136<br>`integracion/hu_8_3_test.dart` |

### Módulo 9. Estadísticas y reportes

En este módulo se comprobarán los indicadores financieros y operativos del dashboard. Se revisarán los cálculos por periodo, la utilidad estimada, las alertas de inventario, los adeudos y el acceso exclusivo del administrador.

**Historias de usuario:**

- HU-9.1 Resumen financiero por periodo

- HU-9.2 Utilidad estimada

- HU-9.3 Alertas de stock bajo

- HU-9.4 Clientes con adeudos (pagos pendientes)

- HU-9.5 Control de acceso y cálculo confiable del dashboard

| Historia | Qué se comprueba | Tipo | Criterio de aprobación | Archivo |
| --- | --- | --- | --- | --- |
| HU-9.1 | Cambiar entre Día, Semana y Mes envía el periodo correspondiente y conserva las cifras del resumen devueltas por el servidor | Unitaria | Cambiar entre Día, Semana y Mes envía el periodo correspondiente y conserva las cifras del resumen devueltas por el servidor. | CP-137<br>`test/unitarias/hu_9_1_test.dart` |
| HU-9.1 | El dashboard muestra Día, Semana y Mes y las cifras del resumen | Interfaz | El dashboard muestra Día, Semana y Mes y las cifras del resumen. Seleccionar Día envía periodo DIA al servidor. | CP-138<br>`test/interfaz/hu_9_1_test.dart` |
| HU-9.1 | Una venta de dos unidades incrementa ingresos del día en 44 y costo de mercancía vendida en 24 pesos | Integración | Una venta de dos unidades incrementa ingresos del día en 44 y costo de mercancía vendida en 24 pesos; se consultan día, semana y mes. | CP-139<br>`integracion/hu_9_1_test.dart` |
| HU-9.2 | El DTO del dashboard conserva utilidad positiva o negativa sin recalcularla ni ofrecer una operación para editarla | Unitaria | El DTO del dashboard conserva utilidad positiva o negativa sin recalcularla ni ofrecer una operación para editarla. | CP-140<br>`test/unitarias/hu_9_2_test.dart` |
| HU-9.2 | La utilidad se muestra como texto calculado, sin campos editables, cuando es negativa | Interfaz | La utilidad se muestra como texto calculado, sin campos editables, cuando es negativa. | CP-141<br>`test/interfaz/hu_9_2_test.dart` |
| HU-9.2 | La utilidad del servidor equivale a ingresos menos costo de mercancía vendida menos pérdidas por merma | Integración | La utilidad del servidor equivale a ingresos menos costo de mercancía vendida menos pérdidas por merma. | CP-142<br>`integracion/hu_9_2_test.dart` |
| HU-9.3 | La respuesta de stock bajo se convierte a nombre, stock actual y mínimo | Unitaria | La respuesta de stock bajo se convierte a nombre, stock actual y mínimo; una respuesta sin alertas deja la lista vacía. | CP-143<br>`test/unitarias/hu_9_3_test.dart` |
| HU-9.3 | Las alertas de stock bajo muestran el nombre y Stock 5 · Mínimo 5 devueltos por el dashboard | Interfaz | Las alertas de stock bajo muestran el nombre y Stock 5 · Mínimo 5 devueltos por el dashboard. | CP-144<br>`test/interfaz/hu_9_3_test.dart` |
| HU-9.3 | Al bajar el stock al mínimo aparece la alerta | Integración | Al bajar el stock al mínimo aparece la alerta; una entrada que lo supera retira el producto de las alertas. | CP-145<br>`integracion/hu_9_3_test.dart` |
| HU-9.4 | El dashboard conserva el total adeudado, el saldo por cliente y la fecha estimada recibidos de la API | Unitaria | El dashboard conserva el total adeudado, el saldo por cliente y la fecha estimada recibidos de la API. | CP-146<br>`test/unitarias/hu_9_4_test.dart` |
| HU-9.4 | Los adeudos muestran cliente, saldo y fecha estimada | Interfaz | Los adeudos muestran cliente, saldo y fecha estimada; una fecha vencida resalta el saldo en rojo. | CP-147<br>`test/interfaz/hu_9_4_test.dart` |
| HU-9.4 | La deuda total sube 44 al crear crédito y baja diez al registrar un abono | Integración | La deuda total sube 44 al crear crédito y baja diez al registrar un abono. | CP-148<br>`integracion/hu_9_4_test.dart` |
| HU-9.5 | Solo la navegación ADMINISTRADOR incluye Dashboard | Unitaria | Solo la navegación ADMINISTRADOR incluye Dashboard. Un rechazo de acceso del servidor deja el dashboard sin datos y expone el error. | CP-149<br>`test/unitarias/hu_9_5_test.dart` |
| HU-9.5 | ADMINISTRADOR ve Estadísticas y reportes con Resumen financiero | Interfaz | ADMINISTRADOR ve Estadísticas y reportes con Resumen financiero. EMPLEADO y CLIENTE no tienen Dashboard en la navegación visible. | CP-150<br>`test/interfaz/hu_9_5_test.dart` |
| HU-9.5 | El administrador obtiene los indicadores calculados por el servidor | Integración | El administrador obtiene los indicadores calculados por el servidor; las cuentas CLIENTE y EMPLEADO reciben rechazo al consultar el dashboard. | CP-151<br>`integracion/hu_9_5_test.dart` |
