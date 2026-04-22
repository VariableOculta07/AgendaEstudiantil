import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert'; 
// IMPORTANTE: Asegúrate de que el archivo se llame así en tu carpeta
import 'package:flutter_application_1/screens/editor_pagina_screen.dart'; 
import 'cerrar_sesion.dart';
import 'frases_motivadoras.dart';

class AgendaPage extends StatefulWidget {
  // AGREGADO: Variable para recibir el nombre del usuario
  final String nombreUsuario;

  // MODIFICADO: Constructor para pedir el nombre obligatoriamente
  const AgendaPage({super.key, required this.nombreUsuario});

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  // --- CONTROL DE VISTA ---
  bool mostrarHorario = false;
  bool _switchFrases = true; 

  // VARIABLE PARA LA FRASE (Se inicializa con un texto base para evitar errores)
  String _fraseMotivadora = "Cargando frase...";

  // --- INICIALIZACIÓN ---
  @override
  void initState() {
    super.initState();
    // Le asignamos la frase aleatoria justo al abrir la pantalla
    _fraseMotivadora = FrasesService.obtenerFraseAleatoria();
  }

  // --- DATOS DEL HORARIO ---
  List<Map<String, String>> horarioClases = [
    {"hora": "07:00 AM - 08:00 AM", "L": "", "M": "", "X": "", "J": "", "V": ""},
    {"hora": "08:00 AM - 09:00 AM", "L": "", "M": "", "X": "", "J": "", "V": ""},
  ];

  // --- DATOS DE TAREAS Y LIBRETAS ---
  List<Map<String, String>> tareas = [
    {
      "titulo": "Chichara para ponzo",
      "fecha": "03 Mar",
      "hora": "12:59 pm",
      "descripcion": "Ejemplo de descripción inicial",
      "prioridad": "Baja",
      "tipo": "Tarea"
    },
  ];

  List<Map<String, String>> tareasRealizadas = [];

  List<Map<String, String>> materias = [
    {"nombre": "ING. DE SOFTWARE", "fecha": "01 Feb"},
    {"nombre": "ADM DE DATOS", "fecha": "05 Feb"},
    {"nombre": "REDES", "fecha": "10 Feb"},
  ];

