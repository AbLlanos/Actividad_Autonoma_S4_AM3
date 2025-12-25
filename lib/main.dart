import 'package:actividad_autonoma_am3/screens/homeScreen.dart';
import 'package:actividad_autonoma_am3/screens/listaNotasScreen.dart';
import 'package:actividad_autonoma_am3/screens/loginScreen.dart';
import 'package:actividad_autonoma_am3/screens/registroNotaScreen.dart';
import 'package:actividad_autonoma_am3/screens/registroScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';

// Get a reference your Supabase client
final supabase = Supabase.instance.client;

Future<void> main() async {
  await Supabase.initialize(
    url: 'https://dbuieqmrxxwbtyfahijl.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRidWllcW1yeHh3YnR5ZmFoaWpsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjYzODY5MjQsImV4cCI6MjA4MTk2MjkyNH0.J6-r4u8ma4JF322fI-osU2_eW3TEpm72FpvXpBZiBV8',
  );

  runApp(appGestionGastos());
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

      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              "https://img.freepik.com/vector-gratis/fondo-gradiente-colorido-diseno-moderno_361591-4096.jpg?semt=ais_hybrid&w=740&q=80",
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
                  "MiGastoNotas",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(""),
              
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage("https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTv1PfaMeCcjUkYobd8jlLajkEC0ejkHlv6kw&s"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Text(""),

              Center(
                child: Text(
                  "Se parte de la mejor Aplicación de Gestión de Gastos ",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Color.fromRGBO(12, 12, 12, 1),
                  ),
                ),
              ),
              Text(""),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: Text("Iniciar sesión"),
                ),
              ),
              Text(""),
          
          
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

