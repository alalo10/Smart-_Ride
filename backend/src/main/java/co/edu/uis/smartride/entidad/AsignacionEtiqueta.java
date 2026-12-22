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
@Table(name="asignacion_etiqueta")
public class AsignacionEtiqueta {
	
	@Id
	@GeneratedValue(strategy= GenerationType.IDENTITY)
	private Long idAsignacion;
	
	@JsonIgnore
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name="uid")
	private EtiquetaNFC etiqueta;
	
	@JsonIgnore
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name="id_vehiculo")
	private Vehiculo vehiculo;
	
	@JsonIgnore
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name="id_admin_asigna")
	private Usuario adminAsigna;
	
	private OffsetDateTime fechaInicio;
	private OffsetDateTime fechaFin;
	
	public Long getIdAsignacion() {
		return idAsignacion;
	}

	public EtiquetaNFC getEtiqueta() {
		return etiqueta;
	}

	public Vehiculo getVehiculo() {
		return vehiculo;
	}

	public Usuario getAdminAsigna() {
		return adminAsigna;
	}

	public OffsetDateTime getFechaInicio() {
		return fechaInicio;
	}

	public OffsetDateTime getFechaFin() {
		return fechaFin;
	}

	public MotivoFin getMotivoFin() {
		return motivoFin;
	}

	@Enumerated(EnumType.STRING)
	private MotivoFin motivoFin;
	
	protected AsignacionEtiqueta() {
		
	}
}
