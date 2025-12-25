import 'package:flutter/material.dart';
import 'package:actividad_autonoma_am3/main.dart' show supabase; // SUPABASE: usar cliente global

class listaNotasScreen extends StatefulWidget {
  const listaNotasScreen({super.key});

  @override
  State<listaNotasScreen> createState() => _listaNotasScreenState();
}

class _listaNotasScreenState extends State<listaNotasScreen> {
  Key _listaKey = UniqueKey();

  void _recargar() {
    setState(() {
      _listaKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lista de notas"),
        actions: [
          IconButton(
            onPressed: _recargar,
            icon: const Icon(Icons.refresh),
            tooltip: "Recargar lista",
          ),
        ],
      ),
      body: listaNotas(context, _listaKey),
    );
  }
}

// SUPABASE: leer notas desde tabla `notas` filtrando por user_id
Future<List<Map<String, dynamic>>> LeerListaNotasUsuario(BuildContext context) async {
  final user = supabase.auth.currentUser;
  if (user == null) {
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text("Error"),
        content: Text("No hay usuario autenticado."),
      ),
    );
    return [];
  }

  try {
    final res = await supabase
        .from('notas')
        .select()
        .eq('user_id', user.id);

    return List<Map<String, dynamic>>.from(res);
  } catch (e) {
    throw Exception('Error al leer notas: $e');
  }
}

Widget listaNotas(BuildContext context, Key key) {
  return Container(
    color: Colors.black,
    child: FutureBuilder<List<Map<String, dynamic>>>(
      key: key,
      future: LeerListaNotasUsuario(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error al cargar notas: ${snapshot.error}",
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              "No hay notas almacenadas para este usuario.",
              style: TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          );
        }

        final data = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 255, 255),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "ID: ${item['id']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color.fromARGB(255, 75, 75, 75),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Título: ${item['titulo']}",
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Descripción: ${item['descripcion']}",
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Precio: ${item['precio']}",
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                  // Botones Editar / Eliminar
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => editarNota(context, item),
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        tooltip: "Editar",
                      ),
                      IconButton(
                        onPressed: () => eliminarNota(context, item['id']),
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: "Eliminar",
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}

// SUPABASE: actualizar fila en tabla `notas`
Future<void> editarNota(BuildContext context, Map nota) async {
  TextEditingController tituloCtrl = TextEditingController(
    text: nota['titulo'],
  );
  TextEditingController descCtrl = TextEditingController(
    text: nota['descripcion'],
  );
  TextEditingController precioCtrl = TextEditingController(
    text: nota['precio'].toString(),
  );

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Editar Nota"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: tituloCtrl,
            decoration: const InputDecoration(labelText: "Título"),
          ),
          TextField(
            controller: descCtrl,
            decoration: const InputDecoration(labelText: "Descripción"),
          ),
          TextField(
            controller: precioCtrl,
            decoration: const InputDecoration(labelText: "Precio"),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancelar"),
        ),
        TextButton(
          onPressed: () async {
            try {
              final precioNum = double.tryParse(precioCtrl.text.trim());

              await supabase
                  .from('notas')
                  .update({
                    'titulo': tituloCtrl.text.trim(),
                    'descripcion': descCtrl.text.trim(),
                    'precio': precioNum ?? nota['precio'],
                  })
                  .eq('id', nota['id']); // SUPABASE: filtro por id

              Navigator.pop(context);

              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Éxito"),
                  content: const Text("Nota actualizada correctamente"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );

              // SUPABASE: forzar recarga de la lista
              final state =
                  context.findAncestorStateOfType<_listaNotasScreenState>();
              state?._recargar();
            } catch (e) {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Error"),
                  content: Text("No se pudo actualizar la nota: $e"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );
            }
          },
          child: const Text("Guardar"),
        ),
      ],
    ),
  );
}

// SUPABASE: borrar fila de tabla `notas`
Future<void> eliminarNota(BuildContext context, dynamic id) async {
  try {
    await supabase.from('notas').delete().eq('id', id);

    final state = context.findAncestorStateOfType<_listaNotasScreenState>();
    state?._recargar();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Éxito"),
        content: const Text("Nota eliminada correctamente"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  } catch (e) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: Text("No se pudo eliminar la nota: $e"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}
