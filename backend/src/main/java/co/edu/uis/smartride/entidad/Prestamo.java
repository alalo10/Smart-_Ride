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
@Table(name = "prestamo")
public class Prestamo {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idPrestamo;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_vehiculo")
    private Vehiculo vehiculo;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_usuario_registra")
    private Usuario usuarioRegistra;

    private String nombrePrestatario;
    private String celularPrestatario;
    private String fotoPrestatario;
    private boolean declaraAutorizacion;
    private OffsetDateTime fechaInicio;
    private OffsetDateTime fechaFinPrevista;
    private OffsetDateTime fechaFin;

    public Long getIdPrestamo() {
		return idPrestamo;
	}

	public Vehiculo getVehiculo() {
		return vehiculo;
	}

	public Usuario getUsuarioRegistra() {
		return usuarioRegistra;
	}

	public String getNombrePrestatario() {
		return nombrePrestatario;
	}

	public String getCelularPrestatario() {
		return celularPrestatario;
	}

	public String getFotoPrestatario() {
		return fotoPrestatario;
	}

	public boolean isDeclaraAutorizacion() {
		return declaraAutorizacion;
	}

	public OffsetDateTime getFechaInicio() {
		return fechaInicio;
	}

	public OffsetDateTime getFechaFinPrevista() {
		return fechaFinPrevista;
	}

	public OffsetDateTime getFechaFin() {
		return fechaFin;
	}

	public EstadoPrestamo getEstadoPrestamo() {
		return estadoPrestamo;
	}

	public OffsetDateTime getFechaEliminacionFoto() {
		return fechaEliminacionFoto;
	}

	@Enumerated(EnumType.STRING)
    private EstadoPrestamo estadoPrestamo;

    private OffsetDateTime fechaEliminacionFoto;

    protected Prestamo() {
        // Constructor vacío que necesita JPA
    }
}
