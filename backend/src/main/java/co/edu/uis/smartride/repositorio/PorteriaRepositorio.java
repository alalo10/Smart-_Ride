package co.edu.uis.smartride.repositorio;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import co.edu.uis.smartride.entidad.Porteria;

public interface PorteriaRepositorio extends JpaRepository<Porteria, Long> {

    List<Porteria> findByActivaTrueOrderByNombre();
}
