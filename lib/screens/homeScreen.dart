import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class homeScreen extends StatefulWidget {
  const homeScreen({super.key});

  @override
  State<homeScreen> createState() => _homeScreenState();
}

class _homeScreenState extends State<homeScreen> {
  Map<String, dynamic>? datosUsuario;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  void cargarDatos() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final snapshot = await FirebaseDatabase.instance
            .ref("usuarioNotas/${user.uid}")
            .get();

        if (snapshot.exists) {
          setState(() {
            datosUsuario = Map<String, dynamic>.from(snapshot.value as Map);
          });
        } else {
          print("No hay datos en usuarioNotas/${user.uid}");
        }
      } catch (e) {
        print("Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (datosUsuario == null) {
      return Scaffold(
        appBar: AppBar(
          title:  Text("Bienvenido de nuevo"),
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(

      appBar: AppBar(
        title: const Text("Bienvenido de nuevo"),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            tooltip: "Salir",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              "https://i.pinimg.com/736x/c4/3a/88/c43a88ec59858517271aa2b019c8a6e4.jpg",
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Center(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text("Bienvenido", style: TextStyle(fontSize: 20)),
                  Text("Tus datos:", style: TextStyle(fontSize: 15)),
                  Text(
                    "Nombre: ${datosUsuario!['nombre'] ?? 'Sin edad'}",
                    style: TextStyle(fontSize: 18),
                  ),
                  Text(
                    "Edad: ${datosUsuario!['edad'] ?? 'Sin edad'}",
                    style: TextStyle(fontSize: 16),
                  ),
                  Text(
                    "País: ${datosUsuario!['pais'] ?? 'Sin país'}",
                    style: TextStyle(fontSize: 16),
                  ),
                  Text(
                    datosUsuario!['correo'] ?? 'Sin correo',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/registroNotas'),
                      child: Text("Registrar nueva nota"),
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/listaNotasUsuario'),
                      child: Text("Lista de notas del usuario"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

