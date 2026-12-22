package co.edu.uis.smartride.entidad;

import java.time.OffsetDateTime;

import com.fasterxml.jackson.annotation.JsonIgnore;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "alerta")
public class Alerta {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idAlerta;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "uid")
    private EtiquetaNFC etiqueta;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_vehiculo")
    private Vehiculo vehiculo;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_usuario_emite")
    private Usuario usuarioEmite;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_turno")
    private Turno turno;

    @Enumerated(EnumType.STRING)
    private TipoDiscrepancia tipoDiscrepancia;

    @Enumerated(EnumType.STRING)
    private Gravedad gravedad;

    private String observacion;

    @Enumerated(EnumType.STRING)
    private EstadoAlerta estadoAlerta;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_admin_gestiona")
    private Usuario adminGestiona;

    public Long getIdAlerta() {
		return idAlerta;
	}

	public EtiquetaNFC getEtiqueta() {
		return etiqueta;
	}

	public Vehiculo getVehiculo() {
		return vehiculo;
	}

	public Usuario getUsuarioEmite() {
		return usuarioEmite;
	}

	public Turno getTurno() {
		return turno;
	}

	public TipoDiscrepancia getTipoDiscrepancia() {
		return tipoDiscrepancia;
	}

	public Gravedad getGravedad() {
		return gravedad;
	}

	public String getObservacion() {
		return observacion;
	}

	public EstadoAlerta getEstadoAlerta() {
		return estadoAlerta;
	}

	public Usuario getAdminGestiona() {
		return adminGestiona;
	}

	public Usuario getEstudianteNotificado() {
		return estudianteNotificado;
	}

	public OffsetDateTime getFechaEmision() {
		return fechaEmision;
	}

	public OffsetDateTime getFechaNotificacion() {
		return fechaNotificacion;
	}

	public OffsetDateTime getFechaCierre() {
		return fechaCierre;
	}

	public String getNotaResolucion() {
		return notaResolucion;
	}

	@JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_estudiante_notificado")
    private Usuario estudianteNotificado;

    private OffsetDateTime fechaEmision;
    private OffsetDateTime fechaNotificacion;
    private OffsetDateTime fechaCierre;
    private String notaResolucion;

    protected Alerta() {
        // Constructor vacío que necesita JPA
    }
}
