import 'package:flutter/material.dart';

import 'model/database_manager.dart';
import 'model/redacteur.dart';
import 'redacteurs_list_screen.dart';

class RedacteursScreen extends StatefulWidget {
  const RedacteursScreen({super.key});

  @override
  State<RedacteursScreen> createState() => _RedacteursScreenState();
}

class _RedacteursScreenState extends State<RedacteursScreen> {
  final DatabaseManager dbManager = DatabaseManager();
  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  Future<void> _insertRedacteur() async {
    final nom = nomController.text.trim();
    final prenom = prenomController.text.trim();
    final email = emailController.text.trim();

    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs.')),
      );
      return;
    }

    final redacteur = Redacteur.sansId(nom: nom, prenom: prenom, email: email);
    await dbManager.insertRedacteur(redacteur);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Redacteur ajoute avec succes.')),
    );

    nomController.clear();
    prenomController.clear();
    emailController.clear();
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Ajouter un redacteur', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 9, 95, 207),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Nom', hintText: 'Dupont'),
              controller: nomController,
            ),
            const SizedBox(height: 6),
            TextField(
              decoration: const InputDecoration(labelText: 'Prenom', hintText: 'Jean'),
              controller: prenomController,
            ),
            const SizedBox(height: 6),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'exemple@gmail.com',
              ),
              controller: emailController,
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.pink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                color: Colors.white,
                onPressed: _insertRedacteur,
                icon: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add),
                    SizedBox(width: 8),
                    Text(
                      'Ajouter un redacteur',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                color: Colors.white,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RedacteursListScreen(),
                    ),
                  );
                },
                icon: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.list),
                    SizedBox(width: 8),
                    Text(
                      'Voir la liste',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
