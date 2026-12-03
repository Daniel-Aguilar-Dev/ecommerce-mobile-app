package utez.edu.mx.ecommerceapi.reportes.controller;

import java.time.LocalDate;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import utez.edu.mx.ecommerceapi.reportes.dto.DashboardResponse;
import utez.edu.mx.ecommerceapi.reportes.entity.PeriodoReporte;
import utez.edu.mx.ecommerceapi.reportes.service.DashboardService;
import utez.edu.mx.ecommerceapi.shared.response.ApiResponse;

@Tag(name = "Estadísticas y reportes", description = "Indicadores del dashboard administrativo")
@RestController
@RequestMapping("/api/v1/reportes")
public class DashboardController {
    private final DashboardService dashboard;

    public DashboardController(DashboardService dashboard) { this.dashboard = dashboard; }

    @Operation(summary = "Obtiene el dashboard financiero, de inventario y adeudos")
    @GetMapping("/dashboard")
    public ResponseEntity<ApiResponse<DashboardResponse>> obtener(
            @RequestParam(defaultValue = "MES") PeriodoReporte periodo,
            @RequestParam(required = false) LocalDate fechaReferencia) {
        return ResponseEntity.ok(ApiResponse.ok("Dashboard obtenido",
                dashboard.obtener(periodo, fechaReferencia)));
    }
}
