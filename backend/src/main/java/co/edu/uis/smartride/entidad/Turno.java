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
@Table(name="turno")
public class Turno {
	
	@Id
	@GeneratedValue(strategy=GenerationType.IDENTITY)
	private Long idTurno;
	
	@JsonIgnore
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name="id_vigilante")
	private Usuario vigilante;
	
	@JsonIgnore
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name="id_porteria")
	private Porteria porteria;
	
	@Enumerated(EnumType.STRING)
	private Jornada jornada;
	
	public Long getIdTurno() {
		return idTurno;
	}

	public Usuario getVigilante() {
		return vigilante;
	}

	public Porteria getPorteria() {
		return porteria;
	}

	public Jornada getJornada() {
		return jornada;
	}

	public OffsetDateTime getFechaInicio() {
		return fechaInicio;
	}

	public OffsetDateTime getFechaFin() {
		return fechaFin;
	}

	public TipoCierre getTipoCierre() {
		return tipoCierre;
	}

	private OffsetDateTime fechaInicio;
    private OffsetDateTime fechaFin;

    @Enumerated(EnumType.STRING)
    private TipoCierre tipoCierre;

    protected Turno() {
        // Constructor vacío que necesita JPA
    }
}
