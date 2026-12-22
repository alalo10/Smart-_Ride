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
@Table(name = "token_verificacion")
public class TokenVerificacion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idToken;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_usuario")
    private Usuario usuario;

    @Enumerated(EnumType.STRING)
    private TipoToken tipo;

    @JsonIgnore
    private String codigoHash;

    private OffsetDateTime fechaCreacion;
    private OffsetDateTime fechaExpiracion;
    private short intentos;
    private OffsetDateTime fechaUso;

    protected TokenVerificacion() {
        // Constructor vacío que necesita JPA
    }

	public Long getIdToken() {
		return idToken;
	}

	public Usuario getUsuario() {
		return usuario;
	}

	public TipoToken getTipo() {
		return tipo;
	}

	public String getCodigoHash() {
		return codigoHash;
	}

	public OffsetDateTime getFechaCreacion() {
		return fechaCreacion;
	}

	public OffsetDateTime getFechaExpiracion() {
		return fechaExpiracion;
	}

	public short getIntentos() {
		return intentos;
	}

	public OffsetDateTime getFechaUso() {
		return fechaUso;
	}
}
