package utez.edu.mx.ecommerceapi.pagos.service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import utez.edu.mx.ecommerceapi.pagos.dto.PagoPendienteDto;
import utez.edu.mx.ecommerceapi.pagos.entity.EstadoPagoEnum;
import utez.edu.mx.ecommerceapi.pagos.entity.Pago;
import utez.edu.mx.ecommerceapi.pagos.repository.PagoPendienteRepository;
import utez.edu.mx.ecommerceapi.shared.exception.BusinessException;
import utez.edu.mx.ecommerceapi.shared.exception.ErrorCode;
import utez.edu.mx.ecommerceapi.shared.exception.RecursoNoEncontradoException;
import utez.edu.mx.ecommerceapi.shared.util.SecurityUtils;
import utez.edu.mx.ecommerceapi.ventas.entity.Venta;
import utez.edu.mx.ecommerceapi.ventas.entity.EstadoVentaEnum;

@Service
public class PagoPendienteService {
    private final PagoPendienteRepository pagos;

    public PagoPendienteService(PagoPendienteRepository pagos) { this.pagos = pagos; }

    @Transactional(readOnly = true)
    public List<PagoPendienteDto> pendientesPersonal(Long clienteId, LocalDate desde, LocalDate hasta) {
        validarRango(desde, hasta);
        return mapear(pagos.buscarPendientes(EstadoVentaEnum.VIGENTE, clienteId, desde, hasta));
    }

    @Transactional(readOnly = true)
    public List<PagoPendienteDto> misPendientes(LocalDate desde, LocalDate hasta) {
        validarRango(desde, hasta);
        return mapear(pagos.buscarPendientes(EstadoVentaEnum.VIGENTE, SecurityUtils.usuarioActualId(), desde, hasta));
    }

    @Transactional(readOnly = true)
    public PagoPendienteDto miPendiente(Long ventaId) {
        Long clienteId = SecurityUtils.usuarioActualId();
        Venta venta = pagos.buscarPendientes(EstadoVentaEnum.VIGENTE, clienteId, null, null).stream()
                .filter(item -> item.getId().equals(ventaId))
                .findFirst().orElseThrow(() -> new RecursoNoEncontradoException("Pago pendiente", ventaId));
        return mapear(venta);
    }

    private void validarRango(LocalDate desde, LocalDate hasta) {
        if (desde != null && hasta != null && desde.isAfter(hasta))
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "La fecha inicial no puede ser posterior a la fecha final");
    }

    private List<PagoPendienteDto> mapear(List<Venta> ventas) {
        return ventas.stream().map(this::mapear).filter(dto -> dto.saldoPendiente().signum() > 0).toList();
    }

    private PagoPendienteDto mapear(Venta venta) {
        BigDecimal pagado = venta.getPagos().stream()
                .filter(pago -> pago.getEstado() == EstadoPagoEnum.PAGADO)
                .map(Pago::getMonto).reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal saldo = venta.getTotal().subtract(pagado).max(BigDecimal.ZERO);
        String nombre = venta.getCliente().getNombre() + " " + venta.getCliente().getApellidos();
        List<PagoPendienteDto.AbonoDto> historial = venta.getPagos().stream()
                .sorted((a, b) -> a.getFechaPago().compareTo(b.getFechaPago()))
                .map(pago -> new PagoPendienteDto.AbonoDto(pago.getId(), pago.getMonto(),
                        pago.getMetodo(), pago.getFechaPago(), pago.getCreatedBy()))
                .toList();
        return new PagoPendienteDto(venta.getId(), venta.getCliente().getId(), nombre,
                venta.getFechaVenta(), venta.getFechaPagoEsperada(), venta.getTotal(), pagado, saldo, historial);
    }
}
