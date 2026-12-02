package utez.edu.mx.ecommerceapi.inventario.entity;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import utez.edu.mx.ecommerceapi.usuarios.entity.Usuario;
import utez.edu.mx.ecommerceapi.ventas.entity.Venta;

@Getter @Setter @NoArgsConstructor
@Entity @Table(name = "salidas")
public class Salida {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "usuario_id", nullable = false)
    private Usuario usuario;
    @Column(nullable = false)
    private LocalDateTime fecha;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 30)
    private MotivoSalidaEnum motivo;
    @Column(length = 500)
    private String observaciones;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "venta_id", unique = true)
    private Venta venta;

    @Column(nullable = false, columnDefinition = "boolean not null default false")
    private boolean revertida = false;

    @Column(name = "fecha_reversion")
    private LocalDateTime fechaReversion;

    @Column(name = "motivo_reversion", length = 300)
    private String motivoReversion;

    @Column(name = "revertida_por_id")
    private Long revertidaPorId;

    @OneToMany(mappedBy = "salida", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<DetalleSalida> detalles = new ArrayList<>();
}
