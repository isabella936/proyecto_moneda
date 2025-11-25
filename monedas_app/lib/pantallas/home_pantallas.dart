import 'package:flutter/material.dart';
import '../modelos/moneda.dart';
import '../modelos/cambio.dart';
import '../servicios/api_servicios.dart';
import 'package:intl/intl.dart';

class HomePantallas extends StatefulWidget {
  final String token;
  final ApiServicios api;

  const HomePantallas({super.key, required this.token, required this.api});

  @override
  State<HomePantallas> createState() => _HomePantallasState();
}

class _HomePantallasState extends State<HomePantallas> {
  List<Moneda> monedas = [];
  Moneda? seleccionada;

  DateTime? fechaIni;
  DateTime? fechaFin;

  List<Cambio> cambios = [];
  bool cargando = false;

  @override
  void initState() {
    super.initState();
    cargarMonedas();
  }

  Future<void> cargarMonedas() async {
    try {
      final lista = await widget.api.listarMonedas(widget.token);

      // Si la API devuelve solo strings, conviértelo a Moneda
      monedas = lista.map((e) {
        if (e is Moneda) return e;
        return Moneda(id: 0, codigo: e.toString(), nombre: e.toString());
      }).toList();

      setState(() {
        if (monedas.isNotEmpty) seleccionada = monedas.first;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando monedas: $e')));
    }
  }

  String formatearFecha(DateTime? fecha) {
    if (fecha == null) return 'Sin seleccionar';
    return DateFormat('yyyy-MM-dd').format(fecha);
  }

  Future<void> elegirFechaInicio() async {
    final f = await showDatePicker(
      context: context,
      initialDate: fechaIni ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (f != null) setState(() {
      fechaIni = f;
      cambios = []; // limpia resultados previos
    });
  }

  Future<void> elegirFechaFin() async {
    final f = await showDatePicker(
      context: context,
      initialDate: fechaFin ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (f != null) setState(() {
      fechaFin = f;
      cambios = []; // limpia resultados previos
    });
  }

  Future<void> consultarCambios() async {
    if (seleccionada == null || fechaIni == null || fechaFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa los datos")),
      );
      return;
    }

    setState(() => cargando = true);

    try {
      final lista = await widget.api.listarPorPeriodo(
        widget.token,
        seleccionada!.codigo,
        formatearFecha(fechaIni),
        formatearFecha(fechaFin),
      );

      setState(() => cambios = lista);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error consultando: $e")));
    } finally {
      setState(() => cargando = false); // siempre reactiva el botón
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Consulta de Monedas")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (monedas.isEmpty)
              const CircularProgressIndicator()
            else
              DropdownButton<Moneda>(
                isExpanded: true,
                value: seleccionada,
                items: monedas
                    .map((m) => DropdownMenuItem(
                    value: m, child: Text(m.nombre)))
                    .toList(),
                onChanged: (m) => setState(() => seleccionada = m),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: elegirFechaInicio,
              child: Text("Fecha inicio: ${formatearFecha(fechaIni)}"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: elegirFechaFin,
              child: Text("Fecha fin: ${formatearFecha(fechaFin)}"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: cargando ? null : consultarCambios,
              child: cargando
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Consultar"),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: cambios.isEmpty
                  ? const Center(child: Text("No hay cambios"))
                  : ListView.builder(
                itemCount: cambios.length,
                itemBuilder: (context, index) {
                  final c = cambios[index];
                  return ListTile(
                    title: Text(c.fecha),
                    subtitle: Text(c.valor.toString()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}