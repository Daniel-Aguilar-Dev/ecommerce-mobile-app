package utez.edu.mx.ecommerceapi.usuarios.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import utez.edu.mx.ecommerceapi.usuarios.entity.Usuario;
import utez.edu.mx.ecommerceapi.usuarios.entity.RolEnum;

import java.util.Optional;
import java.util.List;

public interface UsuarioRepository extends JpaRepository<Usuario, Long> {

    Optional<Usuario> findByCorreoIgnoreCase(String correo);

    boolean existsByCorreoIgnoreCase(String correo);

    boolean existsByTelefono(String telefono);

    boolean existsByTelefonoAndIdNot(String telefono, Long id);

    @Query("select u from Usuario u join fetch u.rol where " +
            "(:rol is null or u.rol.nombreRol = :rol) and " +
            "(:query is null or lower(concat(u.nombre, ' ', u.apellidos)) like lower(concat('%', :query, '%')) " +
            "or lower(u.correo) like lower(concat('%', :query, '%'))) order by u.nombre, u.apellidos")
    List<Usuario> buscarAdministracion(@Param("rol") RolEnum rol, @Param("query") String query);

    @Query("select u from Usuario u join fetch u.rol where u.status = true " +
            "and u.rol.nombreRol = :rol and " +
            "(:query is null or lower(concat(u.nombre, ' ', u.apellidos)) like lower(concat('%', :query, '%')) " +
            "or lower(u.correo) like lower(concat('%', :query, '%'))) order by u.nombre, u.apellidos")
    java.util.List<Usuario> buscarActivosPorRolYTexto(@Param("rol") RolEnum rol, @Param("query") String query);
}
