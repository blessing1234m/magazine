import 'package:flutter/material.dart';

import 'model/database_manager.dart';
import 'model/redacteur.dart';

class EditRedacteurScreen extends StatefulWidget {
  final Redacteur redacteur;

  const EditRedacteurScreen({super.key, required this.redacteur});

  @override
  State<EditRedacteurScreen> createState() => _EditRedacteurScreenState();
}

class _EditRedacteurScreenState extends State<EditRedacteurScreen> {
  final DatabaseManager dbManager = DatabaseManager();

  late final TextEditingController nomController;
  late final TextEditingController prenomController;
  late final TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    nomController = TextEditingController(text: widget.redacteur.nom ?? '');
    prenomController = TextEditingController(text: widget.redacteur.prenom ?? '');
    emailController = TextEditingController(text: widget.redacteur.email ?? '');
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final id = widget.redacteur.id;
    if (id == null || id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible: id Firebase manquant.')),
      );
      return;
    }

    final nom = nomController.text.trim();
    final prenom = prenomController.text.trim();
    final email = emailController.text.trim();

    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs.')),
      );
      return;
    }

    final updated = Redacteur(id: id, nom: nom, prenom: prenom, email: email);
    await dbManager.updateRedacteur(updated);

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier redacteur', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 9, 95, 207),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: prenomController,
              decoration: const InputDecoration(labelText: 'Prenom'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
