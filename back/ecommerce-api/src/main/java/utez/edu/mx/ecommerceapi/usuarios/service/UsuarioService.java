package utez.edu.mx.ecommerceapi.usuarios.service;

import java.util.List;
import java.util.Locale;
import java.util.ArrayList;
import java.util.Comparator;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import utez.edu.mx.ecommerceapi.shared.exception.BusinessException;
import utez.edu.mx.ecommerceapi.shared.exception.ErrorCode;
import utez.edu.mx.ecommerceapi.shared.exception.RecursoNoEncontradoException;
import utez.edu.mx.ecommerceapi.shared.util.SecurityUtils;
import utez.edu.mx.ecommerceapi.auth.service.RefreshTokenService;
import utez.edu.mx.ecommerceapi.usuarios.dto.UsuarioEstadoRequest;
import utez.edu.mx.ecommerceapi.usuarios.dto.UsuarioInternoRequest;
import utez.edu.mx.ecommerceapi.usuarios.dto.UsuarioResponse;
import utez.edu.mx.ecommerceapi.usuarios.dto.UsuarioRolRequest;
import utez.edu.mx.ecommerceapi.usuarios.entity.Rol;
import utez.edu.mx.ecommerceapi.usuarios.entity.RolEnum;
import utez.edu.mx.ecommerceapi.usuarios.entity.Usuario;
import utez.edu.mx.ecommerceapi.usuarios.repository.RolRepository;
import utez.edu.mx.ecommerceapi.usuarios.repository.UsuarioRepository;

@Service
public class UsuarioService {
    private final UsuarioRepository usuarios;
    private final RolRepository roles;
    private final PasswordEncoder encoder;
    private final RefreshTokenService sesiones;

    public UsuarioService(UsuarioRepository usuarios, RolRepository roles, PasswordEncoder encoder, RefreshTokenService sesiones) {
        this.usuarios = usuarios; this.roles = roles; this.encoder = encoder; this.sesiones = sesiones;
    }

    @Transactional(readOnly = true)
    public List<UsuarioResponse> listar(RolEnum rol, String query) {
        validarRolInterno(rol, true);
        String filtro = query == null || query.isBlank() ? null : query.trim();
        List<Usuario> encontrados = rol == null
                ? new ArrayList<>(usuarios.buscarAdministracion(RolEnum.ADMINISTRADOR, filtro))
                : new ArrayList<>(usuarios.buscarAdministracion(rol, filtro));
        if (rol == null) encontrados.addAll(usuarios.buscarAdministracion(RolEnum.EMPLEADO, filtro));
        return encontrados.stream().sorted(Comparator.comparing(Usuario::getNombre)
                .thenComparing(Usuario::getApellidos)).map(this::dto).toList();
    }

    @Transactional
    public UsuarioResponse crear(UsuarioInternoRequest request) {
        validarRolInterno(request.rol(), false);
        String correo = request.correo().trim().toLowerCase(Locale.ROOT);
        String telefono = request.telefono().trim();
        validarUnicos(correo, telefono);
        Rol rol = roles.findByNombreRol(request.rol())
                .orElseThrow(() -> new RecursoNoEncontradoException("Rol", request.rol()));
        Usuario u = new Usuario();
        u.setNombre(request.nombre().trim()); u.setApellidos(request.apellidos().trim());
        u.setCorreo(correo); u.setTelefono(telefono); u.setContrasena(encoder.encode(request.contrasena()));
        u.setRol(rol); u.setStatus(true);
        return dto(usuarios.save(u));
    }

    @Transactional
    public UsuarioResponse cambiarEstado(Long id, UsuarioEstadoRequest request) {
        if (id.equals(SecurityUtils.usuarioActualId()) && !request.activo())
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "No puedes desactivar tu propia cuenta");
        Usuario u = usuarios.findById(id).orElseThrow(() -> new RecursoNoEncontradoException("Usuario", id));
        if (u.getRol().getNombreRol() == RolEnum.CLIENTE)
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "Solo se administran usuarios internos aquí");
        u.setStatus(request.activo());
        if (!request.activo()) sesiones.revocarSesionesUsuario(id);
        return dto(u);
    }

    @Transactional
    public UsuarioResponse cambiarRol(Long id, UsuarioRolRequest request) {
        if (id.equals(SecurityUtils.usuarioActualId()))
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "No puedes cambiar tu propio rol");
        validarRolInterno(request.rol(), false);
        Usuario u = usuarios.findById(id).orElseThrow(() -> new RecursoNoEncontradoException("Usuario", id));
        if (u.getRol().getNombreRol() == RolEnum.CLIENTE)
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "No puedes convertir una cuenta cliente desde este módulo");
        Rol rol = roles.findByNombreRol(request.rol())
                .orElseThrow(() -> new RecursoNoEncontradoException("Rol", request.rol()));
        u.setRol(rol);
        sesiones.revocarSesionesUsuario(id);
        return dto(u);
    }

    private void validarUnicos(String correo, String telefono) {
        if (usuarios.existsByCorreoIgnoreCase(correo) || usuarios.existsByTelefono(telefono))
            throw new BusinessException(ErrorCode.DATO_DUPLICADO, "El correo o teléfono ya está registrado");
    }

    private void validarRolInterno(RolEnum rol, boolean permitirNulo) {
        if (rol == null && permitirNulo) return;
        if (rol != RolEnum.ADMINISTRADOR && rol != RolEnum.EMPLEADO)
            throw new BusinessException(ErrorCode.VALIDACION_FALLIDA, "El rol debe ser ADMINISTRADOR o EMPLEADO");
    }

    private UsuarioResponse dto(Usuario u) {
        return new UsuarioResponse(u.getId(), u.getNombre(), u.getApellidos(), u.getCorreo(),
                u.getTelefono(), u.getRol().getNombreRol(), u.isStatus());
    }
}
