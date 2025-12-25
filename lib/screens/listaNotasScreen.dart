import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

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
          //BOTON PARA RECARGGAR
          IconButton(
            onPressed: _recargar,
            icon: const Icon(Icons.refresh),
            tooltip: "Recargar lista",
          ),
        ],
      ),
      //KEY PARA RECARGAR
      body: listaNotas(context, _listaKey),
    );
  }
}

Future<List> LeerListaNotasUsuario(context) async {
  List notas = [];

  final user = FirebaseAuth.instance.currentUser;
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

  DatabaseReference starCountRef = FirebaseDatabase.instance.ref(
    "usuarioNotas/${user.uid}/notasUsuario/",
  );
  final snapshot = await starCountRef.get();
  final data = snapshot.value;

  if (data != null) {
    if (data is Map) {
      data.forEach((clave, value) {
        notas.add({
          "id": clave,
          "titulo": value['titulo'],
          "descripcion": value['descripcion'],
          "precio": value['precio'],
        });
      });
    } else if (data is List) {
      for (var i = 0; i < data.length; i++) {
        final value = data[i];
        if (value != null) {
          notas.add({
            "id": i.toString(),
            "titulo": value['titulo'] ?? '',
            "descripcion": value['descripcion'] ?? '',
            "precio": value['precio'] ?? '',
          });
        }
      }
    }
  }
  return notas;
}

Widget listaNotas(BuildContext context, Key key) {
  return Container(
    color: Colors.black,

    child: FutureBuilder(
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

        
        if (!snapshot.hasData) {
          return const Center(
            child: Text(
              "No hay datos disponibles.",
              style: TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          );
        }

        if (snapshot.hasData) {
          List data = snapshot.data!;

          if (data.isEmpty) {
            return const Center(
              child: Text(
                "No hay notas almacenadas para este usuario.",
                style: TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            );
          }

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
                  boxShadow: [
                    BoxShadow(blurRadius: 4, offset: const Offset(0, 2)),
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
                          SizedBox(height: 4),
                          Text(
                            "Título: ${item['titulo']}",
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Descripción: ${item['descripcion']}",
                            style: TextStyle(fontSize: 14),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Precio: ${item['precio']}",
                            style: TextStyle(fontSize: 14),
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
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    ),
  );
}

Future<void> editarNota(context, Map nota) async {
  TextEditingController tituloCtrl = TextEditingController(
    text: nota['titulo'],
  );
  TextEditingController descCtrl = TextEditingController(
    text: nota['descripcion'],
  );
  TextEditingController precioCtrl = TextEditingController(
    text: nota['precio'],
  );

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("Editar Nota"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: tituloCtrl,
            decoration: InputDecoration(labelText: "Título"),
          ),
          TextField(
            controller: descCtrl,
            decoration: InputDecoration(labelText: "Descripción"),
          ),
          TextField(
            controller: precioCtrl,
            decoration: InputDecoration(labelText: "Precio"),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancelar"),
        ),
        TextButton(
          onPressed: () async {
            final user = FirebaseAuth.instance.currentUser;
            if (user != null) {
              await FirebaseDatabase.instance
                  .ref("usuarioNotas/${user.uid}/notasUsuario/${nota['id']}")
                  .update({
                    "titulo": tituloCtrl.text,
                    "descripcion": descCtrl.text,
                    "precio": precioCtrl.text,
                  });

              Navigator.pop(context);

              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text("Éxito"),
                  content: Text("Nota actualizada correctamente"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text("OK"),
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

Future<void> eliminarNota(context, String id) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    await FirebaseDatabase.instance
        .ref("usuarioNotas/${user.uid}/notasUsuario/$id")
        .remove();

    final state = context.findAncestorStateOfType<_listaNotasScreenState>();
    state?._recargar();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Éxito"),
        content: Text("Nota eliminada correctamente"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }
}
