package utez.edu.mx.ecommerceapi.carrito.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.Data;

import java.util.List;

/** Entrada mínima para validar stock; los demás datos del producto enviados por la app se ignoran. */
@Data
@JsonIgnoreProperties(ignoreUnknown = true)
public class ValidarCarritoRequest {
    @NotEmpty(message = "El carrito debe contener al menos un producto")
    @Valid
    private List<Item> items;

    @Data
    @JsonIgnoreProperties(ignoreUnknown = true)
    public static class Item {
        @NotNull(message = "El producto es obligatorio")
        @Valid
        private Producto producto;

        @NotNull(message = "La cantidad es obligatoria")
        @Positive(message = "La cantidad debe ser mayor a cero")
        private Integer cantidad;
    }

    @Data
    @JsonIgnoreProperties(ignoreUnknown = true)
    public static class Producto {
        @NotNull(message = "El id del producto es obligatorio")
        @Positive(message = "El id del producto debe ser mayor a cero")
        private Long id;
    }
}
