package co.edu.uis.smartride.controlador;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import co.edu.uis.smartride.dto.LecturaEtiquetaDTO;
import co.edu.uis.smartride.servicio.LecturaEtiquetaServicio;

@RestController
@RequestMapping("/api/lecturas")
public class LecturaControlador {

    private final LecturaEtiquetaServicio lecturaServicio;

    public LecturaControlador(LecturaEtiquetaServicio lecturaServicio) {
        this.lecturaServicio = lecturaServicio;
    }

    @GetMapping("/{uid}")
    public LecturaEtiquetaDTO leer(@PathVariable String uid) {
        return lecturaServicio.leer(uid);
    }
}
