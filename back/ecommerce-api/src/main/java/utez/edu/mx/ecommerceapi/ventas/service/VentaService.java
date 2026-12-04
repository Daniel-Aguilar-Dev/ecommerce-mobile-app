package utez.edu.mx.ecommerceapi.ventas.service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.LinkedHashMap;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import utez.edu.mx.ecommerceapi.productos.entity.ProductoEstadoEnum;
import utez.edu.mx.ecommerceapi.productos.repository.ProductoRepository;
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
import utez.edu.mx.ecommerceapi.shared.util.SecurityUtils;
import utez.edu.mx.ecommerceapi.usuarios.entity.Usuario;
import utez.edu.mx.ecommerceapi.usuarios.entity.RolEnum;
import utez.edu.mx.ecommerceapi.usuarios.repository.UsuarioRepository;
import utez.edu.mx.ecommerceapi.ventas.dto.AbonoRequest;
import utez.edu.mx.ecommerceapi.ventas.dto.AnularVentaRequest;
import utez.edu.mx.ecommerceapi.ventas.dto.ClienteVentaResponse;
import utez.edu.mx.ecommerceapi.ventas.dto.VentaRequest;
import utez.edu.mx.ecommerceapi.ventas.dto.VentaResponse;
import utez.edu.mx.ecommerceapi.ventas.entity.DetalleVenta;
import utez.edu.mx.ecommerceapi.ventas.entity.Venta;
import utez.edu.mx.ecommerceapi.ventas.entity.EstadoVentaEnum;
import utez.edu.mx.ecommerceapi.ventas.repository.VentaRepository;

@Service
public class VentaService implements VentaPedidoPort {
    private final VentaRepository ventas;
    private final UsuarioRepository usuarios;
    private final ProductoService productos;
    private final ProductoRepository productosRepository;
    private final SalidaRepository salidas;

    public VentaService(VentaRepository ventas, UsuarioRepository usuarios,
            ProductoService productos, ProductoRepository productosRepository, SalidaRepository salidas) {
        this.ventas = ventas;
        this.usuarios = usuarios;
        this.productos = productos;
        this.productosRepository = productosRepository;
        this.salidas = salidas;
    }

