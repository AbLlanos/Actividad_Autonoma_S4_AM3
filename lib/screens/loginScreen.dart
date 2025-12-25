import 'package:actividad_autonoma_am3/main.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class loginScreen extends StatelessWidget {
  const loginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Iniciar sesión")),
      body: formularioLogin(context),
    );
  }
}

Widget formularioLogin(context) {
  TextEditingController correo = TextEditingController();
  TextEditingController password = TextEditingController();

  return Container(
    decoration: BoxDecoration(
      image: DecorationImage(
        image: NetworkImage(
          "https://us1.discourse-cdn.com/elastic/original/3X/9/0/90df22ab443662d632838fd82f6ea38b2cba025a.png",
        ),
        fit: BoxFit.cover,
      ),
    ),
    child: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 30),
                  Center(
                    child: Text(
                      "MiGastoNotas",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: const Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Iniciar sesión",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, color: Colors.grey[90]),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Debe llenar todos los campos",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: Colors.grey[90]),
                  ),
                  SizedBox(height: 30),
                  //Correo
                  TextField(
                    controller: correo,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(),
                      labelText: "Ingrese un correo electrónico",
                    ),
                  ),
                  SizedBox(height: 20),
                  //Contraseña
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.password),
                      border: OutlineInputBorder(),
                      labelText: "Ingrese su contraseña",
                    ),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () => iniciarSesion(correo, password, context),
                    child: Text("Iniciar sesión"),
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "No tienes una cuenta?",
                          style: TextStyle(color: Colors.white),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, "/registro"),
                          child: const Text(
                            "Registrarse",
                            style: TextStyle(
                              color: Color.fromARGB(255, 37, 15, 1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
Future<void> iniciarSesion(
  TextEditingController correo,
  TextEditingController password,
  BuildContext context,
) async {
  if (correo.text.isEmpty || password.text.isEmpty) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: const Text("Debe llenar todos los espacios solicitados"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
    return;
  }

  try {
    // ✅ Login con Supabase
    final res = await supabase.auth.signInWithPassword(
      email: correo.text.trim(),
      password: password.text,
    ); // [web:125][web:155]

    final user = res.user;
    if (user == null) {
      throw Exception('No se pudo iniciar sesión 1.');
    }

    // ✅ Navegar al Home (puedes pasar user.id como argumento)
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false,
      arguments: user.id,
    );
  } on AuthException catch (e) {
    print('SUPABASE ERROR: ${e.message}');
    // Errores propios de Supabase Auth
    final mensaje = e.message; // típicamente "Invalid login credentials" [web:147][web:146]

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(mensaje),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  } catch (e) {
    // Errores inesperados (red, etc.)
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text('Ocurrió un error al iniciar sesión: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}