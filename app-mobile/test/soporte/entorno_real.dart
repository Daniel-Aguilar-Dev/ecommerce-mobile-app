// Integración con HTTP y almacenamiento reales. No utiliza MockClient.
import 'dart:convert';

import 'package:ecommerce_app/features/pedidos/data/models/pedido_request_dto.dart';
export 'package:ecommerce_app/features/pedidos/data/models/pedido_request_dto.dart';

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import 'package:ecommerce_app/core/network/api_client.dart';
import 'package:ecommerce_app/core/network/api_exception.dart';
import 'package:ecommerce_app/features/carrito/domain/carrito.dart';
export 'package:flutter_test/flutter_test.dart';

export 'dart:io';

export 'package:ecommerce_app/features/carrito/data/carrito_datasource.dart';
export 'package:ecommerce_app/features/carrito/domain/carrito.dart';

class ActorReal {
  ActorReal(this.api, this.usuario, this.token);
  final ApiClient api;
  final Map<String, dynamic> usuario;
  final String token;
  Map<String, String> get headers => {'Authorization': 'Bearer $token'};
  Future<dynamic> data(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final r = await api.requestJson(
      method,
      '/api/v1$path',
      body: body,
      headers: headers,
    );
    if (r['success'] == false)
      throw StateError('API rechazó $method $path: ${r['message']}');
    return r['data'];
  }

  Future<dynamic> multipart(
    String method,
    String path,
    Map<String, Object?> body, {
    File? file,
  }) async {
    final r = await api.requestMultipart(
      method,
      '/api/v1$path',
      body: body,
      file: file,
      headers: headers,
    );
    if (r['success'] == false) throw StateError('${r['message']}');
    return r['data'];
  }
}

class EntornoReal {
  EntornoReal._();
  static Future<EntornoReal> crear() async {
    if (!const bool.fromEnvironment('BASE_DE_PRUEBAS')) {
      throw StateError(
        'Usa --dart-define=BASE_DE_PRUEBAS=true solo con un backend de pruebas.',
      );
    }
    return EntornoReal._();
  }

