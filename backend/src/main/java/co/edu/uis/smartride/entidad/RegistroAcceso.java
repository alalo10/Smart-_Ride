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
@Table(name = "registro_acceso")
public class RegistroAcceso {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idRegistro;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_turno")
    private Turno turno;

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
    @JoinColumn(name = "id_prestamo")
    private Prestamo prestamo;

    @Enumerated(EnumType.STRING)
    private TipoMovimiento tipoMovimiento;

    private OffsetDateTime fechaHora;
    public Long getIdRegistro() {
		return idRegistro;
	}

	public Turno getTurno() {
		return turno;
	}

	public EtiquetaNFC getEtiqueta() {
		return etiqueta;
	}

	public Vehiculo getVehiculo() {
		return vehiculo;
	}

	public Prestamo getPrestamo() {
		return prestamo;
	}

	public TipoMovimiento getTipoMovimiento() {
		return tipoMovimiento;
	}

	public OffsetDateTime getFechaHora() {
		return fechaHora;
	}

	public boolean isConAlertaActiva() {
		return conAlertaActiva;
	}

	public boolean isInconsistente() {
		return inconsistente;
	}

	public String getObservacion() {
		return observacion;
	}

	private boolean conAlertaActiva;
    private boolean inconsistente;
    private String observacion;

    protected RegistroAcceso() {
        // Constructor vacío que necesita JPA
    }
}