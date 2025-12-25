import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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

Future<void> iniciarSesion(correo, password, context) async {
  if (correo.text.isEmpty || password.text.isEmpty) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Error"),
          content: Text("Debe llenar todos los espacios solicitados"),

          actions: [
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text("Cerrar"),
            ),
          ],
        );
      },
    );
    return;
  }

  try {
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: correo.text,
      password: password.text,
    );

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false,
      arguments: credential.user!.uid,
    );
  } on FirebaseAuthException catch (e) {

    print('ERROR CODE = ${e.code}');

    String mensaje = 'Error desconocido';
    switch (e.code) {
      case 'user-not-found':
      case 'auth/user-not-found':
        mensaje = 'No existe cuenta con este correo.';
        break;
      case 'wrong-password':
        mensaje = 'Contraseña incorrecta.';
        break;
      case 'invalid-email':
        mensaje = 'Correo electrónico inválido.';
        break;
      case 'too-many-requests':
        mensaje = 'Demasiados intentos. Intente más tarde.';
        break;
      case 'invalid-credential':
        mensaje = "Credenciales inválidas";
        break;
      default:
        mensaje = e.message ?? 'Error desconocido';
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Error'),
          content: Text(mensaje),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