    @Transactional
    public VentaResponse crearVenta(VentaRequest request) {
        Long responsableId = SecurityUtils.usuarioActualId();
        Usuario responsable = usuarios.findById(responsableId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario", responsableId));

        Usuario cliente = null;
        if (request.credito()) {
            if (request.clienteId() == null || request.fechaPagoEsperada() == null)
                throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                        "Selecciona el cliente y la fecha estimada de pago para una venta a crédito");
            cliente = usuarios.findById(request.clienteId())
                    .orElseThrow(() -> new RecursoNoEncontradoException("Cliente", request.clienteId()));
            if (cliente.getRol().getNombreRol() != RolEnum.CLIENTE || !cliente.isStatus())
                throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "El cliente seleccionado no está activo");
        } else if (request.clienteId() != null || request.fechaPagoEsperada() != null
                || request.montoInicial() != null) {
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "Los datos de cliente, fecha y monto inicial solo aplican a ventas a crédito");
        }

        Map<Long, Integer> cantidades = new LinkedHashMap<>();
        for (VentaRequest.LineaRequest item : request.items()) {
            cantidades.merge(item.productoId(), item.cantidad(), Math::addExact);
        }

        LocalDateTime ahora = LocalDateTime.now();
        Venta venta = new Venta();
        venta.setResponsable(responsable);
        venta.setFechaVenta(ahora);
        venta.setCliente(cliente);
        venta.setCredito(request.credito());
        venta.setFechaPagoEsperada(request.credito() ? request.fechaPagoEsperada() : null);

        Salida salida = new Salida();
        salida.setUsuario(responsable);
        salida.setFecha(ahora);
        salida.setMotivo(MotivoSalidaEnum.VENTA_DIRECTA);
        salida.setObservaciones("Salida por venta física");

        BigDecimal total = BigDecimal.ZERO;
        BigDecimal utilidad = BigDecimal.ZERO;
        for (Map.Entry<Long, Integer> linea : cantidades.entrySet()) {
            Producto producto = productosRepository.findByIdForUpdate(linea.getKey())
                    .orElseThrow(() -> new RecursoNoEncontradoException("Producto", linea.getKey()));
            int cantidad = linea.getValue();
            if (producto.getEstado() != ProductoEstadoEnum.PROD_ACTIVO)
                throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                        "El producto " + producto.getNombre() + " no está disponible para venta");

            int disponible = producto.getStockActual() - producto.getStockReservado();
            if (cantidad > disponible)
                throw new BusinessException(ErrorCode.STOCK_INSUFICIENTE,
                        producto.getNombre() + ": disponibles " + Math.max(disponible, 0));

            BigDecimal subtotal = producto.getPrecioVenta().multiply(BigDecimal.valueOf(cantidad));
            total = total.add(subtotal);
            utilidad = utilidad.add(producto.getPrecioVenta().subtract(producto.getCostoPromedio())
                    .multiply(BigDecimal.valueOf(cantidad)));
            producto.setStockActual(producto.getStockActual() - cantidad);

            DetalleVenta detalle = new DetalleVenta();
            detalle.setVenta(venta);
            detalle.setProducto(producto);
            detalle.setCantidad(cantidad);
            detalle.setPrecioUnitario(producto.getPrecioVenta());
            detalle.setCostoUnitario(producto.getCostoPromedio());
            venta.getDetalles().add(detalle);

            DetalleSalida detalleSalida = new DetalleSalida();
            detalleSalida.setSalida(salida);
            detalleSalida.setProducto(producto);
            detalleSalida.setCantidad(cantidad);
            detalleSalida.setCostoUnitario(producto.getCostoPromedio());
            salida.getDetalles().add(detalleSalida);
        }

        BigDecimal montoInicial = request.credito()
                ? (request.montoInicial() == null ? BigDecimal.ZERO : request.montoInicial())
                : total;
        if (montoInicial.compareTo(total) > 0)
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "El monto inicial no puede superar el total de la venta");

        venta.setTotal(total);
        venta.setUtilidad(utilidad);
        if (montoInicial.compareTo(BigDecimal.ZERO) > 0) {
            Pago pago = new Pago();
            pago.setVenta(venta);
            pago.setMonto(montoInicial);
            pago.setMetodo(request.metodoPago());
            pago.setEstado(EstadoPagoEnum.PAGADO);
            pago.setFechaPago(ahora);
            venta.getPagos().add(pago);
        }

        Venta guardada = ventas.saveAndFlush(venta);
        salida.setVenta(guardada);
        salidas.saveAndFlush(salida);
        return toResponse(guardada);
    }

    @Transactional(readOnly = true)
    public List<ClienteVentaResponse> buscarClientes(String query) {
        String texto = query == null || query.isBlank() ? null : query.trim();
        return usuarios.buscarActivosPorRolYTexto(RolEnum.CLIENTE, texto).stream()
                .map(cliente -> new ClienteVentaResponse(cliente.getId(),
                        cliente.getNombre() + " " + cliente.getApellidos(), cliente.getCorreo()))
                .toList();
    }

    @Transactional
    public VentaResponse registrarAbono(Long ventaId, AbonoRequest request) {
        Venta venta = ventas.buscarPorIdForUpdate(ventaId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Venta", ventaId));
        if (!Boolean.TRUE.equals(venta.getCredito()))
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "Esta venta no tiene un saldo a crédito");
        if (venta.getEstado() == EstadoVentaEnum.ANULADA)
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "No se puede registrar un pago a una venta anulada");

        BigDecimal saldo = saldoPendiente(venta);
        if (saldo.compareTo(BigDecimal.ZERO) <= 0)
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "La deuda de esta venta ya está liquidada");
        BigDecimal monto = request.liquidar() ? saldo : request.monto();
        if (monto.compareTo(saldo) > 0)
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "El abono no puede superar el saldo pendiente de " + saldo);

        Pago pago = new Pago();
        pago.setVenta(venta);
        pago.setMonto(monto);
        pago.setMetodo(request.metodoPago());
        pago.setEstado(EstadoPagoEnum.PAGADO);
        pago.setFechaPago(LocalDateTime.now());
        venta.getPagos().add(pago);
        return toResponse(ventas.saveAndFlush(venta));
    }

    @Transactional
    public VentaResponse anularVenta(Long ventaId, AnularVentaRequest request) {
        Venta venta = ventas.buscarPorIdForUpdate(ventaId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Venta", ventaId));
        if (venta.getEstado() == EstadoVentaEnum.ANULADA)
            throw new BusinessException(ErrorCode.VENTA_YA_ANULADA, "La venta ya fue anulada");

        Salida salida = salidas.buscarPorVentaForUpdate(ventaId)
                .orElseThrow(() -> new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                        "No se encontró la salida de inventario asociada; no se anuló la venta"));
        if (salida.isRevertida())
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "La salida de inventario ya fue revertida; no se anuló la venta");

        for (DetalleSalida detalle : salida.getDetalles()) {
            Producto producto = productosRepository.findByIdForUpdate(detalle.getProducto().getId())
                    .orElseThrow(() -> new RecursoNoEncontradoException("Producto", detalle.getProducto().getId()));
            try {
                producto.setStockActual(Math.addExact(producto.getStockActual(), detalle.getCantidad()));
            } catch (ArithmeticException exception) {
                throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                        "No se pudo revertir el inventario por exceder el stock permitido");
            }
        }

        LocalDateTime ahora = LocalDateTime.now();
        Long usuarioId = SecurityUtils.usuarioActualId();
        String motivo = request.motivo().trim();
        salida.setRevertida(true);
        salida.setFechaReversion(ahora);
        salida.setMotivoReversion(motivo);
        salida.setRevertidaPorId(usuarioId);
        venta.setEstado(EstadoVentaEnum.ANULADA);
        venta.setMotivoAnulacion(motivo);
        venta.setFechaAnulacion(ahora);
        return toResponse(ventas.saveAndFlush(venta));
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
            detalleSalida.setCostoUnitario(linea.costoPromedio());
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
    public List<VentaResponse> historial(Long pedidoId, java.time.LocalDate fechaDesde,
            java.time.LocalDate fechaHasta, Long responsableId, Long productoId, String origen) {
        if (fechaDesde != null && fechaHasta != null && fechaDesde.isAfter(fechaHasta))
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "La fecha inicial no puede ser posterior a la fecha final");
        String filtroOrigen = origen == null || origen.isBlank() ? null : origen.trim().toUpperCase(Locale.ROOT);
        if (filtroOrigen != null && !filtroOrigen.equals("DIRECTA") && !filtroOrigen.equals("PEDIDO"))
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "El origen debe ser DIRECTA o PEDIDO");
        LocalDateTime desde = fechaDesde == null ? null : fechaDesde.atStartOfDay();
        LocalDateTime hasta = fechaHasta == null ? null : fechaHasta.plusDays(1).atStartOfDay();
        return ventas.historial(pedidoId, desde, hasta, responsableId, productoId, filtroOrigen)
                .stream().map(this::toResponse).toList();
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
                venta.getCliente() == null ? null : venta.getCliente().getId(),
                venta.getCliente() == null ? null : venta.getCliente().getNombre() + " " + venta.getCliente().getApellidos(),
                Boolean.TRUE.equals(venta.getCredito()), venta.getFechaPagoEsperada(), venta.getTotal(), saldoPendiente(venta),
                venta.getUtilidad(), venta.getEstado(), venta.getMotivoAnulacion(), venta.getFechaAnulacion(), detalles, pagos);
    }

    private BigDecimal saldoPendiente(Venta venta) {
        BigDecimal pagado = venta.getPagos().stream()
                .filter(pago -> pago.getEstado() == EstadoPagoEnum.PAGADO)
                .map(Pago::getMonto)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        return venta.getTotal().subtract(pagado).max(BigDecimal.ZERO);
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
