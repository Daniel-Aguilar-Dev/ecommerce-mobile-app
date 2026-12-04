package utez.edu.mx.ecommerceapi.inventario.service;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import utez.edu.mx.ecommerceapi.inventario.dto.DetalleEntradaRequest;
import utez.edu.mx.ecommerceapi.inventario.dto.EntradaRequest;
import utez.edu.mx.ecommerceapi.inventario.dto.EntradaResponse;
import utez.edu.mx.ecommerceapi.inventario.entity.DetalleEntrada;
import utez.edu.mx.ecommerceapi.inventario.entity.Entrada;
import utez.edu.mx.ecommerceapi.inventario.repository.EntradaRepository;
import utez.edu.mx.ecommerceapi.productos.entity.Producto;
import utez.edu.mx.ecommerceapi.productos.repository.ProductoRepository;
import utez.edu.mx.ecommerceapi.productos.service.ProductoService;
import utez.edu.mx.ecommerceapi.shared.exception.BusinessException;
import utez.edu.mx.ecommerceapi.shared.exception.ErrorCode;
import utez.edu.mx.ecommerceapi.shared.exception.RecursoNoEncontradoException;
import utez.edu.mx.ecommerceapi.shared.util.SecurityUtils;
import utez.edu.mx.ecommerceapi.usuarios.entity.Usuario;
import utez.edu.mx.ecommerceapi.usuarios.repository.UsuarioRepository;

@Service
public class EntradaService {
    private final EntradaRepository entradaRepository;
    private final ProductoRepository productoRepository;
    private final UsuarioRepository usuarioRepository;
    private final ProductoService productoService;

    public EntradaService(
            EntradaRepository entradaRepository,
            ProductoRepository productoRepository,
            UsuarioRepository usuarioRepository,
            ProductoService productoService) {
        this.entradaRepository = entradaRepository;
        this.productoRepository = productoRepository;
        this.usuarioRepository = usuarioRepository;
        this.productoService = productoService;
    }

    @Transactional
    public EntradaResponse registrar(EntradaRequest request) {
        Long usuarioId = SecurityUtils.usuarioActualId();
        Usuario usuario = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario", usuarioId));

        Entrada entrada = new Entrada();
        entrada.setUsuario(usuario);
        entrada.setFechaEntrada(request.fechaEntrada());
        entrada.setProveedor(request.proveedor() == null || request.proveedor().isBlank()
                ? null : request.proveedor().trim());

        for (DetalleEntradaRequest item : request.detalles()) {
            // Bloquea el producto y actualiza stock y costo promedio ponderado.
            productoService.increaseProductStock(item.productoId(), item.cantidad(), item.precioUnitario());
            Producto producto = productoRepository.findById(item.productoId())
                    .orElseThrow(() -> new RecursoNoEncontradoException("Producto", item.productoId()));
            producto.setPrecioCompra(item.precioUnitario());
            producto.setPrecioVenta(item.precioVenta());

            DetalleEntrada detalle = new DetalleEntrada();
            detalle.setEntrada(entrada);
            detalle.setProducto(producto);
            detalle.setCantidad(item.cantidad());
            detalle.setPrecioUnitario(item.precioUnitario());
            detalle.setPrecioVenta(item.precioVenta());
            entrada.getDetalles().add(detalle);
        }

        return toResponse(entradaRepository.saveAndFlush(entrada));
    }

    @Transactional(readOnly = true)
    public List<EntradaResponse> historial(Long productoId, LocalDateTime fechaInicio, LocalDateTime fechaFin) {
        if (fechaInicio != null && fechaFin != null && fechaInicio.isAfter(fechaFin)) {
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "La fecha inicial no puede ser posterior a la fecha final");
        }
        if (productoId != null && !productoRepository.existsById(productoId)) {
            throw new RecursoNoEncontradoException("Producto", productoId);
        }
        return entradaRepository.buscarHistorial(productoId, fechaInicio, fechaFin).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public EntradaResponse obtener(Long id) {
        Entrada entrada = entradaRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Entrada", id));
        return toResponse(entrada);
    }

    private EntradaResponse toResponse(Entrada entrada) {
        boolean ocultarCosto = SecurityUtils.tieneRol("EMPLEADO");
        List<EntradaResponse.DetalleResponse> detalles = entrada.getDetalles().stream()
                .map(detalle -> new EntradaResponse.DetalleResponse(
                        detalle.getId(),
                        detalle.getProducto().getId(),
                        detalle.getProducto().getNombre(),
                        detalle.getCantidad(),
                        ocultarCosto ? null : detalle.getPrecioUnitario(),
                        detalle.getPrecioVenta()))
                .toList();
        return new EntradaResponse(
                entrada.getId(),
                entrada.getFechaEntrada(),
                entrada.getProveedor(),
                entrada.getUsuario().getNombre() + " " + entrada.getUsuario().getApellidos(),
                detalles);
    }
}
