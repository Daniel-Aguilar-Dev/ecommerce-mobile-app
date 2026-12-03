package utez.edu.mx.ecommerceapi.inventario.service;

import java.time.LocalDateTime;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import utez.edu.mx.ecommerceapi.inventario.dto.SalidaRequest;
import utez.edu.mx.ecommerceapi.inventario.dto.SalidaResponse;
import utez.edu.mx.ecommerceapi.inventario.entity.DetalleSalida;
import utez.edu.mx.ecommerceapi.inventario.entity.MotivoSalidaEnum;
import utez.edu.mx.ecommerceapi.inventario.entity.Salida;
import utez.edu.mx.ecommerceapi.inventario.repository.SalidaRepository;
import utez.edu.mx.ecommerceapi.productos.service.ProductoService;
import utez.edu.mx.ecommerceapi.shared.exception.BusinessException;
import utez.edu.mx.ecommerceapi.shared.exception.ErrorCode;
import utez.edu.mx.ecommerceapi.shared.exception.RecursoNoEncontradoException;
import utez.edu.mx.ecommerceapi.shared.util.SecurityUtils;
import utez.edu.mx.ecommerceapi.usuarios.repository.UsuarioRepository;

@Service
public class SalidaService {
    private final SalidaRepository salidas;
    private final UsuarioRepository usuarios;
    private final ProductoService productos;

    public SalidaService(SalidaRepository salidas, UsuarioRepository usuarios, ProductoService productos) {
        this.salidas = salidas; this.usuarios = usuarios; this.productos = productos;
    }

    @Transactional
    public SalidaResponse registrar(SalidaRequest request) {
        if (request.motivo() == MotivoSalidaEnum.VENTA_PEDIDO) {
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA,
                    "Las salidas por venta solo se generan al entregar un pedido");
        }
        var userId = SecurityUtils.usuarioActualId();
        var usuario = usuarios.findById(userId).orElseThrow(() -> new RecursoNoEncontradoException("Usuario", userId));
        var producto = productos.findEntityByIdOrThrow(request.productoId());
        // Respeta stock reservado y realiza el descuento bajo bloqueo pesimista.
        productos.decreaseProductStock(request.productoId(), request.cantidad());
        Salida salida = new Salida();
        salida.setUsuario(usuario);
        salida.setFecha(LocalDateTime.now());
        salida.setMotivo(request.motivo());
        salida.setObservaciones(request.observaciones() == null ? null : request.observaciones().trim());
        DetalleSalida detalle = new DetalleSalida();
        detalle.setSalida(salida);
        detalle.setProducto(producto);
        detalle.setCantidad(request.cantidad());
        detalle.setCostoUnitario(producto.getCostoPromedio());
        salida.getDetalles().add(detalle);
        return map(salidas.saveAndFlush(salida));
    }

    @Transactional(readOnly = true)
    public List<SalidaResponse> historial(Long productoId) {
        return salidas.historial(productoId).stream().map(this::map).toList();
    }

    private SalidaResponse map(Salida salida) {
        var detalle = salida.getDetalles().getFirst();
        return new SalidaResponse(salida.getId(), detalle.getProducto().getId(), detalle.getProducto().getNombre(),
                detalle.getCantidad(), salida.getMotivo(), salida.getObservaciones(), salida.getFecha(),
                salida.getUsuario().getNombre() + " " + salida.getUsuario().getApellidos(),
                salida.getVenta() == null ? null : salida.getVenta().getId(), salida.isRevertida(),
                salida.getFechaReversion(), salida.getMotivoReversion(), salida.getRevertidaPorId());
    }
}
