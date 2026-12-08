package utez.edu.mx.ecommerceapi.inventario.dto;

import java.time.LocalDateTime;
import utez.edu.mx.ecommerceapi.inventario.entity.MotivoSalidaEnum;

public record SalidaResponse(Long id, Long productoId, String productoNombre, int cantidad,
        MotivoSalidaEnum motivo, String observaciones, LocalDateTime fecha, String usuarioResponsable,
        Long ventaId, boolean revertida, LocalDateTime fechaReversion, String motivoReversion,
        Long revertidaPorId) {}
