import 'package:actividad_autonoma_am3/screens/homeScreen.dart';
import 'package:actividad_autonoma_am3/screens/listaNotasScreen.dart';
import 'package:actividad_autonoma_am3/screens/loginScreen.dart';
import 'package:actividad_autonoma_am3/screens/registroNotaScreen.dart';
import 'package:actividad_autonoma_am3/screens/registroScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const appGestionGastos());
}

class appGestionGastos extends StatelessWidget {
  const appGestionGastos({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      routes: {
        '/login': (context) => loginScreen(),
        '/registro': (context) => registroScreen(),
        '/registroNotas': (context) => registroNotasUsuario(),
        '/listaNotasUsuario': (context) => listaNotasScreen(),
        '/home': (context) => homeScreen(),
      },

      home: Cuerpo(),
      
    );
  }
}

class Cuerpo extends StatelessWidget {
  const Cuerpo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Bienvenido")),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQcfaNnuXQHmFukMH2dFbS25zxw5vQ8plEnsw&s",
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
          
              Center(
                child: Text(
                  "MaxNotas",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 30),
              
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage("https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQbUd59LRjId4FdTo8A5lG64HRQX4tAZn7dBA&s"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 50),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: Text("Iniciar sesión"),
                ),
              ),
          
              SizedBox(height: 20),
          
          
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/registro'),
                  child: Text("Registrarse"),
                ),
              ),
              
            ],
          ),
        ),
      ),
    );
  }
}

