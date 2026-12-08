enum PeriodoReporte { dia, semana, mes }

extension PeriodoReporteApi on PeriodoReporte {
  String get api => name.toUpperCase();
  String get etiqueta => switch (this) {
        PeriodoReporte.dia => 'Día',
        PeriodoReporte.semana => 'Semana',
        PeriodoReporte.mes => 'Mes',
      };
}

class DashboardReporte {
  const DashboardReporte({
    required this.fechaInicio,
    required this.fechaFin,
    required this.ingresosVentas,
    required this.comprasMercancia,
    required this.costoMercanciaVendida,
    required this.perdidasMermas,
    required this.utilidadEstimada,
    required this.stockBajo,
    required this.totalAdeudos,
    required this.adeudosPorCliente,
  });

  final DateTime fechaInicio;
  final DateTime fechaFin;
  final double ingresosVentas;
  final double comprasMercancia;
  final double costoMercanciaVendida;
  final double perdidasMermas;
  final double utilidadEstimada;
  final List<StockBajoReporte> stockBajo;
  final double totalAdeudos;
  final List<AdeudoClienteReporte> adeudosPorCliente;
}

class StockBajoReporte {
  const StockBajoReporte({required this.nombre, required this.actual, required this.minimo});
  final String nombre;
  final int actual;
  final int minimo;
}

class AdeudoClienteReporte {
  const AdeudoClienteReporte({required this.cliente, required this.monto, this.fechaPagoEsperada});
  final String cliente;
  final double monto;
  final DateTime? fechaPagoEsperada;
}
