import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class registroScreen extends StatelessWidget {
  const registroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Registro de usuarios")),

      body: formularioRegistro(context),
    );
  }
}

Widget formularioRegistro(context) {
  TextEditingController nombre = TextEditingController();
  TextEditingController edad = TextEditingController();
  TextEditingController pais = TextEditingController();
  TextEditingController correo = TextEditingController();
  TextEditingController password = TextEditingController();

  return SingleChildScrollView(
    child: Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(
            "https://img.freepik.com/vector-gratis/fondo-diseno-patrones-organicos-abstractos_1048-20014.jpg?semt=ais_hybrid&w=740&q=80",
          ),
          fit: BoxFit.cover,
        ),
      ),

      child: Container(
        color: Colors.white.withValues(alpha: 0.7),

        child: Padding(
          padding: const EdgeInsets.all(30.0),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Center(
                child: Text(
                  "MiGastoNotas",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              Text(""),

              Center(
                child: Text(
                  "Recuerde llenar todos los campos obligatoriamente",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, color: Colors.grey[80]),
                ),
              ),
              Text(""),

              //Nombre
              TextField(
                controller: nombre,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese su nombre completo",
                ),
              ),

              Text(""),
              //Edad
              TextField(
                controller: edad,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.timer),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese su edad",
                ),
              ),

              Text(""),
              //Pais
              TextField(
                controller: pais,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.location_city_rounded),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese su país de residencia",
                ),
              ),

              Text(""),
              //Correo
              TextField(
                controller: correo,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(),
                  labelText: "Ingrese un correo eléctronico",
                ),
              ),

              Text(""),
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

              Text(""),
              ElevatedButton(
                onPressed: () =>
                    registroFire(nombre, edad, pais, correo, password, context),
                child: Text("Registrarse"),
              ),
              SizedBox(height: 20),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "¿Ya tienes una cuenta?",
                      style: TextStyle(color: Color.fromARGB(255, 54, 54, 54)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, "/login"),
                      child: const Text(
                        "Iniciar sesión",
                        style: TextStyle(color: Color.fromARGB(255, 80, 32, 0)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> registroFire(nombre, edad, pais, correo, password, context) async {
  if (correo.text.isEmpty ||
      password.text.isEmpty ||
      nombre.text.isEmpty ||
      edad.text.isEmpty ||
      pais.text.isEmpty) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Error"),
          content: Text("Debe llenar todos los campos"),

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

  final int? edadNum = int.tryParse(edad.text.trim());
  if (edadNum == null || edadNum < 18) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edad no válida"),
          content: const Text("Debe ser mayor de 18 años para registrarse."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cerrar"),
            ),
          ],
        );
      },
    );
    return;
  }

  try {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
          email: correo.text,
          password: password.text,
        );

    GuardarRegistroDatosUsuario(
      credential.user!.uid,
      nombre.text,
      edad.text,
      pais.text,
      correo.text,
    );

        showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("¡Registro Exitoso!"),
        content: const Text("Tu cuenta ha sido creada correctamente."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushNamed(context, "/login");
            },
            child: const Text("Ir al Login"),
          ),
        ],
      ),
    );

  } on FirebaseAuthException catch (e) {
    String mensaje = 'Error desconocido';
    switch (e.code) {
      case 'weak-password':
        mensaje = 'La contraseña es muy débil. Use al menos 6 caracteres.';
        break;
      case 'email-already-in-use':
        mensaje = 'El correo ya está registrado.';
        break;
      case 'invalid-email':
        mensaje = 'Correo electrónico inválido.';
        break;
      default:
        mensaje = e.message ?? 'Error: ${e.code}';
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Error de Registro'),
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

Future<void> GuardarRegistroDatosUsuario(
  uid,
  nombre,
  edad,
  pais,
  correo,
) async {
  DatabaseReference ref = FirebaseDatabase.instance.ref("usuarioNotas/$uid");

  await ref.set({
    "nombre": nombre,
    "edad": edad,
    "pais": pais,
    "correo": correo,
  });
}
