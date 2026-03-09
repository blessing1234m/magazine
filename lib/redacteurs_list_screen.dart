import 'package:flutter/material.dart';

import 'model/database_manager.dart';
import 'model/redacteur.dart';
import 'edit_redacteur_screen.dart';

class RedacteursListScreen extends StatefulWidget {
  const RedacteursListScreen({super.key});

  @override
  State<RedacteursListScreen> createState() => _RedacteursListScreenState();
}

class _RedacteursListScreenState extends State<RedacteursListScreen> {
  final DatabaseManager dbManager = DatabaseManager();
  final TextEditingController _searchController = TextEditingController();

  List<Redacteur> _allRedacteurs = [];
  List<Redacteur> redacteurs = [];

  Future<void> _loadRedacteurs() async {
    final data = await dbManager.getAllRedacteurs();
    setState(() {
      _allRedacteurs = data;
    });
    _filterRedacteurs();
  }

  void _filterRedacteurs([String? query]) {
    final q = (query ?? _searchController.text).trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        redacteurs = List.from(_allRedacteurs);
      });
      return;
    }

    setState(() {
      redacteurs = _allRedacteurs.where((r) {
        final fullName = '${r.nom ?? ''} ${r.prenom ?? ''}'.toLowerCase();
        final email = (r.email ?? '').toLowerCase();
        return fullName.contains(q) || email.contains(q);
      }).toList();
    });
  }

  void _deleteRedacteur(String id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmation'),
          content: const Text('Supprimer ce redacteur ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await dbManager.deleteRedacteur(id);
                await _loadRedacteurs();
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Redacteur supprime.')),
                );
              },
              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _loadRedacteurs();
    _searchController.addListener(() => _filterRedacteurs());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Liste des redacteurs', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 9, 95, 207),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Recherche',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Affiches: ${redacteurs.length} / ${_allRedacteurs.length}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 9, 95, 207),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: redacteurs.isEmpty
                  ? const Center(child: Text('Aucun redacteur ajoute'))
                  : RefreshIndicator(
                      onRefresh: _loadRedacteurs,
                      child: ListView.builder(
                        itemCount: redacteurs.length,
                        itemBuilder: (context, index) {
                          final redacteur = redacteurs[index];
                          final nom = redacteur.nom ?? '';
                          final prenom = redacteur.prenom ?? '';
                          final initials =
                              '${nom.isNotEmpty ? nom[0].toUpperCase() : '?'}${prenom.isNotEmpty ? prenom[0].toUpperCase() : '?'}';

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 3,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color.fromARGB(255, 9, 95, 207),
                                child: Text(
                                  initials,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text('$nom $prenom'),
                              subtitle: Text(redacteur.email ?? ''),
                              trailing: SizedBox(
                                width: 100,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                EditRedacteurScreen(redacteur: redacteur),
                                          ),
                                        );
                                        if (result == true) {
                                          _loadRedacteurs();
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: redacteur.id == null
                                          ? null
                                          : () => _deleteRedacteur(redacteur.id!),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 9, 95, 207),
        onPressed: () => Navigator.pop(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
