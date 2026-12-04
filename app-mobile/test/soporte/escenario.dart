import 'dart:convert';

import 'package:flutter/services.dart' show FontLoader, rootBundle;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:file/memory.dart';

import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
export 'package:ecommerce_app/core/layout/status_view.dart';
export 'package:ecommerce_app/features/productos/presentation/widgets/producto_card.dart';
export 'package:ecommerce_app/features/categorias/presentation/widgets/categoria_card.dart';
import 'package:ecommerce_app/core/network/api_client.dart';
export 'package:ecommerce_app/core/network/api_client.dart';
export 'package:ecommerce_app/core/network/api_exception.dart';
import 'package:ecommerce_app/core/network/authenticated_api_client.dart';
export 'package:ecommerce_app/core/network/authenticated_api_client.dart';
import 'package:ecommerce_app/core/network/public_api_client.dart';
export 'package:ecommerce_app/core/network/public_api_client.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
export 'package:ecommerce_app/core/theme/app_theme.dart';
export 'package:ecommerce_app/core/layout/app_shell.dart';
export 'package:ecommerce_app/core/layout/escaner_page.dart';
export 'package:ecommerce_app/core/ui/cantidad_input.dart';
import 'package:ecommerce_app/core/ui/custom_form_field.dart';
export 'package:ecommerce_app/core/ui/custom_form_field.dart';
export 'package:ecommerce_app/core/validation/nombre_validator.dart';
export 'package:ecommerce_app/core/validation/precio_validator.dart';
export 'package:ecommerce_app/core/validation/numero_positivo_validator.dart';
export 'package:ecommerce_app/core/validation/letras_numeros_validator.dart';
export 'package:ecommerce_app/core/validation/codigo_barras_validator.dart';
import 'package:ecommerce_app/features/auth/domain/auth_repository.dart';
export 'package:ecommerce_app/features/auth/domain/auth_repository.dart';
import 'package:ecommerce_app/features/auth/domain/auth_token_storage.dart';
export 'package:ecommerce_app/features/auth/domain/auth_token_storage.dart';
export 'package:ecommerce_app/features/auth/domain/auth_session.dart';
export 'package:ecommerce_app/features/auth/domain/auth_user.dart';
import 'package:ecommerce_app/features/auth/data/auth_remote_data_source.dart';
export 'package:ecommerce_app/features/auth/data/auth_remote_data_source.dart';
import 'package:ecommerce_app/features/auth/data/repositories/auth_repository_impl.dart';
export 'package:ecommerce_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ecommerce_app/features/auth/data/usuario_interno_data_source.dart';
export 'package:ecommerce_app/features/auth/data/usuario_interno_data_source.dart';
import 'package:ecommerce_app/features/auth/presentation/auth_view_model.dart';
export 'package:ecommerce_app/features/auth/presentation/auth_view_model.dart';
export 'package:ecommerce_app/features/auth/presentation/login_view.dart';
export 'package:ecommerce_app/features/auth/presentation/register_view.dart';
export 'package:ecommerce_app/features/auth/presentation/profile_page.dart';
export 'package:ecommerce_app/features/auth/presentation/usuarios_view_model.dart';
import 'package:ecommerce_app/features/categorias/domain/categoria.dart';
export 'package:ecommerce_app/features/categorias/domain/categoria.dart';
import 'package:ecommerce_app/features/categorias/domain/categoria_repository.dart';
export 'package:ecommerce_app/features/categorias/domain/categoria_repository.dart';
import 'package:ecommerce_app/features/categorias/data/categoria_data_source.dart';
export 'package:ecommerce_app/features/categorias/data/categoria_data_source.dart';
export 'package:ecommerce_app/features/categorias/data/models/categoria_request_dto.dart';
import 'package:ecommerce_app/features/categorias/data/repositories/categoria_repository_impl.dart';
export 'package:ecommerce_app/features/categorias/data/repositories/categoria_repository_impl.dart';
export 'package:ecommerce_app/features/categorias/presentation/categorias_page.dart';
export 'package:ecommerce_app/features/categorias/presentation/widgets/categoria_modals.dart';
import 'package:ecommerce_app/features/categorias/presentation/viewmodel/categoria_view_model.dart';
export 'package:ecommerce_app/features/categorias/presentation/viewmodel/categoria_view_model.dart';
import 'package:ecommerce_app/features/productos/domain/producto.dart';
export 'package:ecommerce_app/features/productos/domain/producto.dart';
import 'package:ecommerce_app/features/productos/domain/producto_public.dart';
export 'package:ecommerce_app/features/productos/domain/producto_public.dart';
import 'package:ecommerce_app/features/productos/domain/producto_repository.dart';
export 'package:ecommerce_app/features/productos/domain/producto_repository.dart';
export 'package:ecommerce_app/features/productos/domain/producto_estado.dart';
import 'package:ecommerce_app/features/productos/data/producto_data_source.dart';
export 'package:ecommerce_app/features/productos/data/producto_data_source.dart';
import 'package:ecommerce_app/features/productos/data/models/producto_response_dto.dart';
export 'package:ecommerce_app/features/productos/data/models/producto_response_dto.dart';
import 'package:ecommerce_app/features/productos/data/models/producto_request_dto.dart';
export 'package:ecommerce_app/features/productos/data/models/producto_request_dto.dart';
export 'package:ecommerce_app/features/productos/data/models/producto_params.dart';
export 'package:ecommerce_app/features/productos/data/models/producto_params_public.dart';
import 'package:ecommerce_app/features/productos/data/repositories/producto_repository_impl.dart';
export 'package:ecommerce_app/features/productos/data/repositories/producto_repository_impl.dart';
import 'package:ecommerce_app/features/productos/presentation/viewmodel/producto_view_model.dart';
export 'package:ecommerce_app/features/productos/presentation/viewmodel/producto_view_model.dart';
export 'package:ecommerce_app/features/productos/presentation/nuevo_producto_page.dart';
export 'package:ecommerce_app/features/productos/presentation/editar_producto_page.dart';
export 'package:ecommerce_app/features/productos/presentation/productos_page.dart';
export 'package:ecommerce_app/features/productos/presentation/detalles_producto_gestion.dart';
export 'package:ecommerce_app/features/productos/presentation/escanear_producto_page_two.dart';
export 'package:ecommerce_app/features/productos/presentation/widgets/producto_dialogs.dart';
import 'package:ecommerce_app/features/carrito/domain/carrito.dart';
export 'package:ecommerce_app/features/carrito/domain/carrito.dart';
import 'package:ecommerce_app/features/carrito/data/carrito_datasource.dart';
export 'package:ecommerce_app/features/carrito/data/carrito_datasource.dart';
import 'package:ecommerce_app/features/carrito/presentation/viewmodel/carrito_view_model.dart';
export 'package:ecommerce_app/features/carrito/presentation/viewmodel/carrito_view_model.dart';
export 'package:ecommerce_app/features/carrito/presentation/carrito_page.dart';
export 'package:ecommerce_app/features/carrito/presentation/detalles_producto.dart';
export 'package:ecommerce_app/features/carrito/presentation/main_menu.dart';
export 'package:ecommerce_app/features/carrito/presentation/widgets/carrito_card.dart';
import 'package:ecommerce_app/features/pedidos/domain/pedido_repository.dart';
export 'package:ecommerce_app/features/pedidos/domain/pedido_repository.dart';
export 'package:ecommerce_app/features/pedidos/domain/pedido_estado.dart';
import 'package:ecommerce_app/features/pedidos/data/pedido_data_source.dart';
export 'package:ecommerce_app/features/pedidos/data/pedido_data_source.dart';
export 'package:ecommerce_app/features/pedidos/data/models/pedido_response_dto.dart';
export 'package:ecommerce_app/features/pedidos/data/models/pedido_request_dto.dart';
import 'package:ecommerce_app/features/pedidos/data/repositories/pedido_repository_impl.dart';
export 'package:ecommerce_app/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:ecommerce_app/features/pedidos/presentation/viewmodel/pedido_view_model.dart';
export 'package:ecommerce_app/features/pedidos/presentation/viewmodel/pedido_view_model.dart';
export 'package:ecommerce_app/features/pedidos/presentation/pedidos_page.dart';
import 'package:ecommerce_app/features/inventario/domain/entrada_repository.dart';
export 'package:ecommerce_app/features/inventario/domain/entrada_repository.dart';
import 'package:ecommerce_app/features/inventario/domain/salida_repository.dart';
export 'package:ecommerce_app/features/inventario/domain/salida_repository.dart';
import 'package:ecommerce_app/features/inventario/data/entrada_data_source.dart';
export 'package:ecommerce_app/features/inventario/data/entrada_data_source.dart';
import 'package:ecommerce_app/features/inventario/data/salida_data_source.dart';
export 'package:ecommerce_app/features/inventario/data/salida_data_source.dart';
import 'package:ecommerce_app/features/inventario/data/entrada_repository_impl.dart';
export 'package:ecommerce_app/features/inventario/data/entrada_repository_impl.dart';
import 'package:ecommerce_app/features/inventario/data/salida_repository_impl.dart';
export 'package:ecommerce_app/features/inventario/data/salida_repository_impl.dart';
export 'package:ecommerce_app/features/inventario/presentation/viewmodel/entrada_view_model.dart';
export 'package:ecommerce_app/features/inventario/presentation/viewmodel/salida_view_model.dart';
export 'package:ecommerce_app/features/inventario/presentation/widgets/entrada_individual_modal.dart';
export 'package:ecommerce_app/features/inventario/presentation/widgets/perdida_individual_modal.dart';
export 'package:ecommerce_app/features/inventario/presentation/historial_entradas_producto.dart';
import 'package:ecommerce_app/features/ventas/domain/venta_repository.dart';
export 'package:ecommerce_app/features/ventas/domain/venta_repository.dart';
export 'package:ecommerce_app/features/ventas/domain/venta.dart';
import 'package:ecommerce_app/features/ventas/data/venta_data_source.dart';
export 'package:ecommerce_app/features/ventas/data/venta_data_source.dart';
export 'package:ecommerce_app/features/ventas/data/models/venta_response_dto.dart';
import 'package:ecommerce_app/features/ventas/data/venta_repository_impl.dart';
export 'package:ecommerce_app/features/ventas/data/venta_repository_impl.dart';
import 'package:ecommerce_app/features/ventas/presentation/venta_view_model.dart';
export 'package:ecommerce_app/features/ventas/presentation/venta_view_model.dart';
export 'package:ecommerce_app/features/ventas/presentation/ventas_page.dart';
import 'package:ecommerce_app/features/pagos/domain/pago_repository.dart';
export 'package:ecommerce_app/features/pagos/domain/pago_repository.dart';
import 'package:ecommerce_app/features/pagos/data/pago_pendiente_data_source.dart';
export 'package:ecommerce_app/features/pagos/data/pago_pendiente_data_source.dart';
import 'package:ecommerce_app/features/pagos/data/pago_repository_impl.dart';
export 'package:ecommerce_app/features/pagos/data/pago_repository_impl.dart';
import 'package:ecommerce_app/features/pagos/presentation/pagos_view_model.dart';
export 'package:ecommerce_app/features/pagos/presentation/pagos_view_model.dart';
export 'package:ecommerce_app/features/pagos/presentation/pagos_page.dart';
import 'package:ecommerce_app/features/reportes/domain/dashboard_repository.dart';
export 'package:ecommerce_app/features/reportes/domain/dashboard_repository.dart';
export 'package:ecommerce_app/features/reportes/domain/dashboard_reporte.dart';
import 'package:ecommerce_app/features/reportes/data/dashboard_data_source.dart';
export 'package:ecommerce_app/features/reportes/data/dashboard_data_source.dart';
import 'package:ecommerce_app/features/reportes/data/dashboard_repository_impl.dart';
export 'package:ecommerce_app/features/reportes/data/dashboard_repository_impl.dart';
import 'package:ecommerce_app/features/reportes/presentation/dashboard_view_model.dart';
export 'package:ecommerce_app/features/reportes/presentation/dashboard_view_model.dart';
export 'package:ecommerce_app/features/reportes/presentation/dashboard_page.dart';
export 'package:ecommerce_app/ventas/domain/metodo_pago.dart';

