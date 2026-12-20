package co.edu.uis.smartride.entidad;

import java.time.LocalDate;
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
@Table(name = "usuario")
public class Usuario {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idUsuario;

    @Enumerated(EnumType.STRING)
    private Rol rol;

    private String codigoEstudiantil;
    private String nombreUsuario;

    @JsonIgnore
    private String passwordHash;

    private boolean debeCambiarPassword;

    @Enumerated(EnumType.STRING)
    private TipoDocumento tipoDocumento;

    private String documento;
    private String nombres;
    private String apellidos;

    @Enumerated(EnumType.STRING)
    private Genero genero;

    private LocalDate fechaNacimiento;
    private String celular;
    private String correoInstitucional;
    private boolean correoVerificado;
    private String fotoPersona;

    @Enumerated(EnumType.STRING)
    private EstadoPerfil estadoPerfil;

    private boolean autorizaTratamientoDatos;
    private OffsetDateTime fechaAutorizacion;
    private boolean activo;
    private OffsetDateTime fechaBaja;

    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_usuario_crea")
    private Usuario usuarioCrea;

    private OffsetDateTime fechaRegistro;

    protected Usuario() {
        // Constructor vacío que necesita JPA
    }

	public Long getIdUsuario() {
		return idUsuario;
	}

	public Rol getRol() {
		return rol;
	}

	public String getCodigoEstudiantil() {
		return codigoEstudiantil;
	}

	public String getNombreUsuario() {
		return nombreUsuario;
	}

	public String getPasswordHash() {
		return passwordHash;
	}

	public boolean isDebeCambiarPassword() {
		return debeCambiarPassword;
	}

	public TipoDocumento getTipoDocumento() {
		return tipoDocumento;
	}

	public String getDocumento() {
		return documento;
	}

	public String getNombres() {
		return nombres;
	}

	public String getApellidos() {
		return apellidos;
	}

	public Genero getGenero() {
		return genero;
	}

	public LocalDate getFechaNacimiento() {
		return fechaNacimiento;
	}

	public String getCelular() {
		return celular;
	}

	public String getCorreoInstitucional() {
		return correoInstitucional;
	}

	public boolean isCorreoVerificado() {
		return correoVerificado;
	}

	public String getFotoPersona() {
		return fotoPersona;
	}

	public EstadoPerfil getEstadoPerfil() {
		return estadoPerfil;
	}

	public boolean isAutorizaTratamientoDatos() {
		return autorizaTratamientoDatos;
	}

	public OffsetDateTime getFechaAutorizacion() {
		return fechaAutorizacion;
	}

	public boolean isActivo() {
		return activo;
	}

	public OffsetDateTime getFechaBaja() {
		return fechaBaja;
	}

	public Usuario getUsuarioCrea() {
		return usuarioCrea;
	}

	public OffsetDateTime getFechaRegistro() {
		return fechaRegistro;
	}
}