  final http.Client clienteHttp = http.Client();
  late final api = ApiClient(
    baseUrl: const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8080',
    ),
    httpClient: clienteHttp,
  );
  Future<ActorReal>? _admin, _empleado, _cliente;
  Future<ActorReal> get admin => _admin ??= login(
    const String.fromEnvironment(
      'ADMIN_CORREO',
      defaultValue: 'admin01@pruebas.test',
    ),
    const String.fromEnvironment('ADMIN_CLAVE', defaultValue: 'Admin123*'),
  );
  Future<ActorReal> get empleado => _empleado ??= login(
    const String.fromEnvironment(
      'EMPLEADO_CORREO',
      defaultValue: 'empleado01@pruebas.test',
    ),
    const String.fromEnvironment(
      'EMPLEADO_CLAVE',
      defaultValue: 'Empleado123*',
    ),
  );
  Future<ActorReal> get cliente => _cliente ??= login(
    const String.fromEnvironment(
      'CLIENTE_CORREO',
      defaultValue: 'cliente01@pruebas.test',
    ),
    const String.fromEnvironment('CLIENTE_CLAVE', defaultValue: 'Cliente123*'),
  );
  final List<Box<dynamic>> cajas = [];
  final List<Directory> temporales = [];
  static int _secuencia = 0;
  String get unico => '${DateTime.now().microsecondsSinceEpoch}${_secuencia++}';
  String get hoy => DateTime.now().toIso8601String().substring(0, 10);
  Future<ActorReal> login(String correo, String clave) async {
    final r = await api.postJson(
      '/api/v1/auth/login',
      body: {'correo': correo, 'contrasena': clave},
    );
    final d = Map<String, dynamic>.from(r['data'] as Map);
    return ActorReal(
      api,
      Map<String, dynamic>.from(d['usuario'] as Map),
      d['token'] as String,
    );
  }

  Future<Map<String, dynamic>> registrarCliente() async {
    final correo = 'cliente$unico@pruebas.test';
    final r = await api.postJson(
      '/api/v1/auth/registro',
      body: {
        'nombre': 'Carlos',
        'apellidos': 'Pruebas',
        'correo': correo,
        'telefono': '7771234567',
        'contrasena': 'Cliente123*',
      },
    );
    return {...Map<String, dynamic>.from(r['data'] as Map), 'correo': correo};
  }

  Future<Map<String, dynamic>> interno({String rol = 'EMPLEADO'}) async {
    final correo = 'interno$unico@pruebas.test';
    final a = await admin;
    await a.data(
      'POST',
      '/usuarios',
      body: {
        'nombre': 'Pedro',
        'apellidos': 'Pruebas',
        'correo': correo,
        'telefono': '7771234567',
        'contrasena': 'Interno123*',
        'rol': rol,
      },
    );
    final lista = await a.data('GET', '/usuarios?query=$correo') as List;
    return Map<String, dynamic>.from(
      lista.firstWhere((x) => x['correo'] == correo) as Map,
    );
  }

  String letras(String valor) =>
      valor.split('').map((c) => String.fromCharCode(97 + int.parse(c))).join();
  Future<Map<String, dynamic>> categoria() async {
    final sufijo = letras(unico);
    return Map<String, dynamic>.from(
      await (await admin).data(
        'POST',
        '/categorias',
        body: {
          'nombre': 'Prueba ${sufijo.substring(sufijo.length - 15)}',
          'descripcion': 'Categoría de pruebas',
        },
      ) as Map,
    );
  }

  Future<File> imagen() async {
    final dir = await Directory.systemTemp.createTemp('ecommerce_imagen_');
    temporales.add(dir);
    return File('${dir.path}/producto.png').writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAFUlEQVR4nGP8//8/AzbAhFV00EoAAFbUAw037MyjAAAAAElFTkSuQmCC',
      ),
    );
  }

  Map<String, Object?> datosProducto(Map p, {double precio = 22}) => {
    'nombre': p['nombre'],
    'descripcion': 'Producto de pruebas',
    'marca': 'Prueba',
    'sku': p['sku'],
    'stockActual': p['stockActual'] ?? 10,
    'stockMinimo': p['stockMinimo'] ?? 1,
    'precioCompra': 12.0,
    'precioVenta': precio,
    'stockReservado': 0,
    'unidadMedida': 'PZA',
    'categoria': {'id': p['categoria']['id']},
  };
  Future<Map<String, dynamic>> producto({
    int stock = 10,
    int minimo = 1,
  }) async {
    final cat = await categoria();
    final id = unico;
    final p = {
      'nombre': 'Producto ${letras(id)}',
      'sku': id.substring(id.length - 13),
      'stockActual': stock,
      'stockMinimo': minimo,
      'categoria': cat,
    };
    final d = await (await admin).multipart(
      'POST',
      '/productos',
      datosProducto(p),
      file: await imagen(),
    );
    if (d is Map && d['id'] != null) return productoPorId(d['id'] as int);
    final list = await (await admin).data(
      'GET',
      '/productos?query=${Uri.encodeQueryComponent(p['nombre'] as String)}',
    ) as List;
    return Map<String, dynamic>.from(
      list.firstWhere((x) => x['sku'] == p['sku']) as Map,
    );
  }

  Future<Map<String, dynamic>> productoPorId(int id) async =>
      Map<String, dynamic>.from(
        await (await admin).data('GET', '/productos/id/$id') as Map,
      );
  Future<Carrito> carrito(Map p, {int cantidad = 2}) async {
    final r = await api.getJson('/api/v1/productos/public/${p['id']}');
    final pub = Map<String, dynamic>.from(r['data'] as Map);
    pub['precio'] = (pub['precio'] as num).toDouble();
    return Carrito.fromJson({
      'items': [
        {'producto': pub, 'cantidad': cantidad},
      ],
      'cantidad': cantidad,
    });
  }

  Future<Map<String, dynamic>> pedido(
    Map p, {
    int cantidad = 2,
    ActorReal? comprador,
  }) async {
    final c = await carrito(p, cantidad: cantidad);
    return Map<String, dynamic>.from(
      await (comprador ?? await cliente).data(
        'POST',
        '/pedidos',
        body: PedidoRequestDto(carrito: c).toJson(),
      ) as Map,
    );
  }

  Future<Map<String, dynamic>> pedidoListo(Map p) async {
    final x = await pedido(p);
    final a = await empleado;
    await a.data('PATCH', '/pedidos/confirmar/${x['id']}');
    await a.data('PATCH', '/pedidos/listo/${x['id']}');
    return Map<String, dynamic>.from(
      await (await cliente).data('GET', '/pedidos/one/cliente/${x['id']}')
          as Map,
    );
  }

  Future<Map<String, dynamic>> venta(
    Map p, {
    int cantidad = 2,
    bool credito = false,
    ActorReal? vendedor,
    int? clienteId,
  }) async {
    final d = await (vendedor ?? await empleado).data(
      'POST',
      '/ventas',
      body: {
        'items': [
          {'productoId': p['id'], 'cantidad': cantidad},
        ],
        'metodoPago': 'M_EFECTIVO',
        'credito': credito,
        if (credito) 'clienteId': clienteId ?? (await cliente).usuario['id'],
        if (credito)
          'fechaPagoEsperada': DateTime.now()
              .add(const Duration(days: 7))
              .toIso8601String()
              .substring(0, 10),
        if (credito) 'montoInicial': 0.0,
      },
    );
    return Map<String, dynamic>.from(d as Map);
  }

  Future<void> entrada(Map p, {int cantidad = 2}) async {
    await (await admin).data(
      'POST',
      '/entradas',
      body: {
        'fechaEntrada': DateTime.now().toIso8601String(),
        'proveedor': 'Proveedor de pruebas',
        'detalles': [
          {
            'productoId': p['id'],
            'cantidad': cantidad,
            'precioUnitario': 12.0,
            'precioVenta': 22.0,
          },
        ],
      },
    );
  }

  Future<Map<String, dynamic>> merma(Map p, {int cantidad = 1}) async =>
      Map<String, dynamic>.from(
        await (await empleado).data(
          'POST',
          '/salidas',
          body: {
            'productoId': p['id'],
            'cantidad': cantidad,
            'motivo': 'DANADO',
            'observaciones': 'Prueba de merma',
          },
        ) as Map,
      );
  Future<List<dynamic>> salidas(Map p) async =>
      await (await admin).data('GET', '/salidas?productoId=${p['id']}') as List;
  Future<Map<String, dynamic>> dashboard({String periodo = 'DIA'}) async =>
      Map<String, dynamic>.from(
        await (await admin).data(
          'GET',
          '/reportes/dashboard?periodo=$periodo&fechaReferencia=$hoy',
        ) as Map,
      );
  Future<void> abonar(
    Map venta, {
    double monto = 10,
    bool liquidar = false,
  }) async {
    await (await empleado).data(
      'POST',
      '/ventas/${venta['id']}/abonos',
      body: {'monto': monto, 'metodoPago': 'M_EFECTIVO', 'liquidar': liquidar},
    );
  }

  Future<Box<dynamic>> caja({
    String nombre = 'carrito_pruebas',
    String? path,
  }) async {
    if (path == null) {
      final dir = await Directory.systemTemp.createTemp('ecommerce_hive_');
      temporales.add(dir);
      path = dir.path;
    }
    final box = await Hive.openBox<dynamic>(nombre, path: path);
    cajas.add(box);
    return box;
  }

  Future<void> cerrar() async {
    clienteHttp.close();
    for (final b in cajas) {
      if (b.isOpen) await b.close();
    }
    for (final d in temporales) {
      if (await d.exists()) await d.delete(recursive: true);
    }
  }
}

// Un fallo de red o un 500 no cuenta como rechazo correcto de una regla.
Future<void> rechaza(Future<dynamic> Function() accion) async {
  try {
    await accion();
  } on ApiException catch (e) {
    if (e.statusCode != null && e.statusCode! >= 400 && e.statusCode! < 500)
      return;
    rethrow;
  }
  throw StateError('La operación debía ser rechazada por el servidor (4xx).');
}
