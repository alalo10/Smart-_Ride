package co.edu.uis.smartride.repositorio;

import java.util.Collection;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import co.edu.uis.smartride.entidad.Alerta;
import co.edu.uis.smartride.entidad.EstadoAlerta;

public interface AlertaRepositorio extends JpaRepository<Alerta, Long> {

    Optional<Alerta> findFirstByVehiculoIdVehiculoAndEstadoAlertaIn(Long idVehiculo, Collection<EstadoAlerta> estados);
}
