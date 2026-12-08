package utez.edu.mx.ecommerceapi.reportes.service;

import java.math.BigDecimal;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.TemporalAdjusters;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import utez.edu.mx.ecommerceapi.inventario.entity.MotivoSalidaEnum;
import utez.edu.mx.ecommerceapi.inventario.repository.EntradaRepository;
import utez.edu.mx.ecommerceapi.inventario.repository.SalidaRepository;
import utez.edu.mx.ecommerceapi.pagos.repository.PagoPendienteRepository;
import utez.edu.mx.ecommerceapi.pagos.entity.EstadoPagoEnum;
import utez.edu.mx.ecommerceapi.pedidos.entity.PedidoEstadoEnum;
import utez.edu.mx.ecommerceapi.productos.entity.ProductoEstadoEnum;
import utez.edu.mx.ecommerceapi.productos.repository.ProductoRepository;
import utez.edu.mx.ecommerceapi.reportes.dto.DashboardResponse;
import utez.edu.mx.ecommerceapi.reportes.entity.PeriodoReporte;
import utez.edu.mx.ecommerceapi.ventas.entity.EstadoVentaEnum;
import utez.edu.mx.ecommerceapi.ventas.repository.VentaRepository;

@Service
public class DashboardService {
    private static final List<MotivoSalidaEnum> MOTIVOS_MERMA = List.of(
            MotivoSalidaEnum.DANADO, MotivoSalidaEnum.VENCIDO,
            MotivoSalidaEnum.ROBO_EXTRAVIO, MotivoSalidaEnum.ERROR_DE_CONTEO,
            MotivoSalidaEnum.USO_INTERNO);

    private final VentaRepository ventas;
    private final EntradaRepository entradas;
    private final SalidaRepository salidas;
    private final ProductoRepository productos;
    private final PagoPendienteRepository pagosPendientes;

    public DashboardService(VentaRepository ventas, EntradaRepository entradas,
            SalidaRepository salidas, ProductoRepository productos,
            PagoPendienteRepository pagosPendientes) {
        this.ventas = ventas;
        this.entradas = entradas;
        this.salidas = salidas;
        this.productos = productos;
        this.pagosPendientes = pagosPendientes;
    }

    @Transactional(readOnly = true)
    public DashboardResponse obtener(PeriodoReporte periodo, LocalDate referencia) {
        LocalDate fecha = referencia == null ? LocalDate.now() : referencia;
        LocalDate inicio = switch (periodo) {
            case DIA -> fecha;
            case SEMANA -> fecha.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
            case MES -> fecha.withDayOfMonth(1);
        };
        LocalDate fin = switch (periodo) {
            case DIA -> fecha;
            case SEMANA -> inicio.plusDays(6);
            case MES -> inicio.plusMonths(1).minusDays(1);
        };
        LocalDateTime desde = inicio.atStartOfDay();
        LocalDateTime hastaExclusivo = fin.plusDays(1).atStartOfDay();

        BigDecimal ingresos = ventas.ingresosValidos(EstadoVentaEnum.VIGENTE,
                PedidoEstadoEnum.PED_CANCELADO, desde, hastaExclusivo);
        BigDecimal costoVenta = ventas.costoMercanciaVendida(EstadoVentaEnum.VIGENTE,
                PedidoEstadoEnum.PED_CANCELADO, desde, hastaExclusivo);
        BigDecimal compras = entradas.totalCompras(desde, hastaExclusivo);
        BigDecimal perdidas = salidas.totalPerdidas(desde, hastaExclusivo, MOTIVOS_MERMA);
        BigDecimal utilidad = ingresos.subtract(costoVenta).subtract(perdidas);

        List<DashboardResponse.StockBajoDto> stock = productos
                .productosConStockBajo(ProductoEstadoEnum.PROD_ACTIVO).stream()
                .map(p -> new DashboardResponse.StockBajoDto(
                        p.getId(), p.getNombre(), p.getStockActual(), p.getStockMinimo()))
                .toList();

        Map<Long, AdeudoAcumulado> agrupados = new LinkedHashMap<>();
        pagosPendientes.buscarPendientes(EstadoVentaEnum.VIGENTE, null, null, null).stream()
                .forEach(venta -> {
                    BigDecimal pagado = venta.getPagos().stream()
                            .filter(p -> p.getEstado() == EstadoPagoEnum.PAGADO)
                            .map(p -> p.getMonto()).reduce(BigDecimal.ZERO, BigDecimal::add);
                    BigDecimal saldo = venta.getTotal().subtract(pagado).max(BigDecimal.ZERO);
                    if (saldo.signum() <= 0) return;
                    var cliente = venta.getCliente();
                    var acumulado = agrupados.computeIfAbsent(cliente.getId(),
                            id -> new AdeudoAcumulado(id,
                                    cliente.getNombre() + " " + cliente.getApellidos()));
                    acumulado.saldo = acumulado.saldo.add(saldo);
                    LocalDate fechaPago = venta.getFechaPagoEsperada();
                    if (fechaPago != null && (acumulado.proximoPago == null || fechaPago.isBefore(acumulado.proximoPago)))
                        acumulado.proximoPago = fechaPago;
                });

        List<DashboardResponse.AdeudoClienteDto> adeudos = agrupados.values().stream()
                .map(a -> new DashboardResponse.AdeudoClienteDto(a.id, a.nombre, a.saldo, a.proximoPago))
                .sorted(Comparator.comparing(DashboardResponse.AdeudoClienteDto::fechaPagoEsperada,
                        Comparator.nullsLast(Comparator.naturalOrder())))
                .toList();
        BigDecimal totalAdeudos = adeudos.stream().map(DashboardResponse.AdeudoClienteDto::montoPendiente)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        return new DashboardResponse(periodo.name(), inicio, fin, ingresos, compras,
                costoVenta, perdidas, utilidad, stock, totalAdeudos, adeudos);
    }

    private static final class AdeudoAcumulado {
        final Long id;
        final String nombre;
        BigDecimal saldo = BigDecimal.ZERO;
        LocalDate proximoPago;
        AdeudoAcumulado(Long id, String nombre) { this.id = id; this.nombre = nombre; }
    }
}
