package co.edu.uis.smartride.servicio;

import java.time.LocalDate;
import java.time.Period;
import java.time.ZoneId;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import co.edu.uis.smartride.dto.LecturaEtiquetaDTO;
import co.edu.uis.smartride.dto.LecturaEtiquetaDTO.AlertaInfo;
import co.edu.uis.smartride.dto.LecturaEtiquetaDTO.PrestamoInfo;
import co.edu.uis.smartride.dto.LecturaEtiquetaDTO.PropietarioInfo;
import co.edu.uis.smartride.dto.LecturaEtiquetaDTO.VehiculoInfo;
import co.edu.uis.smartride.entidad.AsignacionEtiqueta;
import co.edu.uis.smartride.entidad.EstadoAlerta;
import co.edu.uis.smartride.entidad.EstadoPrestamo;
import co.edu.uis.smartride.entidad.EtiquetaNFC;
import co.edu.uis.smartride.entidad.MotivoLectura;
import co.edu.uis.smartride.entidad.Usuario;
import co.edu.uis.smartride.entidad.Vehiculo;
import co.edu.uis.smartride.repositorio.AlertaRepositorio;
import co.edu.uis.smartride.repositorio.AsignacionEtiquetaRepositorio;
import co.edu.uis.smartride.repositorio.EtiquetaNFCRepositorio;
import co.edu.uis.smartride.repositorio.PrestamoRepositorio;

@Service
public class LecturaEtiquetaServicio {

    private static final ZoneId ZONA = ZoneId.of("America/Bogota");
    private static final List<EstadoAlerta> ALERTA_SIN_RESOLVER =
            List.of(EstadoAlerta.ABIERTA, EstadoAlerta.NOTIFICADA);

    private final EtiquetaNFCRepositorio etiquetaRepositorio;
    private final AsignacionEtiquetaRepositorio asignacionRepositorio;
    private final PrestamoRepositorio prestamoRepositorio;
    private final AlertaRepositorio alertaRepositorio;

    public LecturaEtiquetaServicio(EtiquetaNFCRepositorio etiquetaRepositorio,
            AsignacionEtiquetaRepositorio asignacionRepositorio,
            PrestamoRepositorio prestamoRepositorio,
            AlertaRepositorio alertaRepositorio) {
        this.etiquetaRepositorio = etiquetaRepositorio;
        this.asignacionRepositorio = asignacionRepositorio;
        this.prestamoRepositorio = prestamoRepositorio;
        this.alertaRepositorio = alertaRepositorio;
    }

    @Transactional(readOnly = true)
    public LecturaEtiquetaDTO leer(String uidLeido) {
        // 1. Normalizar el UID: solo caracteres hexadecimales, en mayúscula (04:a1:... -> 04A1...)
        String uid = uidLeido.replaceAll("[^0-9A-Fa-f]", "").toUpperCase();

        // 2. ¿La etiqueta existe?
        Optional<EtiquetaNFC> encontrada = etiquetaRepositorio.findById(uid);
        if (encontrada.isEmpty()) {
            return LecturaEtiquetaDTO.invalida(uid, MotivoLectura.NO_REGISTRADA, null);
        }
        EtiquetaNFC etiqueta = encontrada.get();

        // 3. ¿Está en un estado que permite usarla?
        MotivoLectura motivo = switch (etiqueta.getEstado()) {
            case DISPONIBLE -> MotivoLectura.SIN_ASIGNAR;
            case INACTIVA -> MotivoLectura.INACTIVA;
            case PERDIDA -> MotivoLectura.PERDIDA;
            case ASIGNADA, EN_ALERTA -> null;
        };
        if (motivo != null) {
            return LecturaEtiquetaDTO.invalida(uid, motivo, etiqueta.getEstado());
        }

        // 4. ¿Qué vehículo identifica hoy?
        Optional<AsignacionEtiqueta> asignacion = asignacionRepositorio.findByEtiquetaUidAndFechaFinIsNull(uid);
        if (asignacion.isEmpty()) {
            return LecturaEtiquetaDTO.invalida(uid, MotivoLectura.SIN_ASIGNAR, etiqueta.getEstado());
        }
        Vehiculo vehiculo = asignacion.get().getVehiculo();
        Usuario propietario = vehiculo.getPropietario();

        // 5. ¿Tiene un préstamo activo?
        PrestamoInfo prestamo = prestamoRepositorio
                .findByVehiculoIdVehiculoAndEstadoPrestamo(vehiculo.getIdVehiculo(), EstadoPrestamo.ACTIVO)
                .map(p -> new PrestamoInfo(p.getIdPrestamo(), p.getNombrePrestatario(),
                        p.getCelularPrestatario(), p.getFotoPrestatario(), p.getFechaFinPrevista()))
                .orElse(null);

        // 6. ¿Tiene una alerta sin resolver?
        AlertaInfo alerta = alertaRepositorio
                .findFirstByVehiculoIdVehiculoAndEstadoAlertaIn(vehiculo.getIdVehiculo(), ALERTA_SIN_RESOLVER)
                .map(a -> new AlertaInfo(a.getIdAlerta(), a.getTipoDiscrepancia(), a.getGravedad(),
                        a.getObservacion(), a.getFechaEmision()))
                .orElse(null);

        // 7. Armar la respuesta
        VehiculoInfo vehiculoInfo = new VehiculoInfo(vehiculo.getIdVehiculo(), vehiculo.getTipo(),
                vehiculo.getMarca(), vehiculo.getColor(), vehiculo.getDescripcion(),
                vehiculo.getFotoVehiculo(), vehiculo.getEstadoRegistro(), vehiculo.getEstadoActual());

        PropietarioInfo propietarioInfo = new PropietarioInfo(propietario.getIdUsuario(),
                propietario.getCodigoEstudiantil(), propietario.getNombres(), propietario.getApellidos(),
                propietario.getGenero(), calcularEdad(propietario.getFechaNacimiento()),
                propietario.getFotoPersona(), propietario.getEstadoPerfil());

        return new LecturaEtiquetaDTO(uid, true, null, etiqueta.getEstado(),
                vehiculoInfo, propietarioInfo, prestamo, alerta);
    }

    private Integer calcularEdad(LocalDate fechaNacimiento) {
        if (fechaNacimiento == null) {
            return null;
        }
        return Period.between(fechaNacimiento, LocalDate.now(ZONA)).getYears();
    }
}
