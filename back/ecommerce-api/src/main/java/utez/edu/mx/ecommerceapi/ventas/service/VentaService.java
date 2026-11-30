package utez.edu.mx.ecommerceapi.ventas.service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import utez.edu.mx.ecommerceapi.inventario.entity.DetalleSalida;
import utez.edu.mx.ecommerceapi.inventario.entity.MotivoSalidaEnum;
import utez.edu.mx.ecommerceapi.inventario.entity.Salida;
import utez.edu.mx.ecommerceapi.inventario.repository.SalidaRepository;
import utez.edu.mx.ecommerceapi.pagos.entity.EstadoPagoEnum;
import utez.edu.mx.ecommerceapi.pagos.entity.MetodoPagoEnum;
import utez.edu.mx.ecommerceapi.pagos.entity.Pago;
import utez.edu.mx.ecommerceapi.pedidos.entity.Pedido;
import utez.edu.mx.ecommerceapi.pedidos.service.VentaPedidoPort;
import utez.edu.mx.ecommerceapi.productos.entity.Producto;
import utez.edu.mx.ecommerceapi.productos.service.ProductoService;
import utez.edu.mx.ecommerceapi.shared.exception.BusinessException;
import utez.edu.mx.ecommerceapi.shared.exception.ErrorCode;
import utez.edu.mx.ecommerceapi.shared.exception.RecursoNoEncontradoException;
import utez.edu.mx.ecommerceapi.usuarios.entity.Usuario;
import utez.edu.mx.ecommerceapi.usuarios.repository.UsuarioRepository;
import utez.edu.mx.ecommerceapi.ventas.dto.VentaResponse;
import utez.edu.mx.ecommerceapi.ventas.entity.DetalleVenta;
import utez.edu.mx.ecommerceapi.ventas.entity.Venta;
import utez.edu.mx.ecommerceapi.ventas.repository.VentaRepository;

@Service
public class VentaService implements VentaPedidoPort {
    private final VentaRepository ventas;
    private final UsuarioRepository usuarios;
    private final ProductoService productos;
    private final SalidaRepository salidas;

    public VentaService(VentaRepository ventas, UsuarioRepository usuarios,
            ProductoService productos, SalidaRepository salidas) {
        this.ventas = ventas;
        this.usuarios = usuarios;
        this.productos = productos;
        this.salidas = salidas;
    }

    /** Se invoca dentro de la transacción de entrega del pedido: venta, pago y salida son atómicos. */
    @Override
    @Transactional
    public Long crearVentaDesdePedido(Pedido pedido, List<LineaVentaPedido> lineas,
            Long usuarioId, String metodoPago) {
        MetodoPagoEnum metodo = parseMetodoPago(metodoPago);
        Usuario responsable = usuarios.findById(usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario", usuarioId));

        LocalDateTime ahora = LocalDateTime.now();
        Venta venta = new Venta();
        venta.setPedidoId(pedido.getId());
        venta.setResponsable(responsable);
        venta.setFechaVenta(ahora);

        BigDecimal total = BigDecimal.ZERO;
        BigDecimal utilidad = BigDecimal.ZERO;
        Salida salida = new Salida();
        salida.setUsuario(responsable);
        salida.setFecha(ahora);
        salida.setMotivo(MotivoSalidaEnum.VENTA_PEDIDO);
        salida.setObservaciones("Salida por entrega del pedido " + pedido.getTextPedido());

        for (LineaVentaPedido linea : lineas) {
            Producto producto = productos.findEntityByIdOrThrow(linea.productoId());
            BigDecimal cantidad = BigDecimal.valueOf(linea.cantidad());
            BigDecimal subtotal = linea.precioUnitario().multiply(cantidad);
            total = total.add(subtotal);
            utilidad = utilidad.add(linea.precioUnitario()
                    .subtract(linea.costoPromedio()).multiply(cantidad));

            DetalleVenta detalleVenta = new DetalleVenta();
            detalleVenta.setVenta(venta);
            detalleVenta.setProducto(producto);
            detalleVenta.setCantidad(linea.cantidad());
            detalleVenta.setPrecioUnitario(linea.precioUnitario());
            detalleVenta.setCostoUnitario(linea.costoPromedio());
            venta.getDetalles().add(detalleVenta);

            DetalleSalida detalleSalida = new DetalleSalida();
            detalleSalida.setSalida(salida);
            detalleSalida.setProducto(producto);
            detalleSalida.setCantidad(linea.cantidad());
            salida.getDetalles().add(detalleSalida);
        }

        venta.setTotal(total);
        venta.setUtilidad(utilidad);
        Pago pago = new Pago();
        pago.setVenta(venta);
        pago.setMonto(total);
        pago.setMetodo(metodo);
        pago.setEstado(EstadoPagoEnum.PAGADO);
        pago.setFechaPago(ahora);
        venta.getPagos().add(pago);

        Venta guardada = ventas.saveAndFlush(venta);
        salida.setVenta(guardada);
        salidas.saveAndFlush(salida);
        return guardada.getId();
    }

    @Transactional(readOnly = true)
    public List<VentaResponse> historial(Long pedidoId) {
        return ventas.historial(pedidoId).stream().map(this::toResponse).toList();
    }

    @Transactional(readOnly = true)
    public VentaResponse obtener(Long id) {
        Venta venta = ventas.buscarPorId(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Venta", id));
        return toResponse(venta);
    }

    private VentaResponse toResponse(Venta venta) {
        List<VentaResponse.DetalleResponse> detalles = venta.getDetalles().stream()
                .map(detalle -> new VentaResponse.DetalleResponse(
                        detalle.getProducto().getId(), detalle.getProducto().getNombre(),
                        detalle.getCantidad(), detalle.getPrecioUnitario(), detalle.getCostoUnitario(),
                        detalle.getPrecioUnitario().multiply(BigDecimal.valueOf(detalle.getCantidad()))))
                .toList();
        List<VentaResponse.PagoResponse> pagos = venta.getPagos().stream()
                .map(pago -> new VentaResponse.PagoResponse(
                        pago.getId(), pago.getMonto(), pago.getMetodo(), pago.getEstado(), pago.getFechaPago()))
                .toList();
        return new VentaResponse(venta.getId(), venta.getPedidoId(), venta.getFechaVenta(),
                venta.getResponsable().getNombre() + " " + venta.getResponsable().getApellidos(),
                venta.getTotal(), venta.getUtilidad(), detalles, pagos);
    }

    private MetodoPagoEnum parseMetodoPago(String metodo) {
        if (metodo == null || metodo.isBlank()) {
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "El método de pago es obligatorio");
        }
        try {
            return MetodoPagoEnum.valueOf(metodo.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException exception) {
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "El método de pago no es válido");
        }
    }
}
