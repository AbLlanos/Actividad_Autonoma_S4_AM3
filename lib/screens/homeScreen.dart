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
        appBar: AppBar(title: Text("Bienvenido")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Bienvenido"),

        //Funcion para salir
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            tooltip: "Salir",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Sesión cerrada"),
                  content: const Text("La sesión se cerró exitosamente."),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                          (route) => false,
                        );
                      },
                      child: const Text("OK"),
                    ),
                  ],
                ),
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
          padding: EdgeInsets.all(10.0),

          child: Center(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: Text(
                      "MiGastoNotas",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),

                  SizedBox(height: 8),
                  Text("Información personal", style: TextStyle(fontSize: 20)),

                  SizedBox(height: 16),

                  Container(
                    padding: EdgeInsets.all(16),
                    margin: EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nombre
                        Row(
                          children: [
                            Icon(Icons.person, color: Colors.blueGrey),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Nombre: ${datosUsuario!['nombre'] ?? 'Sin nombre'}",
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),

                        // Edad
                        Row(
                          children: [
                            Icon(Icons.cake, color: Colors.blueGrey),
                            SizedBox(width: 8),
                            Text(
                              "Edad: ${datosUsuario!['edad'] ?? 'Sin edad'}",
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),

                        // País
                        Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.blueGrey),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "País: ${datosUsuario!['pais'] ?? 'Sin país'}",
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),

                        // Correo
                        Row(
                          children: [
                            Icon(Icons.email, color: Colors.blueGrey),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Correo: ${datosUsuario!['correo'] ?? 'Sin correo'}",
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 10),
                  Text("Opciones del perfil", style: TextStyle(fontSize: 18)),
                  SizedBox(height: 10),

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
