package co.edu.uis.smartride.controlador;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import co.edu.uis.smartride.entidad.Porteria;
import co.edu.uis.smartride.repositorio.PorteriaRepositorio;

@RestController
@RequestMapping("/api/porterias")
public class PorteriaControlador {

    private final PorteriaRepositorio porteriaRepositorio;

    public PorteriaControlador(PorteriaRepositorio porteriaRepositorio) {
        this.porteriaRepositorio = porteriaRepositorio;
    }

    @GetMapping
    public List<Porteria> listarActivas() {
        return porteriaRepositorio.findByActivaTrueOrderByNombre();
    }
}