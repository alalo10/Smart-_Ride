package co.edu.uis.smartride.entidad;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "porteria")
public class Porteria {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long idPorteria;

    private String nombre;

    private String ubicacion;

    private boolean activa;

    protected Porteria() {
        // Constructor vacío que necesita JPA para crear objetos desde la base
    }

    public Long getIdPorteria() {
        return idPorteria;
    }

    public String getNombre() {
        return nombre;
    }

    public String getUbicacion() {
        return ubicacion;
    }

    public boolean isActiva() {
        return activa;
    }
}
