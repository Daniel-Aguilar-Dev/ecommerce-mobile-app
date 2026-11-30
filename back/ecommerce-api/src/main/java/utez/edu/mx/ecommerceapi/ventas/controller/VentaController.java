package utez.edu.mx.ecommerceapi.ventas.controller;

import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import utez.edu.mx.ecommerceapi.shared.response.ApiResponse;
import utez.edu.mx.ecommerceapi.ventas.dto.VentaResponse;
import utez.edu.mx.ecommerceapi.ventas.service.VentaService;

@Tag(name = "Ventas", description = "Ventas generadas al entregar pedidos")
@RestController
@RequestMapping("/api/v1/ventas")
public class VentaController {
    private final VentaService service;

    public VentaController(VentaService service) {
        this.service = service;
    }

    @Operation(summary = "Consulta el historial de ventas, opcionalmente por pedido")
    @GetMapping
    public ResponseEntity<ApiResponse<List<VentaResponse>>> historial(
            @RequestParam(required = false) Long pedidoId) {
        return ResponseEntity.ok(ApiResponse.ok("Historial de ventas obtenido", service.historial(pedidoId)));
    }

    @Operation(summary = "Consulta una venta con sus detalles y pagos")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<VentaResponse>> obtener(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok("Venta obtenida", service.obtener(id)));
    }
}