export 'dart:io';
export 'dart:convert';

export 'package:flutter/material.dart';
export 'package:flutter_test/flutter_test.dart';
export 'package:lucide_icons_flutter/lucide_icons.dart';

// Soporte de pruebas: las respuestas HTTP se controlan; la lógica de la app es real.
// No se implementan reglas de negocio en este archivo para hacer pasar pruebas.

class TokensMemoria implements AuthTokenStorage {
  String? access = 'token-de-prueba';
  String? refresh = 'refresh-de-prueba';
  @override
  Future<void> guardarTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<String?> leerAccessToken() async => access;
  @override
  Future<String?> leerRefreshToken() async => refresh;
  @override
  Future<void> borrarTokens() async {
    access = null;
    refresh = null;
  }
}

class CajaMemoria implements Box<dynamic> {
  final Map<dynamic, dynamic> datos = {};
  @override
  bool containsKey(dynamic key) => datos.containsKey(key);
  @override
  dynamic get(dynamic key, {dynamic defaultValue}) =>
      datos[key] ?? defaultValue;
  @override
  Future<void> put(dynamic key, dynamic value) async {
    datos[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> categoriaJson({
  int id = 3,
  String nombre = 'Bebidas',
  bool productos = false,
}) => {
  'id': id,
  'nombre': nombre,
  'descripcion': 'Bebidas frías',
  'tieneProductos': productos,
  'createdAt': '2026-01-01T10:00:00',
  'updatedAt': '2026-01-02T10:00:00',
  'createdBy': 1,
};
Map<String, dynamic> productoJson({
  int id = 8,
  String nombre = 'Coca-Cola 600 ml',
  int stock = 20,
  int minimo = 5,
  int reservado = 0,
  double precio = 22,
  String estado = 'PROD_ACTIVO',
}) => {
  'id': id,
  'nombre': nombre,
  'descripcion': 'Refresco de 600 ml',
  'marca': 'Coca-Cola',
  'sku': '7501055300075',
  'stockActual': stock,
  'stockMinimo': minimo,
  'stockReservado': reservado,
  'precioVenta': precio,
  'precioCompra': 12.0,
  'costoPromedio': 12.0,
  'unidadMedida': 'PZA',
  'estado': estado,
  'categoria': categoriaJson(),
  'imagenPublicId': 'producto-8',
  'imagenVersion': 1,
  'imagenUrl': 'https://imagenes.pruebas.invalid/producto.png',
  'createdAt': '2026-01-01T10:00:00',
  'updatedAt': '2026-01-02T10:00:00',
  'createdBy': 1,
};
Map<String, dynamic> publicoJson({
  int id = 8,
  String nombre = 'Coca-Cola 600 ml',
  int stock = 20,
  double precio = 22,
  String estado = 'PROD_ACTIVO',
}) => {
  'id': id,
  'nombre': nombre,
  'descripcion': 'Refresco de 600 ml',
  'marca': 'Coca-Cola',
  'sku': '7501055300075',
  'stock': stock,
  'precio': precio,
  'unidadMedida': 'PZA',
  'estado': estado,
  'categoria': categoriaJson(),
  'imagen': 'https://imagenes.pruebas.invalid/producto.png',
  'estadoStock': stock == 0 ? 'Agotado' : 'Disponible',
};
Map<String, dynamic> pedidoJson({
  int id = 21,
  String estado = 'PED_PENDIENTE',
  String? qr,
  int cantidad = 2,
  int clienteId = 5,
}) => {
  'id': id,
  'estado': estado,
  'costo': cantidad * 22.0,
  'fecha': '2026-01-01T10:00:00',
  'numPedido': id,
  'textPedido': id.toString().padLeft(5, '0'),
  'clienteId': clienteId,
  'clienteNombre': 'Carlos López',
  'codigoQr': qr,
  'entregable': estado == 'PED_LISTO',
  'createdAt': '2026-01-01T10:00:00',
  'updatedAt': '2026-01-02T10:00:00',
  'ventaId': estado == 'PED_ENTREGADO' ? 31 : null,
  'carrito': {
    'cantidad': cantidad,
    'items': [
      {'cantidad': cantidad, 'producto': productoJson()},
    ],
  },
};
Map<String, dynamic> ventaJson({
  int id = 31,
  double saldo = 44,
  bool credito = true,
  String estado = 'VIGENTE',
  int? pedidoId,
}) => {
  'id': id,
  'pedidoId': pedidoId,
  'fechaVenta': '2026-01-01T10:00:00',
  'responsable': 'empleado01',
  'clienteId': 5,
  'cliente': 'Carlos López',
  'credito': credito,
  'fechaPagoEsperada': '2026-01-10',
  'estado': estado,
  'motivoAnulacion': estado == 'ANULADA' ? 'Error de captura' : null,
  'fechaAnulacion': estado == 'ANULADA' ? '2026-01-02T10:00:00' : null,
  'total': 44.0,
  'saldoPendiente': saldo,
  'utilidad': 20.0,
  'detalles': [
    {
      'productoId': 8,
      'productoNombre': 'Coca-Cola 600 ml',
      'cantidad': 2,
      'precioUnitario': 22.0,
      'subtotal': 44.0,
    },
  ],
  'pagos': saldo < 44
      ? [
          {
            'id': 1,
            'monto': 44 - saldo,
            'metodo': 'M_EFECTIVO',
            'fechaPago': '2026-01-02T10:00:00',
          },
        ]
      : [],
};
Map<String, dynamic> pagoJson({
  int ventaId = 31,
  int clienteId = 5,
  String cliente = 'Carlos López',
  double saldo = 34,
}) => {
  'ventaId': ventaId,
  'clienteId': clienteId,
  'cliente': cliente,
  'fechaVenta': '2026-01-01T10:00:00',
  'fechaPagoEsperada': '2026-01-10',
  'total': 44.0,
  'montoPagado': 44 - saldo,
  'saldoPendiente': saldo,
  'historial': [
    {
      'id': 1,
      'monto': 44 - saldo,
      'metodo': 'M_EFECTIVO',
      'fechaPago': '2026-01-02T10:00:00',
      'registradoPorId': 2,
      'registradoPor': 'empleado01',
    },
  ],
};
Map<String, dynamic> entradaJson({int cantidad = 10}) => {
  'id': 41,
  'fecha': '2026-01-01T10:00:00',
  'proveedor': 'Proveedor Centro',
  'usuarioResponsable': 'admin01',
  'detalles': [
    {
      'id': 1,
      'productoId': 8,
      'productoNombre': 'Coca-Cola 600 ml',
      'cantidad': cantidad,
      'precioUnitario': 12.0,
      'precioVenta': 22.0,
    },
  ],
};
Map<String, dynamic> dashboardJson({double utilidad = 80}) => {
  'fechaInicio': '2026-01-01',
  'fechaFin': '2026-01-31',
  'ingresosVentas': 220.0,
  'comprasMercancia': 120.0,
  'costoMercanciaVendida': 120.0,
  'perdidasMermas': 20.0,
  'utilidadEstimada': utilidad,
  'stockBajo': [
    {'nombre': 'Coca-Cola 600 ml', 'stockActual': 5, 'stockMinimo': 5},
  ],
  'totalAdeudos': 34.0,
  'adeudosPorCliente': [
    {
      'cliente': 'Carlos López',
      'montoPendiente': 34.0,
      'fechaPagoEsperada': '2026-01-10',
    },
  ],
};
Map<String, dynamic> sesionJson(String rol) => {
  'token': 'token-de-prueba',
  'tipo': 'Bearer',
  'refreshToken': 'refresh-de-prueba',
  'usuario': {
    'id': rol == 'CLIENTE'
        ? 5
        : rol == 'EMPLEADO'
        ? 2
        : 1,
    'correo': rol == 'CLIENTE'
        ? 'cliente01@pruebas.test'
        : rol == 'EMPLEADO'
        ? 'empleado01@pruebas.test'
        : 'admin01@pruebas.test',
    'rol': rol,
  },
};

class PedidosSinEventos extends PedidoRepositoryImpl {
  PedidosSinEventos({required super.dataSource});
  final eventos = StreamController<String>.broadcast();
  @override
  Stream<String> escucharCambiosPersonal() => eventos.stream;
}

// Cache de imágenes en memoria: sin HTTP, archivos del sistema ni plugins.
class CacheImagenesPrueba extends BaseCacheManager with ImageCacheManager {
  final archivo = MemoryFileSystem().file('/producto.png')
    ..writeAsBytesSync(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAFUlEQVR4nGP8//8/AzbAhFV00EoAAFbUAw037MyjAAAAAElFTkSuQmCC',
      ),
    );
  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) => Stream.value(FileInfo(archivo, FileSource.Cache, DateTime(2100), url));
  @override
  Stream<FileResponse> getImageFile(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
    int? maxHeight,
    int? maxWidth,
  }) => getFileStream(
    url,
    key: key,
    headers: headers,
    withProgress: withProgress,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Escenario {
  bool _imagenesPreparadas = false;
  final observadorEscaner = ObservadorEscanerPrueba();
  final List<http.Request> solicitudes = [];
  final Map<String, List<http.Response>> respuestas = {};
  final tokens = TokensMemoria();
  final caja = CajaMemoria();
  late final http.Client cliente = MockClient((r) async {
    solicitudes.add(r);
    final full =
        '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}';
    final key = respuestas.containsKey(full)
        ? full
        : '${r.method} ${r.url.path}';
    final list = respuestas[key];
    if (list == null || list.isEmpty)
      throw StateError('Petición sin respuesta configurada: $full');
    return list.length > 1 ? list.removeAt(0) : list.single;
  });
  late final api = ApiClient(
    baseUrl: 'https://pruebas.invalid',
    httpClient: cliente,
  );
  late final authRepo = AuthRepositoryImpl(
    remoteDataSource: AuthRemoteDataSource(apiClient: api),
    tokenStorage: tokens,
  );
  late final auth = AuthViewModel(authRepository: authRepo);
  late final protegida = AuthenticatedApiClient(
    apiClient: api,
    tokenStorage: tokens,
    authRepository: authRepo,
    onSessionExpired: auth.expirarSesion,
  );
  late final publica = PublicApiClient(apiClient: api);
  late final productos = ProductoRepositoryImpl(
    datasource: ProductoDataSource(
      apiClientAuth: protegida,
      apiClientPublic: publica,
    ),
  );
  late final categorias = CategoriaRepositoryImpl(
    datasource: CategoriaDataSource(
      apiClientAuth: protegida,
      apiClientPublic: publica,
    ),
  );
  late final pedidos = PedidosSinEventos(
    dataSource: PedidoDataSource(apiClient: protegida),
  );
  late final entradas = EntradaRepositoryImpl(
    dataSource: EntradaDataSource(apiClient: protegida),
  );
  late final salidas = SalidaRepositoryImpl(
    dataSource: SalidaDataSource(apiClient: protegida),
  );
  late final ventas = VentaRepositoryImpl(
    dataSource: VentaDataSource(apiClient: protegida),
  );
  late final pagos = PagoRepositoryImpl(
    dataSource: PagoPendienteDataSource(apiClient: protegida),
  );
  late final dashboard = DashboardRepositoryImpl(
    source: DashboardDataSource(api: protegida),
  );
  late final usuarios = UsuarioInternoDataSource(api: protegida);
  late final carrito = CarritoViewModel(
    productoRepository: productos,
    carritoDatasource: CarritoLocalDatasource(db: caja),
  );
  late final pedidoVM = PedidoViewModel(pedidoRepository: pedidos);
  late final productoVM = ProductoViewModel(productoRepository: productos);
  late final categoriaVM = CategoriaViewModel(categoriaRepository: categorias);
  late final ventaVM = VentaViewModel(
    ventaRepository: ventas,
    productoRepository: productos,
  );
  late final pagosVM = PagosViewModel(repository: pagos);
  late final dashboardVM = DashboardViewModel(repository: dashboard);

  Escenario() {
    ok('GET', '/api/v1/productos', [productoJson()]);
    ok('GET', '/api/v1/productos/public', [publicoJson()]);
    ok('GET', '/api/v1/productos/public/marcas', ['Coca-Cola']);
    ok('GET', '/api/v1/productos/id/8', productoJson());
    ok('GET', '/api/v1/productos/public/8', publicoJson());
    ok('GET', '/api/v1/productos/sku/7501055300075', productoJson());
    ok('GET', '/api/v1/categorias', [categoriaJson()]);
    ok('GET', '/api/v1/categorias/public', [categoriaJson()]);
    ok('GET', '/api/v1/pedidos/cliente', [pedidoJson()]);
    ok('GET', '/api/v1/pedidos/personal', [pedidoJson()]);
    respuestas['GET /api/v1/pedidos/personal/stream'] = [
      http.Response('', 200, headers: {'content-type': 'text/event-stream'}),
    ];
    ok('GET', '/api/v1/ventas', [ventaJson()]);
    ok('GET', '/api/v1/ventas/clientes', [
      {'id': 5, 'nombre': 'Carlos López', 'correo': 'carlos.lopez@gmail.com'},
    ]);
    ok('GET', '/api/v1/pagos/pendientes', [pagoJson()]);
    ok('GET', '/api/v1/pagos/mis-pendientes', [pagoJson()]);
    ok('GET', '/api/v1/reportes/dashboard', dashboardJson());
    ok('GET', '/api/v1/usuarios', [
      {
        'id': 2,
        'nombre': 'Empleado',
        'apellidos': 'Prueba',
        'correo': 'empleado01@pruebas.test',
        'telefono': '7771234567',
        'rol': 'EMPLEADO',
        'activo': true,
      },
    ]);
    ok('GET', '/api/v1/entradas', [entradaJson()]);
    ok('POST', '/api/v1/productos/public/validar/producto/8', 20);
    ok('POST', '/api/v1/productos/public/validar/carrito', []);
  }
  void ok(
    String metodo,
    String ruta,
    Object? data, {
    String mensaje = 'Operación correcta',
    int status = 200,
  }) {
    respuestas['$metodo $ruta'] = [
      http.Response(
        jsonEncode({'success': true, 'message': mensaje, 'data': data}),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    ];
  }

  void error(
    String metodo,
    String ruta,
    String mensaje, {
    int status = 400,
    Map<String, String> campos = const {},
  }) {
    respuestas['$metodo $ruta'] = [
      http.Response(
        jsonEncode({
          'success': false,
          'message': mensaje,
          'errors': campos,
          'fieldErrors': campos,
        }),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    ];
  }

  Future<void> sesion([String rol = 'ADMINISTRADOR']) async {
    ok('POST', '/api/v1/auth/login', sesionJson(rol));
    await auth.iniciarSesion(
      correo: sesionJson(rol)['usuario']['correo'] as String,
      contrasena: rol == 'CLIENTE' ? 'Cliente123*' : 'Admin123*',
    );
  }

  Map<String, dynamic> cuerpoUltimo() =>
      jsonDecode(solicitudes.last.body) as Map<String, dynamic>;
  Producto get producto =>
      ProductoResponseDto.fromJson(productoJson()).toDomainPrueba();
  ProductoPublic get publico => Carrito.fromJson({
    'cantidad': 1,
    'items': [
      {'cantidad': 1, 'producto': publicoJson()},
    ],
  }).items.single.producto;
  void cerrar() {
    auth.dispose();
    carrito.dispose();
    pedidoVM.dispose();
    pedidos.eventos.close();
    productoVM.dispose();
    categoriaVM.dispose();
    ventaVM.dispose();
    pagosVM.dispose();
    dashboardVM.dispose();
    cliente.close();
  }

  Widget pantalla(Widget pagina) => MultiProvider(
    providers: [
      Provider<AuthRepository>.value(value: authRepo),
      Provider<AuthenticatedApiClient>.value(value: protegida),
      Provider<ProductoRepository>.value(value: productos),
      Provider<CategoriaRepository>.value(value: categorias),
      Provider<PedidoRepository>.value(value: pedidos),
      Provider<EntradaRepository>.value(value: entradas),
      Provider<SalidaRepository>.value(value: salidas),
      Provider<VentaRepository>.value(value: ventas),
      Provider<PagoRepository>.value(value: pagos),
      Provider<DashboardRepository>.value(value: dashboard),
      ChangeNotifierProvider<AuthViewModel>.value(value: auth),
      ChangeNotifierProvider<CarritoViewModel>.value(value: carrito),
      ChangeNotifierProvider<PedidoViewModel>.value(value: pedidoVM),
    ],
    child: MaterialApp(
      theme: ECommerceAppTheme.build(),
      navigatorObservers: [observadorEscaner],
      home: Scaffold(body: pagina),
    ),
  );
  Future<void> montar(
    WidgetTester tester,
    Widget pagina, {
    String rol = 'ADMINISTRADOR',
  }) async {
    if (!_imagenesPreparadas) {
      _imagenesPreparadas = true;
      // Asignar antes de cualquier lectura evita inicializar DefaultCacheManager
      // y sus plugins de carpetas/almacenamiento nativo en widget tests.
      CachedNetworkImageProvider.defaultCacheManager = CacheImagenesPrueba();
      addTearDown(() {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
        // Cada escenario instala su propia caché simulada. No se restaura una
        // caché nativa: construirla iniciaría plugins fuera del entorno de prueba.
      });
    }
    // El codec de imágenes usa trabajo del motor que pumpAndSettle no espera.
    // Resolverlo en runAsync deja la imagen lista en ImageCache antes de dibujar.
    await tester.runAsync(() async {
      await cargarFuentesPrueba();
      await precargarImagenPrueba();
    });
    await sesion(rol);
    await initializeDateFormatting('es_MX');
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(pantalla(pagina));
    await asentar(tester);
  }
}

extension ProductoParaPrueba on ProductoResponseDto {
  Producto toDomainPrueba() => Producto(
    id: id,
    nombre: nombre,
    descripcion: descripcion,
    marca: marca,
    sku: sku,
    stockActual: stockActual,
    stockMinimo: stockMinimo,
    stockReservado: stockReservado,
    precioVenta: precioVenta,
    precioCompra: precioCompra,
    unidadMedia: unidadMedia,
    estado: estado,
    costoPromedio: costoPromedio,
    categoria: Categoria(
      id: categoria.id,
      nombre: categoria.nombre,
      descripcion: categoria.descripcion,
      tieneProductos: categoria.tieneProductos,
    ),
    imagenPublicId: imagenPublicId,
    imagenVersion: imagenVersion,
    imagenUrl: imagenUrl,
    createdAt: createdAt,
    updatedAt: updatedAt,
    createdBy: createdBy,
    updatedBy: updatedBy,
  );
}

Future<void>? _fuentesPrueba;
Future<void> cargarFuentesPrueba() => _fuentesPrueba ??= (() async {
  // El tema usa esta familia; Ahem, la fuente de widget tests, altera sus medidas.
  final loader = FontLoader('PlusJakartaSans');
  for (final variante in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(
      rootBundle.load(
        'assets/fonts/plus_jakarta_sans/PlusJakartaSans-$variante.ttf',
      ),
    );
  }
  await loader.load();
})();

Future<void> precargarImagenPrueba() async {
  const provider = CachedNetworkImageProvider(
    'https://imagenes.pruebas.invalid/producto.png',
  );
  final stream = provider.resolve(ImageConfiguration.empty);
  final listo = Completer<void>();
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (imagen, sincrona) {
      // El listener recibe su propia referencia; ImageCache conserva la suya.
      imagen.dispose();
      if (!listo.isCompleted) listo.complete();
    },
    onError: (Object error, StackTrace? stack) {
      if (!listo.isCompleted) listo.completeError(error, stack);
    },
  );
  stream.addListener(listener);
  try {
    await listo.future.timeout(const Duration(seconds: 5));
  } finally {
    stream.removeListener(listener);
  }
}

Future<void> asentar(WidgetTester tester) => tester.pumpAndSettle(
  const Duration(milliseconds: 100),
  EnginePhase.sendSemanticsUpdate,
  const Duration(seconds: 5),
);
Future<void> pulsar(WidgetTester tester, String texto) async {
  final coincidencias = find.text(texto);
  expect(
    coincidencias,
    findsWidgets,
    reason: 'Debe existir el control: $texto',
  );
  final target = coincidencias.last;
  bool dentroDePantalla() {
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    return (Offset.zero & size).contains(tester.getCenter(target));
  }

  // ensureVisible también desplaza los PageView que contienen al control.
  // No se debe mover una pestaña para alcanzar un botón que ya está en pantalla.
  if (!dentroDePantalla()) await tester.ensureVisible(target);
  if (target.hitTestable().evaluate().isEmpty &&
      find.byType(SnackBar).evaluate().isNotEmpty) {
    // La notificación flotante del escaneo puede cubrir el siguiente botón.
    // Cerrarla con su botón visible reproduce lo que haría el usuario.
    final cerrar = find
        .descendant(
          of: find.byType(SnackBar),
          matching: find.byType(IconButton),
        )
        .last;
    expect(
      cerrar.hitTestable(),
      findsOneWidget,
      reason: 'La notificación debe poder cerrarse.',
    );
    await tester.tap(cerrar);
    await asentar(tester);
    if (!dentroDePantalla()) await tester.ensureVisible(target);
  }
  expect(
    target.hitTestable(),
    findsOneWidget,
    reason: 'El control debe estar visible y recibir el toque.',
  );
  await tester.tap(target);
  await asentar(tester);
}

Future<void> llenar(WidgetTester tester, int indice, String texto) async {
  final campo = find.byType(TextFormField).at(indice);
  await tester.ensureVisible(campo);
  await tester.enterText(campo, texto);
}

Future<File> imagenTemporal() async {
  final carpeta = await Directory.systemTemp.createTemp('ecommerce_prueba_');
  return File('${carpeta.path}/producto.png').writeAsBytes(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAFUlEQVR4nGP8//8/AzbAhFV00EoAAFbUAw037MyjAAAAAElFTkSuQmCC',
    ),
  );
}

ProductoRequestDto solicitudProducto({
  String nombre = 'Coca Cola 600 ml',
  int stock = 20,
  double precio = 22,
}) => ProductoRequestDto(
  nombre: nombre,
  descripcion: 'Refresco de 600 ml',
  marca: 'Coca Cola',
  sku: '7501055300075',
  stockActual: stock,
  stockMinimo: 5,
  stockReservado: 0,
  precioVenta: precio,
  precioCompra: 12,
  unidadMedia: 'PZA',
  categoria: const {'id': 3},
);
Future<void> montarDialogo(
  Escenario e,
  WidgetTester tester,
  Widget dialogo,
) async {
  await e.montar(
    tester,
    Builder(
      builder: (context) => FilledButton(
        onPressed: () =>
            showDialog<void>(context: context, builder: (_) => dialogo),
        child: const Text('Abrir diálogo'),
      ),
    ),
  );
  await pulsar(tester, 'Abrir diálogo');
}

Future<void> abrirMenu(WidgetTester tester) async {
  final scaffold = find.byWidgetPredicate(
    (w) => w is Scaffold && w.drawer != null,
  );
  tester.state<ScaffoldState>(scaffold).openDrawer();
  await asentar(tester);
}

class ObservadorEscanerPrueba extends NavigatorObserver {
  String? codigo;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final resultado = codigo;
    if (resultado == null || previousRoute == null) return;
    codigo = null;
    // La ruta ya pertenece al Navigator; la microtarea evita su bloqueo interno.
    scheduleMicrotask(() {
      if (route.isCurrent) navigator!.pop(resultado);
    });
  }
}

Future<void> resultadoRutaEscaner(
  WidgetTester tester,
  String boton,
  String codigo,
) async {
  final nav = tester.widget<Navigator>(find.byType(Navigator).first);
  final observador = nav.observers.whereType<ObservadorEscanerPrueba>().single;
  observador.codigo = codigo;
  await pulsar(tester, boton);
  expect(
    observador.codigo,
    isNull,
    reason: 'El botón debe abrir la ruta del escáner.',
  );
}

Future<void> resultadoEscaneo(WidgetTester tester, String codigo) =>
    resultadoRutaEscaner(tester, 'Escanear QR para entregar', codigo);
Future<void> escanearParaVenta(
  WidgetTester tester, [
  String codigo = '7501055300075',
]) => resultadoRutaEscaner(tester, 'Escanear producto para agregar', codigo);

Finder campoEtiqueta(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is CustomField && w.label == label),
  matching: find.byType(TextFormField),
);
