import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Necesario para detectar la tecla borrar
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';

class EditorPaginaPage extends StatefulWidget {
  final String tituloPagina;
  final String contenidoInitial;

  const EditorPaginaPage({
    super.key,
    required this.tituloPagina,
    required this.contenidoInitial,
  });

  @override
  State<EditorPaginaPage> createState() => _EditorPaginaPageState();
}

class _EditorPaginaPageState extends State<EditorPaginaPage> {
  List<Map<String, dynamic>> bloques = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _cargarContenidoInicial();
  }

  void _cargarContenidoInicial() {
    if (widget.contenidoInitial.isEmpty) {
      _agregarBloqueTexto("");
      return;
    }
    try {
      final List<dynamic> datos = jsonDecode(widget.contenidoInitial);
      for (var item in datos) {
        if (item["tipo"] == "texto") {
          _agregarBloqueTexto(item["valor"]);
        } else if (item["tipo"] == "imagen") {
          bloques.add({"tipo": "imagen", "archivo": File(item["valor"])});
        } else if (item["tipo"] == "tabla") {
          bloques.add({
            "tipo": "tabla",
            "filas": item["filas"],
            "columnas": item["columnas"],
            "datos": List<List<String>>.from(
              (item["datos"] as List).map((f) => List<String>.from(f))
            ),
          });
        }
      }
    } catch (e) {
      _agregarBloqueTexto(widget.contenidoInitial);
    }
  }

  // Modificado para que pueda pedir el foco (teclado) automáticamente
  void _agregarBloqueTexto(String texto, {bool autoFocus = false}) {
    FocusNode focusNode = FocusNode();
    setState(() {
      bloques.add({
        "tipo": "texto",
        "controller": TextEditingController(text: texto),
        "focus": focusNode,
      });
    });

    if (autoFocus) {
      Future.delayed(const Duration(milliseconds: 100), () {
        focusNode.requestFocus();
      });
    }
  }

  void _anadirTabla() {
    setState(() {
      bloques.add({
        "tipo": "tabla",
        "filas": 2,
        "columnas": 2,
        "datos": [["", ""], ["", ""]],
      });
      _agregarBloqueTexto(""); 
    });
  }

  Future<void> _confirmarBorrarTabla(int index) async {
    bool borrar = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("¿Borrar tabla?"),
        content: const Text("Se perderá toda la información de la tabla."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("CANCELAR", style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("BORRAR", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
        ],
      ),
    ) ?? false;
    if (borrar) setState(() => bloques.removeAt(index));
  }

  Future<void> _confirmarBorrarFila(Map<String, dynamic> bloque) async {
    bool borrar = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("¿Eliminar fila?"),
        content: const Text("Se borrarán los datos de la última fila."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("CANCELAR", style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("ELIMINAR", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
        ],
      ),
    ) ?? false;
    if (borrar) setState(() { bloque["datos"].removeLast(); bloque["filas"]--; });
  }

  Future<void> _anadirFoto(ImageSource fuente) async {
    final XFile? imagen = await _picker.pickImage(source: fuente);
    if (imagen != null) {
      setState(() {
        bloques.add({"tipo": "imagen", "archivo": File(imagen.path)});
        _agregarBloqueTexto("");
      });
    }
  }

  String _prepararContenidoParaGuardar() {
    List<Map<String, dynamic>> contenidoExportar = bloques.map((b) {
      if (b["tipo"] == "texto") {
        return {"tipo": "texto", "valor": (b["controller"] as TextEditingController).text};
      } else if (b["tipo"] == "imagen") {
        return {"tipo": "imagen", "valor": (b["archivo"] as File).path};
      } else {
        return {"tipo": "tabla", "filas": b["filas"], "columnas": b["columnas"], "datos": b["datos"]};
      }
    }).toList();
    return jsonEncode(contenidoExportar);
  }

  @override
  Widget build(BuildContext context) {
    const colorCeleste = Color(0xFF4FC3F7);
    const colorBeigeFondo = Color(0xFFF5F1EB);
    final String fechaHoy = DateFormat('dd/MM/yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: colorBeigeFondo,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              color: colorCeleste,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () => Navigator.pop(context, _prepararContenidoParaGuardar()),
                  ),
                  Text("FECHA: $fechaHoy", style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              // GESTURE DETECTOR PARA CLIC EN ÁREA VACÍA
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  // Si el último bloque no es texto o no está vacío, agregamos uno nuevo
                  if (bloques.isEmpty || bloques.last["tipo"] != "texto") {
                    _agregarBloqueTexto("", autoFocus: true);
                  } else {
                    // Si el último ya es texto, solo le damos el foco
                    bloques.last["focus"].requestFocus();
                  }
                },
                child: ReorderableListView(
                  padding: const EdgeInsets.all(20),
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex -= 1;
                      final item = bloques.removeAt(oldIndex);
                      bloques.insert(newIndex, item);
                    });
                  },
                  children: [
                    for (int i = 0; i < bloques.length; i++) _buildBloque(bloques[i], i),
                  ],
                ),
              ),
            ),
            Container(
              height: 60,
              color: colorCeleste,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildToolIcon(Icons.add_photo_alternate_outlined, () => _anadirFoto(ImageSource.gallery)),
                  _buildToolIcon(Icons.camera_alt_outlined, () => _anadirFoto(ImageSource.camera)),
                  _buildToolIcon(Icons.grid_on_outlined, _anadirTabla),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBloque(Map<String, dynamic> bloque, int index) {
    if (bloque["tipo"] == "texto") {
      return RawKeyboardListener(
        key: ValueKey("txt_$index"),
        focusNode: FocusNode(), 
        onKey: (event) {
          if (event is RawKeyDownEvent && 
              event.logicalKey == LogicalKeyboardKey.backspace && 
              bloque["controller"].text.isEmpty && 
              bloques.length > 1) {
            setState(() {
              bloques.removeAt(index);
            });
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          child: TextField(
            controller: bloque["controller"],
            focusNode: bloque["focus"],
            maxLines: null,
            style: const TextStyle(fontSize: 18),
            decoration: const InputDecoration(
              hintText: "Escribe aquí...", 
              border: InputBorder.none
            ),
          ),
        ),
      );
    } else if (bloque["tipo"] == "imagen") {
      return Container(
        key: ValueKey("img_$index"),
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Stack(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(bloque["archivo"])),
            Positioned(
              right: 5, top: 5,
              child: GestureDetector(
                onTap: () => setState(() => bloques.removeAt(index)),
                child: const CircleAvatar(backgroundColor: Colors.red, radius: 15, child: Icon(Icons.close, color: Colors.white, size: 18)),
              ),
            ),
            const Positioned(left: 5, top: 5, child: Icon(Icons.drag_handle, color: Colors.white, size: 30)),
          ],
        ),
      );
    } else {
      return Container(
        key: ValueKey("tab_$index"),
        margin: const EdgeInsets.symmetric(vertical: 15),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
        child: Column(
          children: [
            Table(
              border: TableBorder.all(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(5)),
              children: List.generate(bloque["filas"], (f) {
                return TableRow(
                  children: List.generate(bloque["columnas"], (c) {
                    return Padding(padding: const EdgeInsets.all(5), child: TextFormField(initialValue: bloque["datos"][f][c], onChanged: (val) => bloque["datos"][f][c] = val, decoration: const InputDecoration(border: InputBorder.none, isDense: true), style: const TextStyle(fontSize: 14), maxLines: null));
                  }),
                );
              }),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (bloque["filas"] > 1) IconButton(icon: const Icon(Icons.remove_circle_outline, size: 22, color: Colors.orange), onPressed: () => _confirmarBorrarFila(bloque)),
                IconButton(icon: const Icon(Icons.add_circle_outline, size: 22, color: Colors.green), onPressed: () => setState(() { bloque["datos"].add(List.generate(bloque["columnas"], (_) => "")); bloque["filas"]++; })),
                IconButton(icon: const Icon(Icons.delete_sweep_outlined, size: 22, color: Colors.red), onPressed: () => _confirmarBorrarTabla(index)),
              ],
            )
          ],
        ),
      );
    }
  }

  Widget _buildToolIcon(IconData icon, VoidCallback onTap) {
    return IconButton(icon: Icon(icon, size: 28), onPressed: onTap);
  }
}