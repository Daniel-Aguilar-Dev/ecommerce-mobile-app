import 'dart:async';

import 'package:ecommerce_app/core/network/public_api_client.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/carrito/data/carrito_datasource.dart';
import 'package:ecommerce_app/features/carrito/presentation/viewmodel/carrito_view_model.dart';
import 'package:ecommerce_app/features/categorias/data/categoria_data_source.dart';
import 'package:ecommerce_app/features/categorias/data/repositories/categoria_repository_impl.dart';
import 'package:ecommerce_app/features/categorias/domain/categoria_repository.dart';
import 'package:ecommerce_app/features/productos/data/producto_data_source.dart';
import 'package:ecommerce_app/features/productos/data/repositories/producto_repository_impl.dart';
import 'package:ecommerce_app/features/productos/domain/producto_repository.dart';
import 'package:ecommerce_app/features/pedidos/data/pedido_data_source.dart';
import 'package:ecommerce_app/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:ecommerce_app/features/pedidos/domain/pedido_repository.dart';
import 'package:ecommerce_app/features/pedidos/presentation/viewmodel/pedido_view_model.dart';
import 'package:ecommerce_app/features/inventario/data/entrada_data_source.dart';
import 'package:ecommerce_app/features/inventario/data/entrada_repository_impl.dart';
import 'package:ecommerce_app/features/inventario/domain/entrada_repository.dart';
import 'package:ecommerce_app/features/inventario/data/salida_data_source.dart';
import 'package:ecommerce_app/features/inventario/data/salida_repository_impl.dart';
import 'package:ecommerce_app/features/inventario/domain/salida_repository.dart';
import 'package:ecommerce_app/features/ventas/data/venta_data_source.dart';
import 'package:ecommerce_app/features/ventas/data/venta_repository_impl.dart';
import 'package:ecommerce_app/features/ventas/domain/venta_repository.dart';
import 'package:ecommerce_app/features/pagos/data/pago_pendiente_data_source.dart';
import 'package:ecommerce_app/features/pagos/data/pago_repository_impl.dart';
import 'package:ecommerce_app/features/pagos/domain/pago_repository.dart';
import 'package:ecommerce_app/features/reportes/data/dashboard_data_source.dart';
import 'package:ecommerce_app/features/reportes/data/dashboard_repository_impl.dart';
import 'package:ecommerce_app/features/reportes/domain/dashboard_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/logs/ambiente.dart';
import 'core/logs/logger.dart';
import 'core/network/api_client.dart';
import 'core/network/authenticated_api_client.dart';
import 'features/auth/data/auth_remote_data_source.dart';
import 'features/auth/data/local/secure_auth_token_storage.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_gate.dart';
import 'features/auth/presentation/auth_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  final db = await Hive.openBox('ecommerce_box');

  await initializeDateFormatting('es_MX', null);
  // En el emulador Android, 10.0.2.2 apunta al host donde corre Spring Boot.
  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );
  final apiClient = ApiClient(baseUrl: baseUrl);
  final tokenStorage = SecureAuthTokenStorage();
  final authRemoteDataSource = AuthRemoteDataSource(apiClient: apiClient);
  final authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    tokenStorage: tokenStorage,
  );
  final authViewModel = AuthViewModel(authRepository: authRepository);
  final protectedApiClient = AuthenticatedApiClient(
    apiClient: apiClient,
    tokenStorage: tokenStorage,
    authRepository: authRepository,
    onSessionExpired: authViewModel.expirarSesion,
  );
  final publicApiClient = PublicApiClient(apiClient: apiClient);
  final categoriaRepository = CategoriaRepositoryImpl(
    datasource: CategoriaDataSource(
      apiClientAuth: protectedApiClient,
      apiClientPublic: publicApiClient,
    ),
  );
  final productoRepository = ProductoRepositoryImpl(
    datasource: ProductoDataSource(
      apiClientAuth: protectedApiClient,
      apiClientPublic: publicApiClient,
    ),
  );
  final pedidoRepository = PedidoRepositoryImpl(
    dataSource: PedidoDataSource(apiClient: protectedApiClient),
  );
  final entradaRepository = EntradaRepositoryImpl(
    dataSource: EntradaDataSource(apiClient: protectedApiClient),
  );
  final salidaRepository = SalidaRepositoryImpl(
    dataSource: SalidaDataSource(apiClient: protectedApiClient),
  );
  final ventaRepository = VentaRepositoryImpl(
    dataSource: VentaDataSource(apiClient: protectedApiClient),
  );
  final pagoRepository = PagoRepositoryImpl(
    dataSource: PagoPendienteDataSource(apiClient: protectedApiClient),
  );
  final dashboardRepository = DashboardRepositoryImpl(
    source: DashboardDataSource(api: protectedApiClient),
  );
  final carritoViewModel = CarritoViewModel(
    productoRepository: productoRepository,
    carritoDatasource: CarritoLocalDatasource(db: db),
  );
  // La revisión inicial rota el refresh token guardado si todavía es válido.
  unawaited(authViewModel.inicializar());
  carritoViewModel.cargarCarrito();

  Logger.info(
    'Arranque',
    'E-commerce app · ambiente=${Ambiente.actual.nombre}',
  );
  if (kDebugMode) {
    Logger.debug('API_URL', 'Url del servidor: $baseUrl');
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<CategoriaRepository>.value(value: categoriaRepository),
        Provider<ProductoRepository>.value(value: productoRepository),
        Provider<PedidoRepository>.value(value: pedidoRepository),
        Provider<EntradaRepository>.value(value: entradaRepository),
        Provider<SalidaRepository>.value(value: salidaRepository),
        Provider<VentaRepository>.value(value: ventaRepository),
        Provider<PagoRepository>.value(value: pagoRepository),
        Provider<DashboardRepository>.value(value: dashboardRepository),
        Provider<AuthenticatedApiClient>.value(value: protectedApiClient),
        ChangeNotifierProvider<AuthViewModel>.value(value: authViewModel),
        ChangeNotifierProvider<CarritoViewModel>.value(value: carritoViewModel),
        ChangeNotifierProvider<PedidoViewModel>(
          create: (_) => PedidoViewModel(pedidoRepository: pedidoRepository),
        ),
      ],
      child: const EcommerceApp(),
    ),
  );
}

class EcommerceApp extends StatelessWidget {
  const EcommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    final banner = Ambiente.actual.mostrarBanner;
    return MaterialApp(
      title: 'Ecommerce App',
      debugShowCheckedModeBanner: banner,
      theme: ECommerceAppTheme.build(),
      home: const AuthGate(),
    );
  }
}

/// Alias conservado por compatibilidad con el punto de entrada del template.
class MyApp extends EcommerceApp {
  const MyApp({super.key});
}
