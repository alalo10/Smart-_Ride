package co.edu.uis.smartride.entidad;

import java.time.OffsetDateTime;

import com.fasterxml.jackson.annotation.JsonIgnore;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name="etiqueta_nfc")
public class EtiquetaNFC {
	
	@Id
	private String uid;
	
	private String tipoChip;
	
	@Enumerated(EnumType.STRING)
	private EstadoEtiqueta estado;
	
	@JsonIgnore
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "id_admin_registra")
	private Usuario adminRegistra;
	
	private OffsetDateTime fechaRegistro;
	
	protected EtiquetaNFC() {
        // Constructor vacío que necesita JPA
    }

	public String getUid() {
		return uid;
	}

	public String getTipochip() {
		return tipoChip;
	}

	public EstadoEtiqueta getEstado() {
		return estado;
	}

	public Usuario getAdminRegistra() {
		return adminRegistra;
	}

	public OffsetDateTime getFechaRegistro() {
		return fechaRegistro;
	}
	
	
}