  // --- LÓGICA PARA VER NOTAS REALIZADAS ---
  void _verNotasRealizadas() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(25),
          decoration: const BoxDecoration(
            color: Color(0xFFFBFBFB),
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)), margin: const EdgeInsets.only(bottom: 20)),
              const Text("HISTORIAL CONCLUIDO", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.2, color: Colors.blueGrey)),
              const SizedBox(height: 15),
              Expanded(
                child: tareasRealizadas.isEmpty 
                ? const Center(child: Text("No hay tareas concluidas todavía.", style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: tareasRealizadas.length,
                    itemBuilder: (context, index) => Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)]),
                      child: ListTile(
                        leading: IconButton(
                          icon: const Icon(Icons.history_rounded, color: Colors.green),
                          onPressed: () {
                            setState(() {
                              tareas.add(tareasRealizadas[index]);
                              tareasRealizadas.removeAt(index);
                            });
                            setModalState(() {});
                          },
                        ),
                        title: Text(tareasRealizadas[index]['titulo']!, style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey, fontSize: 14)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
                          onPressed: () {
                            setState(() => tareasRealizadas.removeAt(index));
                            setModalState(() {});
                          },
                        ),
                      ),
                    ),
                  ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _marcarComoRealizada(int index) {
    setState(() {
      tareasRealizadas.add(tareas[index]);
      tareas.removeAt(index);
    });
  }

  void _abrirAjustes() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: const Color(0xFFFBFBFB),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("CONFIGURACIÓN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                const SizedBox(height: 25),
                _buildOpcionAjustes(icon: Icons.person_rounded, text: "Mi Perfil", trailing: const Icon(Icons.chevron_right_rounded, size: 20)),
                _buildOpcionAjustes(
                  icon: Icons.auto_awesome_rounded, 
                  text: "Frases Motivadoras", 
                  trailing: Switch.adaptive(
                    value: _switchFrases, 
                    activeColor: const Color(0xFF4FC3F7), 
                    onChanged: (v) {
                      setDialogState(() => _switchFrases = v);
                      setState(() {}); // Actualiza la pantalla principal para mostrar/ocultar frase
                    }
                  )
                ),
                _buildOpcionAjustes(
                  icon: Icons.logout_rounded, 
                  text: "Cerrar Sesión", 
                  color: Colors.redAccent, 
                  onTap: () { 
                    AuthService.mostrarAlertaSalida(context); 
                  }, 
                  trailing: const SizedBox()
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOpcionAjustes({required IconData icon, required String text, required Widget trailing, Color color = Colors.black87, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        onTap: onTap, 
        leading: Icon(icon, color: color, size: 22), 
        title: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 14)), 
        trailing: trailing
      ),
    );
  }

  void _verDetalleTarea(Map<String, String> tarea) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tarea['titulo']!.toUpperCase(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF7E57C2))),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.calendar_month_rounded, size: 16, color: Colors.grey),
              Text(" ${tarea['fecha']}   •   ", style: const TextStyle(color: Colors.grey)),
              const Icon(Icons.access_time_rounded, size: 16, color: Colors.grey),
              Text(" ${tarea['hora']}", style: const TextStyle(color: Colors.grey)),
            ]),
            const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider()),
            const Text("DESCRIPCIÓN", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
            const SizedBox(height: 10),
            Text(tarea['descripcion'] ?? "Sin descripción", style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, 
              height: 50, 
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4FC3F7), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), 
                onPressed: () => Navigator.pop(context), 
                child: const Text("CERRAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
              )
            ),
          ],
        ),
      ),
    );
  }

  void _editarMateriaCelda(int fila, String dia) {
    TextEditingController controller = TextEditingController(text: horarioClases[fila][dia] ?? "");
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Asignar Materia"),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: "Nombre de la materia")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4FC3F7), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), 
            onPressed: () { 
              setState(() => horarioClases[fila][dia] = controller.text.toUpperCase()); 
              Navigator.pop(context); 
            }, 
            child: const Text("Guardar", style: TextStyle(color: Colors.white))
          )
        ],
      ),
    );
  }

  Future<void> _seleccionarRangoHora(int index) async {
    TimeOfDay? inicio = await showTimePicker(context: context, initialTime: TimeOfDay.now(), helpText: "INICIO");
    if (inicio != null) {
      TimeOfDay? fin = await showTimePicker(context: context, initialTime: TimeOfDay(hour: inicio.hour + 1, minute: inicio.minute), helpText: "FIN");
      if (fin != null) { 
        setState(() { horarioClases[index]['hora'] = "${inicio.format(context)} - ${fin.format(context)}"; }); 
      }
    }
  }

  void _mostrarFormularioTarea({int? index}) {
    bool esEdicion = index != null;
    TextEditingController tituloController = TextEditingController(text: esEdicion ? tareas[index]['titulo'] : "");
    TextEditingController descController = TextEditingController(text: esEdicion ? tareas[index]['descripcion'] : "");
    String tipoSeleccionado = esEdicion ? tareas[index]['tipo']! : "Tarea";
    String prioridadSeleccionada = esEdicion ? tareas[index]['prioridad']! : "Baja";
    String fechaStr = esEdicion ? tareas[index]['fecha']! : DateFormat('dd MMM').format(DateTime.now());
    String horaStr = esEdicion ? tareas[index]['hora']! : DateFormat.jm().format(DateTime.now());

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent, 
      builder: (context) => StatefulBuilder(builder: (context, setModalState) => Container(
        decoration: const BoxDecoration(color: Color(0xFFF7F8FA), borderRadius: BorderRadius.vertical(top: Radius.circular(35))), 
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20, top: 30, left: 25, right: 25), 
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(esEdicion ? "EDITAR NOTA" : "NUEVA NOTA", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)), 
          const SizedBox(height: 20), 
          TextField(controller: tituloController, decoration: InputDecoration(hintText: "Título", filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))), 
          const SizedBox(height: 15), 
          Row(children: [
            Expanded(child: InkWell(onTap: () async { DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2025), lastDate: DateTime(2030)); if (picked != null) setModalState(() => fechaStr = DateFormat('dd MMM').format(picked)); }, child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Row(children: [const Icon(Icons.calendar_month_rounded, size: 18), const SizedBox(width: 10), Text(fechaStr)])))), 
            const SizedBox(width: 10), 
            Expanded(child: InkWell(onTap: () async { TimeOfDay? picked = await showTimePicker(context: context, initialTime: TimeOfDay.now()); if (picked != null) setModalState(() => horaStr = picked.format(context)); }, child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Row(children: [const Icon(Icons.schedule_rounded, size: 18), const SizedBox(width: 10), Text(horaStr)]))))
          ]), 
          const SizedBox(height: 15), 
          Row(children: [
            Expanded(child: _buildDropdown("Tipo", ["Nota", "Tarea", "Idea"], tipoSeleccionado, (val) => setModalState(() => tipoSeleccionado = val!))), 
            const SizedBox(width: 10), 
            Expanded(child: _buildDropdown("Prioridad", ["Baja", "Media", "Alta"], prioridadSeleccionada, (val) => setModalState(() => prioridadSeleccionada = val!), explicacionPrioridad: true))
          ]), 
          const SizedBox(height: 15), 
          TextField(controller: descController, maxLines: 2, decoration: InputDecoration(hintText: "Descripción...", filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))), 
          const SizedBox(height: 25), 
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))), 
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7E57C2), padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), onPressed: () { 
              if (tituloController.text.isNotEmpty) { 
                setState(() { 
                  Map<String, String> data = {"titulo": tituloController.text, "fecha": fechaStr, "hora": horaStr, "descripcion": descController.text, "prioridad": prioridadSeleccionada, "tipo": tipoSeleccionado}; 
                  if (esEdicion) tareas[index!] = data; else tareas.add(data); 
                }); 
                Navigator.pop(context); 
              } 
            }, child: const Text("GUARDAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))
          ])
        ])
      ))
    );
  }

  void _mostrarFormularioMateria() {
    TextEditingController controller = TextEditingController();
    showModalBottomSheet(
      context: context, builder: (context) => Container(padding: const EdgeInsets.all(30), decoration: const BoxDecoration(color: Color(0xFFF7F8FA), borderRadius: BorderRadius.vertical(top: Radius.circular(35))), child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("NUEVA ASIGNATURA", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 20),
          TextField(controller: controller, decoration: InputDecoration(hintText: "Nombre de materia", filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4FC3F7), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), onPressed: () { if (controller.text.isNotEmpty) { setState(() => materias.add({"nombre": controller.text.toUpperCase(), "fecha": DateFormat('dd MMM').format(DateTime.now())})); Navigator.pop(context); } }, child: const Text("AÑADIR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))
        ]),
      ),
    );
  }

  // --- BUILD PRINCIPAL ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA), 
      body: SafeArea(
        child: Column(
          children: [
            // HEADER PREMIUM
            Container(
              width: double.infinity, padding: const EdgeInsets.fromLTRB(25, 20, 25, 35),
              decoration: const BoxDecoration(
                color: Color(0xFF4FC3F7),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(45)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 8))]
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text("U' KIINIL XOOK", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.5)), 
                  IconButton(icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 26), onPressed: _abrirAjustes)
                ]),
                const SizedBox(height: 15),
                // MODIFICADO: Ahora usa el nombre recibido desde el Login
                Text(
                  "HOLA, ${widget.nombreUsuario.toUpperCase()}", 
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)
                ),
                
                // TEXTO QUE CAMBIA SI LAS FRASES ESTÁN ACTIVADAS
                Text(
                  _switchFrases ? _fraseMotivadora : "Este es tu progreso de hoy", 
                  style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w400)
                ),
              ]),
            ),

            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(children: [
                  const SizedBox(height: 25),
                  Row(children: [
                    _buildStatusChip("PENDIENTES", tareas.length, const Color(0xFF7E57C2), null),
                    const SizedBox(width: 12),
                    _buildStatusChip("REALIZADAS", tareasRealizadas.length, Colors.green, _verNotasRealizadas),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.add_circle_rounded, size: 42, color: Color(0xFF4FC3F7)), onPressed: () => _mostrarFormularioTarea()),
                  ]),
                  const SizedBox(height: 15),
                  Expanded(
                    child: ListView.builder(
                      itemCount: tareas.length, 
                      padding: const EdgeInsets.only(bottom: 20),
                      itemBuilder: (context, index) => _buildItemTareaPremium(entry: tareas[index], index: index)
                    )
                  ),
                ]),
              ),
            ),

            const Divider(thickness: 1, color: Colors.black12, indent: 50, endIndent: 50),

            // NAVEGACIÓN TIPO PASTILLA
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _tabBtn("LIBRETAS", !mostrarHorario, Icons.book_rounded, () => setState(() => mostrarHorario = false)),
                  const SizedBox(width: 5),
                  _tabBtn("HORARIO", mostrarHorario, Icons.calendar_view_week_rounded, () => setState(() => mostrarHorario = true)),
                ]),
              ),
            ),

            Expanded(flex: 2, child: mostrarHorario ? _seccionHorarioTabla() : _seccionLibretas()),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, int count, Color color, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.2))),
        child: Row(children: [
          CircleAvatar(radius: 9, backgroundColor: color, child: Text("$count", style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold))),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.5)),
        ]),
      ),
    );
  }

  Widget _buildItemTareaPremium({required Map<String, String> entry, required int index}) {
    Color cp; switch (entry['prioridad']) { case 'Alta': cp = Colors.redAccent; break; case 'Media': cp = Colors.orangeAccent; break; default: cp = Colors.greenAccent; }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 5))]),
      child: ListTile(
        onTap: () => _verDetalleTarea(entry),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        leading: InkWell(
          onTap: () => _marcarComoRealizada(index),
          child: Container(padding: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.blueAccent.withOpacity(0.3), width: 2)), child: const Icon(Icons.circle, size: 16, color: Colors.transparent)),
        ),
        title: Text(entry['titulo']!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        subtitle: Text("${entry['hora']}  •  ${entry['tipo']}", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.blueGrey)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit_note, color: Colors.blueGrey, size: 22), onPressed: () => _mostrarFormularioTarea(index: index)),
            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22), onPressed: () => setState(() => tareas.removeAt(index))),
            const SizedBox(width: 5),
            Container(width: 5, height: 25, decoration: BoxDecoration(color: cp, borderRadius: BorderRadius.circular(10))),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(String txt, bool active, IconData icon, VoidCallback tap) {
    return InkWell(
      onTap: tap,
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), decoration: BoxDecoration(color: active ? const Color(0xFF4FC3F7) : Colors.transparent, borderRadius: BorderRadius.circular(15)), child: Row(children: [Icon(icon, size: 18, color: active ? Colors.white : Colors.blueGrey), const SizedBox(width: 8), Text(txt, style: TextStyle(color: active ? Colors.white : Colors.blueGrey, fontWeight: FontWeight.w900, fontSize: 12))])),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String selected, Function(String?) onChanged, {bool explicacionPrioridad = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)), const SizedBox(height: 5), DropdownButtonFormField<String>(value: selected, items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(), onChanged: onChanged, decoration: InputDecoration(filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(horizontal: 15), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)))]);
  }

  Widget _seccionHorarioTabla() {
    return Padding(padding: const EdgeInsets.all(20), child: Column(children: [
        Row(children: [_buildCeldaTabla("HORA", color: Colors.grey[100], esHeader: true), _buildCeldaTabla("LUN", color: Colors.grey[100], esHeader: true), _buildCeldaTabla("MAR", color: Colors.grey[100], esHeader: true), _buildCeldaTabla("MIE", color: Colors.grey[100], esHeader: true), _buildCeldaTabla("JUE", color: Colors.grey[100], esHeader: true), _buildCeldaTabla("VIE", color: Colors.grey[100], esHeader: true), const SizedBox(width: 30)]),
        Expanded(child: ListView.builder(itemCount: horarioClases.length, itemBuilder: (context, index) => Row(children: [_buildCeldaTabla(horarioClases[index]['hora']!, onTap: () => _seleccionarRangoHora(index)), _buildCeldaTabla(horarioClases[index]['L']!, onTap: () => _editarMateriaCelda(index, 'L')), _buildCeldaTabla(horarioClases[index]['M']!, onTap: () => _editarMateriaCelda(index, 'M')), _buildCeldaTabla(horarioClases[index]['X']!, onTap: () => _editarMateriaCelda(index, 'X')), _buildCeldaTabla(horarioClases[index]['J']!, onTap: () => _editarMateriaCelda(index, 'J')), _buildCeldaTabla(horarioClases[index]['V']!, onTap: () => _editarMateriaCelda(index, 'V')), IconButton(icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.redAccent), onPressed: () => setState(() => horarioClases.removeAt(index)))]))),
        IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.blueAccent, size: 30), onPressed: () => setState(() => horarioClases.add({"hora": "00:00 - 00:00", "L":"", "M":"", "X":"", "J":"", "V":""})))
    ]));
  }

  Widget _seccionLibretas() {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
        child: Row(children: [
          const Text("MIS ASIGNATURAS", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 1.5, fontSize: 12)),
          const Spacer(),
          // BOTÓN AGREGAR LIBRETA (AHORA IGUAL AL DE NOTAS)
          IconButton(icon: const Icon(Icons.add_circle_rounded, size: 32, color: Color(0xFF4FC3F7)), onPressed: _mostrarFormularioMateria),
        ]),
      ),
      Expanded(child: ListView.builder(itemCount: materias.length, itemBuilder: (context, index) => Container(margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)]), child: ListTile(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => LibretaDetallePage(nombreMateria: materias[index]['nombre']!))), leading: const CircleAvatar(backgroundColor: Color(0xFFE1F5FE), child: Icon(Icons.book_rounded, color: Color(0xFF0288D1), size: 20)), title: Text(materias[index]['nombre']!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)), trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20), onPressed: () => setState(() => materias.removeAt(index))))))),
    ]);
  }

  Widget _buildCeldaTabla(String texto, {Color? color, VoidCallback? onTap, bool esHeader = false}) {
    return Expanded(child: InkWell(onTap: onTap, child: Container(height: 50, decoration: BoxDecoration(color: color ?? Colors.white, border: Border.all(color: Colors.grey.shade200, width: 0.5)), child: Center(child: Text(texto, textAlign: TextAlign.center, style: TextStyle(fontSize: esHeader ? 10 : 8, fontWeight: esHeader ? FontWeight.bold : FontWeight.normal, color: esHeader ? Colors.blue.shade900 : Colors.black87))))));
  }
}

