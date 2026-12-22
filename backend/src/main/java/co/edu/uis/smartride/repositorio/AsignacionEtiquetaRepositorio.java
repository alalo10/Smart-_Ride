package co.edu.uis.smartride.repositorio;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import co.edu.uis.smartride.entidad.AsignacionEtiqueta;

public interface AsignacionEtiquetaRepositorio extends JpaRepository<AsignacionEtiqueta, Long>{

	Optional<AsignacionEtiqueta> findByEtiquetaUidAndFechaFinIsNull(String uid);
}
