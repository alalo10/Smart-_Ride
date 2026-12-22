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
@Table(name = "lectura_invalida")
public class LecturaInvalida {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idLectura;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_turno")
    private Turno turno;

    private String uidLeido;

    @Enumerated(EnumType.STRING)
    private MotivoLectura motivo;

    private OffsetDateTime fechaHora;

    protected LecturaInvalida() {
        // Constructor vacío que necesita JPA
    }

	public Long getIdLectura() {
		return idLectura;
	}

	public Turno getTurno() {
		return turno;
	}

	public String getUidLeido() {
		return uidLeido;
	}

	public MotivoLectura getMotivo() {
		return motivo;
	}

	public OffsetDateTime getFechaHora() {
		return fechaHora;
	}
}
