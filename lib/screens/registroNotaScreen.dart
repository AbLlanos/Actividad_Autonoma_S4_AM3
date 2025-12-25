import 'package:flutter/material.dart';
import 'package:actividad_autonoma_am3/main.dart' show supabase;

class registroNotasUsuario extends StatelessWidget {
  const registroNotasUsuario({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registrar nueva nota")),
      body: formularioRegistroNota(context),
    );
  }
}

Widget formularioRegistroNota(BuildContext context) {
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
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "MiGastoNotas",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 0, 0, 0),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Recuerde llenar todos los campos",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  color: Color.fromARGB(255, 46, 46, 46),
                ),
              ),
              const SizedBox(height: 16),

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
                  labelText: "Ingrese un título",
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
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.price_change),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese un precio",
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () =>
                    registrarNuevaNota(id, titulo, descripcion, precio, context),
                child: const Text("Registrar nueva nota"),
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

  // validar precio numérico
  final precioNum = double.tryParse(precio.text.trim());
  if (precioNum == null) {
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text("Precio no válido"),
        content: Text("El precio debe ser un número."),
      ),
    );
    return;
  }

  final user = supabase.auth.currentUser;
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

  try {
    //guardar DATOS EN SUPABASE
    // Inserta en tu tabla de notas (ajusta el nombre si usas otro)
    await supabase.from('notas').insert({
      'id': id.text.trim(),
      'user_id': user.id,         
      'titulo': titulo.text.trim(),
      'descripcion': descripcion.text.trim(),
      'precio': precioNum,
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
  } catch (e) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: Text("No se pudo guardar la nota: $e"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
  }
}
