package utez.edu.mx.ecommerceapi.ventas.controller;

import java.util.List;
import java.time.LocalDate;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import utez.edu.mx.ecommerceapi.shared.response.ApiResponse;
import utez.edu.mx.ecommerceapi.ventas.dto.VentaResponse;
import utez.edu.mx.ecommerceapi.ventas.dto.VentaRequest;
import utez.edu.mx.ecommerceapi.ventas.dto.AbonoRequest;
import utez.edu.mx.ecommerceapi.ventas.dto.AnularVentaRequest;
import utez.edu.mx.ecommerceapi.ventas.dto.ClienteVentaResponse;
import utez.edu.mx.ecommerceapi.ventas.service.VentaService;

@Tag(name = "Ventas", description = "Ventas físicas y ventas generadas al entregar pedidos")
@RestController
@RequestMapping("/api/v1/ventas")
public class VentaController {
    private final VentaService service;

    public VentaController(VentaService service) {
        this.service = service;
    }

    @Operation(summary = "Busca clientes para registrar una venta a crédito")
    @GetMapping("/clientes")
    public ResponseEntity<ApiResponse<List<ClienteVentaResponse>>> clientes(
            @RequestParam(required = false, defaultValue = "") String query) {
        return ResponseEntity.ok(ApiResponse.ok("Clientes obtenidos", service.buscarClientes(query)));
    }

    @Operation(summary = "Registra una venta física y descuenta el inventario")
    @PostMapping
    public ResponseEntity<ApiResponse<VentaResponse>> crear(@Valid @RequestBody VentaRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Venta registrada", service.crearVenta(request)));
    }

    @Operation(summary = "Consulta el historial de ventas, opcionalmente por pedido")
    @GetMapping
    public ResponseEntity<ApiResponse<List<VentaResponse>>> historial(
            @RequestParam(required = false) Long pedidoId,
            @RequestParam(required = false) LocalDate fechaDesde,
            @RequestParam(required = false) LocalDate fechaHasta,
            @RequestParam(required = false) Long responsableId,
            @RequestParam(required = false) Long productoId,
            @RequestParam(required = false) String origen) {
        return ResponseEntity.ok(ApiResponse.ok("Historial de ventas obtenido",
                service.historial(pedidoId, fechaDesde, fechaHasta, responsableId, productoId, origen)));
    }

    @Operation(summary = "Consulta una venta con sus detalles y pagos")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<VentaResponse>> obtener(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok("Venta obtenida", service.obtener(id)));
    }

    @Operation(summary = "Registra un abono o liquida una venta a crédito")
    @PostMapping("/{id}/abonos")
    public ResponseEntity<ApiResponse<VentaResponse>> registrarAbono(
            @PathVariable Long id,
            @Valid @RequestBody AbonoRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Abono registrado", service.registrarAbono(id, request)));
    }

    @Operation(summary = "Anula una venta, conserva su historial y repone su inventario")
    @PatchMapping("/{id}/anular")
    public ResponseEntity<ApiResponse<VentaResponse>> anular(
            @PathVariable Long id,
            @Valid @RequestBody AnularVentaRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Venta anulada y existencias repuestas",
                service.anularVenta(id, request)));
    }
}
