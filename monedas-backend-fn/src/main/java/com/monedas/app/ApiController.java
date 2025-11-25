package com.monedas.app;

import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.*;

@RestController
@RequestMapping("/api")
public class ApiController {

    @GetMapping("/usuarios/validar/{usuario}/{clave}")
    public Map<String, String> login(@PathVariable String usuario, @PathVariable String clave) {
        if (usuario.equals("admin") && clave.equals("123")) {
            return Map.of("token", "TOKEN123");
        }
        return Map.of("error", "Credenciales incorrectas");
    }

    @GetMapping("/monedas/listar")
    public List<String> listar() {
        return List.of("USD", "EUR", "COP", "MXN", "CLP", "ARS", "JPY", "GBP", "CHF", "BRL");
    }

    @PostMapping("/monedas/listarporperiodo")
    public List<Map<String, Object>> porPeriodo(@RequestBody Map<String, String> body) {

        String moneda = body.get("moneda");
        LocalDate inicio = LocalDate.parse(body.get("fechaInicio"));
        LocalDate fin = LocalDate.parse(body.get("fechaFin"));

        List<Map<String, Object>> lista = new ArrayList<>();
        Random random = new Random();

        // Valor inicial base por moneda
        double base;
        switch (moneda) {
            case "USD": base = 4000; break;
            case "EUR": base = 4300; break;
            case "COP": base = 1; break;
            case "MXN": base = 230; break;
            case "CLP": base = 5; break;
            case "ARS": base = 12; break;
            case "JPY": base = 28; break;
            case "GBP": base = 4900; break;
            case "CHF": base = 4500; break;
            case "BRL": base = 800; break;
            default: base = 1000;
        }

        // Generar valor para cada día
        LocalDate actual = inicio;
        while (!actual.isAfter(fin)) {

            double variacion = (random.nextDouble() * 100) - 50; // -50 a +50
            double valor = base + variacion;

            Map<String, Object> item = Map.of(
                    "fecha", actual.toString(),
                    "valor", Math.round(valor * 100.0) / 100.0
            );
            lista.add(item);

            actual = actual.plusDays(1);
        }

        return lista;
    }
}
