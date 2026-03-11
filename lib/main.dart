import 'package:flutter/material.dart';
void main() {
  runApp(MiAppAcademica());
}
class MiAppAcademica extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF800000),
      ),
      home: const PantallaPrincipalContenedora(),
    );
  }
}

// -DATOS- Variables
class Materia {//definicion de la clase materia
  String nombre;//tipo String/cadena de texto
  String docente;//tipo String/cadena de texto
  double? notaLectura;//tipo double
  double? notaLab;//tipo double
  double? notaParcial;//tipo double
  double notaFinal;//tipo double
  Color colorEtiqueta;//Color especial para manejar colores

  Materia({                     //constructor de mi clase
    required this.nombre,      //estos datos son obligatorios por eso required
    required this.docente,
    this.notaLectura,
    this.notaLab,
    this.notaParcial,
    this.notaFinal = 0.0,       //se inicia en cero
    required this.colorEtiqueta,
  });
}

class NotaRapida {
  String titulo;
  String contenido;
  DateTime fecha;
  NotaRapida({required this.titulo, required this.contenido, required this.fecha});
}

// --- CONTENEDOR PRINCIPAL ---
class PantallaPrincipalContenedora extends StatefulWidget {
  const PantallaPrincipalContenedora({super.key});

  @override
  State<PantallaPrincipalContenedora> createState() => _PantallaPrincipalContenedoraState();
}

class _PantallaPrincipalContenedoraState extends State<PantallaPrincipalContenedora> {
  int _indiceSeleccionado = 0;
  List<Materia> misMaterias = [];
  List<NotaRapida> misNotas = [];

  // NUEVAS VARIABLES DE USUARIO
  String nombreUsuario = "Estudiante";
  String carreraEstudio = "Carrera no definida";

  void actualizarPerfil(String nuevoNombre, String nuevaCarrera) {
    setState(() {
      nombreUsuario = nuevoNombre;
      carreraEstudio = nuevaCarrera;
    });
  }

  void agregarNuevaMateria(Materia nueva) {
    setState(() => misMaterias.add(nueva));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Materia registrada con éxito"), backgroundColor: Colors.green),
    );
  }

  void actualizarNotasMateria(String nombre, double? n1, double? n2, double? n3, double total) {
    setState(() {
      int index = misMaterias.indexWhere((m) => m.nombre == nombre);
      if (index != -1) {
        misMaterias[index].notaLectura = n1;
        misMaterias[index].notaLab = n2;
        misMaterias[index].notaParcial = n3;
        misMaterias[index].notaFinal = total;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("💾 Notas de $nombre guardadas"), backgroundColor: const Color(0xFF800000)),
    );
  }

  void agregarNotaRapida(String t, String c) {
    setState(() => misNotas.add(NotaRapida(titulo: t, contenido: c, fecha: DateTime.now())));
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pantallas = [
      PantallaInicio(
        listaMaterias: misMaterias,
        nombre: nombreUsuario,
        carrera: carreraEstudio,
        onEditarPerfil: actualizarPerfil,
      ),
      PantallaFormularioMateria(onGuardar: agregarNuevaMateria),
      PantallaEvaluaciones(listaMaterias: misMaterias, onGuardarNota: actualizarNotasMateria),
      PantallaNotasRapidas(notas: misNotas, onAgregar: agregarNotaRapida, onEliminar: (i) => setState(() => misNotas.removeAt(i))),
    ];

    return Scaffold(
      body: _pantallas[_indiceSeleccionado],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceSeleccionado,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF800000),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _indiceSeleccionado = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Registrar'),
          BottomNavigationBarItem(icon: Icon(Icons.calculate_outlined), label: 'Calcular'),
          BottomNavigationBarItem(icon: Icon(Icons.note_alt_outlined), label: 'Notas Rápidas'),
        ],
      ),
    );
  }
}

