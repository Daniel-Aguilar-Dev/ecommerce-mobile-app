package utez.edu.mx.ecommerceapi.pagos.controller;

import java.time.LocalDate;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import utez.edu.mx.ecommerceapi.pagos.dto.PagoPendienteDto;
import utez.edu.mx.ecommerceapi.pagos.service.PagoPendienteService;
import utez.edu.mx.ecommerceapi.shared.response.ApiResponse;

@Tag(name = "Pagos pendientes", description = "Seguimiento de saldos de ventas a crédito")
@RestController
@RequestMapping("/api/v1/pagos")
public class PagoPendienteController {
    private final PagoPendienteService service;

    public PagoPendienteController(PagoPendienteService service) { this.service = service; }

    @Operation(summary = "Consulta las ventas con saldo pendiente para personal")
    @GetMapping("/pendientes")
    public ResponseEntity<ApiResponse<List<PagoPendienteDto>>> pendientes(
            @RequestParam(required = false) Long clienteId,
            @RequestParam(required = false) LocalDate fechaDesde,
            @RequestParam(required = false) LocalDate fechaHasta) {
        return ResponseEntity.ok(ApiResponse.ok("Pagos pendientes obtenidos",
                service.pendientesPersonal(clienteId, fechaDesde, fechaHasta)));
    }

    @Operation(summary = "Consulta los pagos pendientes del cliente autenticado")
    @GetMapping("/mis-pendientes")
    public ResponseEntity<ApiResponse<List<PagoPendienteDto>>> misPendientes(
            @RequestParam(required = false) LocalDate fechaDesde,
            @RequestParam(required = false) LocalDate fechaHasta) {
        return ResponseEntity.ok(ApiResponse.ok("Tus pagos pendientes obtenidos",
                service.misPendientes(fechaDesde, fechaHasta)));
    }

    @Operation(summary = "Consulta el historial de pagos de una venta propia")
    @GetMapping("/mis-pendientes/{ventaId}")
    public ResponseEntity<ApiResponse<PagoPendienteDto>> miPendiente(@PathVariable Long ventaId) {
        return ResponseEntity.ok(ApiResponse.ok("Historial de pagos obtenido", service.miPendiente(ventaId)));
    }
}
