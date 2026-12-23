package co.edu.uis.smartride.controlador;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.MediaType;
import org.springframework.http.MediaTypeFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/fotos")
public class FotoControlador {

    private final Path directorioFotos;

    public FotoControlador(@Value("${smartride.fotos.directorio}") String directorio) {
        this.directorioFotos = Path.of(directorio).toAbsolutePath().normalize();
    }

    @GetMapping
    public ResponseEntity<Resource> obtener(@RequestParam String ruta) throws IOException {
        Path archivo = directorioFotos.resolve(ruta).normalize();

        // Seguridad: la ruta no puede salirse de la carpeta de fotos (por ejemplo con "../")
        if (!archivo.startsWith(directorioFotos) || !Files.isRegularFile(archivo)) {
            return ResponseEntity.notFound().build();
        }

        MediaType tipo = MediaTypeFactory.getMediaType(archivo.getFileName().toString())
                .orElse(MediaType.APPLICATION_OCTET_STREAM);
        return ResponseEntity.ok().contentType(tipo).body(new FileSystemResource(archivo));
    }
}