// --- PANTALLA 1: INICIO (CON PERFIL EDITABLE) ---
class PantallaInicio extends StatelessWidget {
  final List<Materia> listaMaterias;
  final String nombre;
  final String carrera;
  final Function(String, String) onEditarPerfil;

  const PantallaInicio({
    super.key,
    required this.listaMaterias,
    required this.nombre,
    required this.carrera,
    required this.onEditarPerfil,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mi Perfil Académico", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF800000),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => _mostrarDialogoPerfil(context),
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
            decoration: const BoxDecoration(
              color: Color(0xFF800000),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Color(0xFF800000)),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(nombre, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(carrera, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: listaMaterias.isEmpty
                ? const Center(child: Text("No hay materias registradas", style: TextStyle(color: Colors.grey)))
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: listaMaterias.length,
              itemBuilder: (context, index) {
                final mat = listaMaterias[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ExpansionTile(
                    leading: CircleAvatar(backgroundColor: mat.colorEtiqueta, radius: 10),
                    title: Text(mat.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Prof. ${mat.docente}"),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: mat.notaFinal >= 8 ? Colors.green : (mat.notaFinal >= 6 ? Colors.orange : Colors.red),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(mat.notaFinal.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _itemNota("Lectura (20%)", mat.notaLectura),
                            _itemNota("Lab (20%)", mat.notaLab),
                            _itemNota("Parcial (60%)", mat.notaParcial),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoPerfil(BuildContext context) {
    final nCtrl = TextEditingController(text: nombre);
    final cCtrl = TextEditingController(text: carrera);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Configurar Perfil"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nCtrl, decoration: const InputDecoration(labelText: "Tu Nombre")),
            TextField(controller: cCtrl, decoration: const InputDecoration(labelText: "Carrera")),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              onEditarPerfil(nCtrl.text, cCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text("Guardar"),
          )
        ],
      ),
    );
  }

  Widget _itemNota(String t, double? v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(t), Text(v?.toStringAsFixed(1) ?? "Pendiente", style: const TextStyle(fontWeight: FontWeight.bold))]),
  );
}

// --- PANTALLA 2: FORMULARIO (Sin cambios) ---
class PantallaFormularioMateria extends StatefulWidget {
  final Function(Materia) onGuardar;
  const PantallaFormularioMateria({super.key, required this.onGuardar});
  @override
  State<PantallaFormularioMateria> createState() => _PantallaFormularioMateriaState();
}

class _PantallaFormularioMateriaState extends State<PantallaFormularioMateria> {
  final _n = TextEditingController();
  final _d = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registrar Materia")),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(children: [
          TextField(controller: _n, decoration: const InputDecoration(labelText: "Nombre Materia", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: _d, decoration: const InputDecoration(labelText: "Docente", border: OutlineInputBorder())),
          const SizedBox(height: 25),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800000), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
            onPressed: () {
              if (_n.text.isNotEmpty) {
                widget.onGuardar(Materia(nombre: _n.text.toUpperCase(), docente: _d.text, colorEtiqueta: Colors.primaries[_n.text.length % Colors.primaries.length]));
                _n.clear(); _d.clear();
              }
            },
            child: const Text("GUARDAR"),
          )
        ]),
      ),
    );
  }
}

// --- PANTALLA 3: EVALUACIONES (CON COLORES Y MENSAJES) ---
class PantallaEvaluaciones extends StatefulWidget {
  final List<Materia> listaMaterias;
  final Function(String, double?, double?, double?, double) onGuardarNota;
  const PantallaEvaluaciones({super.key, required this.listaMaterias, required this.onGuardarNota});
  @override
  State<PantallaEvaluaciones> createState() => _PantallaEvaluacionesState();
}

class _PantallaEvaluacionesState extends State<PantallaEvaluaciones> {
  final _c1 = TextEditingController();
  final _c2 = TextEditingController();
  final _c3 = TextEditingController();
  Materia? _seleccion;
  double _resultado = 0.0;
  bool _calculado = false;

