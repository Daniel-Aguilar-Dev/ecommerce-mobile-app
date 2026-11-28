/*package utez.edu.mx.ecommerceapi.inventario.controller;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import utez.edu.mx.ecommerceapi.inventario.dto.EntradaRequest;
import utez.edu.mx.ecommerceapi.inventario.dto.EntradaResponse;
import utez.edu.mx.ecommerceapi.inventario.service.EntradaService;
import utez.edu.mx.ecommerceapi.shared.response.ApiResponse;

@Tag(name = "Entradas", description = "Registro de abastecimientos e historial de inventario")
@RestController
@RequestMapping("/api/v1/entradas")
public class EntradaController {
    private final EntradaService entradaService;

    public EntradaController(EntradaService entradaService) {
        this.entradaService = entradaService;
    }

    @Operation(summary = "Registra una entrada, actualiza existencias y costo promedio")
    @PostMapping
    public ResponseEntity<ApiResponse<EntradaResponse>> registrar(@Valid @RequestBody EntradaRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Entrada registrada correctamente", entradaService.registrar(request)));
    }

    @Operation(summary = "Consulta el historial de entradas, con filtros opcionales")
    @GetMapping
    public ResponseEntity<ApiResponse<List<EntradaResponse>>> historial(
            @RequestParam(required = false) Long productoId,
            @RequestParam(required = false) LocalDateTime fechaInicio,
            @RequestParam(required = false) LocalDateTime fechaFin) {
        return ResponseEntity.ok(ApiResponse.ok("Historial de entradas obtenido correctamente",
                entradaService.historial(productoId, fechaInicio, fechaFin)));
    }

    @Operation(summary = "Consulta una entrada por su identificador")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<EntradaResponse>> obtener(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok("Entrada obtenida correctamente", entradaService.obtener(id)));
    }
}
*/