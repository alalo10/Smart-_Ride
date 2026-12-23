package co.edu.uis.smartride.dto;

import java.time.OffsetDateTime;

import co.edu.uis.smartride.entidad.EstadoActual;
import co.edu.uis.smartride.entidad.EstadoEtiqueta;
import co.edu.uis.smartride.entidad.EstadoPerfil;
import co.edu.uis.smartride.entidad.EstadoRegistro;
import co.edu.uis.smartride.entidad.Genero;
import co.edu.uis.smartride.entidad.Gravedad;
import co.edu.uis.smartride.entidad.MotivoLectura;
import co.edu.uis.smartride.entidad.TipoDiscrepancia;
import co.edu.uis.smartride.entidad.TipoVehiculo;

/**
 * Lo que ve el vigilante al leer una etiqueta NFC.
 * Si valida es false, motivo dice por qué y el resto de datos viene vacío.
 */
public record LecturaEtiquetaDTO(
        String uid,
        boolean valida,
        MotivoLectura motivo,
        EstadoEtiqueta estadoEtiqueta,
        VehiculoInfo vehiculo,
        PropietarioInfo propietario,
        PrestamoInfo prestamo,
        AlertaInfo alerta) {

    public record VehiculoInfo(
            Long idVehiculo,
            TipoVehiculo tipo,
            String marca,
            String color,
            String descripcion,
            String fotoVehiculo,
            EstadoRegistro estadoRegistro,
            EstadoActual estadoActual) {
    }

    public record PropietarioInfo(
            Long idUsuario,
            String codigoEstudiantil,
            String nombres,
            String apellidos,
            Genero genero,
            Integer edad,
            String fotoPersona,
            EstadoPerfil estadoPerfil) {
    }

    public record PrestamoInfo(
            Long idPrestamo,
            String nombrePrestatario,
            String celularPrestatario,
            String fotoPrestatario,
            OffsetDateTime fechaFinPrevista) {
    }

    public record AlertaInfo(
            Long idAlerta,
            TipoDiscrepancia tipoDiscrepancia,
            Gravedad gravedad,
            String observacion,
            OffsetDateTime fechaEmision) {
    }

    /** Respuesta para una etiqueta que no se puede usar. */
    public static LecturaEtiquetaDTO invalida(String uid, MotivoLectura motivo, EstadoEtiqueta estado) {
        return new LecturaEtiquetaDTO(uid, false, motivo, estado, null, null, null, null);
    }
}