  void _cargar(String n) {
    final m = widget.listaMaterias.firstWhere((mat) => mat.nombre == n);
    setState(() {
      _seleccion = m;
      _c1.text = m.notaLectura?.toString() ?? "";
      _c2.text = m.notaLab?.toString() ?? "";
      _c3.text = m.notaParcial?.toString() ?? "";
      _calculado = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Color colorActual = _resultado >= 8 ? Colors.green : (_resultado >= 6 ? Colors.orange : Colors.red);
    String mensajeMotivador = _resultado >= 8 ? "¡Vas muy bien!" : (_resultado >= 6 ? "Necesitas mejorar" : "Reprobaste la materia");

    return Scaffold(
      appBar: AppBar(title: const Text("Cálculo de Notas")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Materia a evaluar", prefixIcon: Icon(Icons.list)),
              items: widget.listaMaterias.map((e) => DropdownMenuItem(value: e.nombre, child: Text(e.nombre))).toList(),
              onChanged: (v) => _cargar(v!),
            ),
            const SizedBox(height: 20),
            TextField(controller: _c1, decoration: const InputDecoration(labelText: "Cotrol de Lectura (20%)", border: OutlineInputBorder()), keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            TextField(controller: _c2, decoration: const InputDecoration(labelText: "Laboratorio (20%)", border: OutlineInputBorder()), keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            TextField(controller: _c3, decoration: const InputDecoration(labelText: "Parcial (60%)", border: OutlineInputBorder()), keyboardType: TextInputType.number),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800000), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
              onPressed: _seleccion == null ? null : () {
                setState(() {
                  _resultado = (double.tryParse(_c1.text) ?? 0) * 0.2 + (double.tryParse(_c2.text) ?? 0) * 0.2 + (double.tryParse(_c3.text) ?? 0) * 0.6;
                  _calculado = true;
                });
              },
              child: const Text("CALCULAR NOTA FINAL"),
            ),
            if (_calculado) ...[
              const SizedBox(height: 20),
              Card(
                color: colorActual.withOpacity(0.1),
                shape: RoundedRectangleBorder(side: BorderSide(color: colorActual), borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text("Nota Final: ${_resultado.toStringAsFixed(2)}", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: colorActual)),
                      Text(mensajeMotivador, style: TextStyle(fontSize: 18, color: colorActual, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 15),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: const Text("¿DESEAS GUARDAR EL CÁLCULO?"),
                        onPressed: () => widget.onGuardarNota(_seleccion!.nombre, double.tryParse(_c1.text), double.tryParse(_c2.text), double.tryParse(_c3.text), _resultado),
                      )
                    ],
                  ),
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA 4: NOTAS RÁPIDAS (Sin cambios) ---
class PantallaNotasRapidas extends StatelessWidget {
  final List<NotaRapida> notas;
  final Function(String, String) onAgregar;
  final Function(int) onEliminar;
  const PantallaNotasRapidas({super.key, required this.notas, required this.onAgregar, required this.onEliminar});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notas Rápidas")),
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
        itemCount: notas.length,
        itemBuilder: (context, i) => Card(
          color: Colors.amber[100],
          child: Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text(notas[i].titulo, style: const TextStyle(fontWeight: FontWeight.bold))), IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => onEliminar(i))]),
            Text(notas[i].contenido, style: const TextStyle(fontSize: 12), maxLines: 4),
          ])),
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _show(context), child: const Icon(Icons.add)),
    );
  }

  void _show(BuildContext context) {
    final t = TextEditingController(); final c = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text("Nueva Nota"), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: t, decoration: const InputDecoration(labelText: "Título")), TextField(controller: c, decoration: const InputDecoration(labelText: "Contenido"))]), actions: [ElevatedButton(onPressed: () { onAgregar(t.text, c.text); Navigator.pop(ctx); }, child: const Text("Añadir"))]));
  }
}