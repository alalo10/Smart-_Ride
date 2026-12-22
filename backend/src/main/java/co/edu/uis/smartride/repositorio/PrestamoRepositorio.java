package co.edu.uis.smartride.repositorio;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import co.edu.uis.smartride.entidad.EstadoPrestamo;
import co.edu.uis.smartride.entidad.Prestamo;

public interface PrestamoRepositorio extends JpaRepository<Prestamo, Long> {

    Optional<Prestamo> findByVehiculoIdVehiculoAndEstadoPrestamo(Long idVehiculo, EstadoPrestamo estado);
}
