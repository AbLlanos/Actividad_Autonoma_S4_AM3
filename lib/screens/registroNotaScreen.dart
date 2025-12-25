import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class registroNotasUsuario extends StatelessWidget {
  const registroNotasUsuario({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Registrar nueva nota")),

      body: formularioRegistroNota( context),
    );
  }
}

Widget formularioRegistroNota( context ) {
  TextEditingController id = TextEditingController();
  TextEditingController titulo = TextEditingController();
  TextEditingController descripcion = TextEditingController();
  TextEditingController precio = TextEditingController();

  return Container(
    decoration: const BoxDecoration(
      image: DecorationImage(
        image: NetworkImage(
          "https://i.pinimg.com/564x/26/ed/a4/26eda4996df9f311127a856cbcd5ac16.jpg",
        ),
        fit: BoxFit.cover,
      ),
    ),
    child: Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(
                child: Text(
                  "MiGastoNotas",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
              ),

              Center(
                child: Text(
                  "Recuerde llenar todos los campos",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, color: const Color.fromARGB(255, 46, 46, 46)),
                ),
              ),
              Text(""),

              TextField(
                controller: id,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.perm_identity),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese un id para la nota",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titulo,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese un titulo",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descripcion,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese una descripción",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: precio,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.price_change),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese un precio",
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => registrarNuevaNota(id, titulo, descripcion, precio, context),
                child: const Text("Registra nueva nota"),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> registrarNuevaNota(
  TextEditingController id,
  TextEditingController titulo,
  TextEditingController descripcion,
  TextEditingController precio,
  BuildContext context,
) async {

  if (id.text.isEmpty ||
      titulo.text.isEmpty ||
      descripcion.text.isEmpty ||
      precio.text.isEmpty) {
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text("Error"),
        content: Text("Debe llenar todos los campos solicitados."),
      ),
    );
    return;
  }

  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text("Error"),
        content: Text("No hay usuario autenticado."),
      ),
    );
    return;
  }

  DatabaseReference ref = FirebaseDatabase.instance.ref(
    "usuarioNotas/${user.uid}/notasUsuario/${id.text}",
  );

  await ref.set({
    "id": id.text,
    "titulo": titulo.text,
    "descripcion": descripcion.text,
    "precio": precio.text,
  });

  Navigator.pushNamed(context, "/home");

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Felicidades"),
        content: const Text("Nota agregada correctamente a esta cuenta"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cerrar"),
          ),
        ],
      );
    },
  );
}