class LibretaDetallePage extends StatefulWidget {
  final String nombreMateria;
  const LibretaDetallePage({super.key, required this.nombreMateria});
  @override State<LibretaDetallePage> createState() => _LibretaDetallePageState();
}

class _LibretaDetallePageState extends State<LibretaDetallePage> {
  List<Map<String, dynamic>> paginas = [];
  void _crearNuevaPagina() {
    TextEditingController controller = TextEditingController();
    showDialog(context: context, builder: (context) => AlertDialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), title: const Text("NUEVA PÁGINA"), content: TextField(controller: controller, autofocus: true), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR")), ElevatedButton(onPressed: () { if (controller.text.isNotEmpty) { setState(() { paginas.add({"titulo": controller.text, "fecha": DateFormat('dd/MM/yyyy').format(DateTime.now()), "contenido": ""}); }); Navigator.pop(context); } }, child: const Text("CREAR"))]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(title: Text(widget.nombreMateria), backgroundColor: const Color(0xFF4FC3F7), elevation: 0, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)))),
      body: paginas.isEmpty ? const Center(child: Text("Sin páginas aún", style: TextStyle(color: Colors.grey))) : ReorderableListView.builder(padding: const EdgeInsets.all(20), itemCount: paginas.length, onReorder: (oldIndex, newIndex) { setState(() { if (newIndex > oldIndex) newIndex -= 1; final item = paginas.removeAt(oldIndex); paginas.insert(newIndex, item); }); }, itemBuilder: (context, index) {
        String vistaPrevia = _obtenerVistaPreviaTexto(paginas[index]['contenido']);
        return Card(key: ValueKey("pag_$index"), margin: const EdgeInsets.only(bottom: 15), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), child: ListTile(leading: const Icon(Icons.description_rounded, color: Colors.orangeAccent), title: Text(paginas[index]['titulo']!, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text("Preview: $vistaPrevia", style: const TextStyle(fontSize: 12)), trailing: const Icon(Icons.drag_indicator_rounded), onTap: () async { final res = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditorPaginaPage(tituloPagina: paginas[index]['titulo']!, contenidoInitial: paginas[index]['contenido'] ?? ""))); if (res != null) setState(() => paginas[index]['contenido'] = res); }));
      }),
      floatingActionButton: FloatingActionButton(onPressed: _crearNuevaPagina, backgroundColor: const Color(0xFF4FC3F7), child: const Icon(Icons.add_rounded)),
    );
  }

  String _obtenerVistaPreviaTexto(String? contenidoJson) {
    if (contenidoJson == null || contenidoJson.isEmpty) return "Sin contenido";
    try {
      final List<dynamic> datos = jsonDecode(contenidoJson);
      var primerTexto = datos.firstWhere((item) => item["tipo"] == "texto", orElse: () => null);
      if (primerTexto != null) {
        String textoCompleto = primerTexto["valor"];
        return textoCompleto.length > 30 ? "${textoCompleto.substring(0, 30)}..." : textoCompleto;
      }
      return "Sola imagen";
    } catch (e) {
      return contenidoJson.length > 30 ? "${contenidoJson.substring(0, 30)}..." : contenidoJson;
    }
  }
}