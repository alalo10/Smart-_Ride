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
@Table(name="vehiculo")
public class Vehiculo {
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long idVehiculo;
	
	@JsonIgnore
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name="id_propietario")
	private Usuario propietario;
	
	@Enumerated(EnumType.STRING)
	private TipoVehiculo tipo;
	
	private String marca;
	private String color;
	private String numeroSerie;
	private String descripcion;
	private String fotoVehiculo;
	
	@Enumerated(EnumType.STRING)
	private EstadoRegistro estadoRegistro;
	
	@Enumerated(EnumType.STRING)
	private EstadoActual estadoActual;
	
	private boolean activo;
	public Long getIdVehiculo() {
		return idVehiculo;
	}

	public Usuario getPropietario() {
		return propietario;
	}

	public TipoVehiculo getTipo() {
		return tipo;
	}

	public String getMarca() {
		return marca;
	}

	public String getColor() {
		return color;
	}

	public String getNumeroSerie() {
		return numeroSerie;
	}

	public String getDescripcion() {
		return descripcion;
	}

	public String getFotoVehiculo() {
		return fotoVehiculo;
	}

	public EstadoRegistro getEstadoRegistro() {
		return estadoRegistro;
	}

	public EstadoActual getEstadoActual() {
		return estadoActual;
	}

	public boolean isActivo() {
		return activo;
	}

	public OffsetDateTime getFechaRegistro() {
		return fechaRegistro;
	}

	public OffsetDateTime getFechaBaja() {
		return fechaBaja;
	}

	private OffsetDateTime fechaRegistro;
    private OffsetDateTime fechaBaja;
    
    protected Vehiculo() {
        // Constructor vacío que necesita JPA
    }
	
}
