import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/project.dart';
import '../db/db_helper.dart';

class ProjectsScreen extends StatefulWidget {
  final Function(Project) onProjectSelected;

  ProjectsScreen({required this.onProjectSelected});

  @override
  _ProjectsScreenState createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final DBHelper _dbHelper = DBHelper();
  List<Project> _projects = [];
  List<Project> _filteredProjects = [];
  TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
    _searchController.addListener(_filterProjects);
  }

  void _loadProjects() async {
    setState(() {
      _isLoading = true;
    });
    List<Project> projects = await _dbHelper.getProjects();
    projects.sort((a, b) => b.date.compareTo(a.date)); // Trier par date décroissante
    setState(() {
      _projects = projects;
      _filteredProjects = projects;
      _isLoading = false;
    });
  }

  void _filterProjects() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProjects = _projects.where((project) {
        return project.name.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _confirmDeleteProject(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmation'),
          content: const Text('Voulez-vous vraiment supprimer ce projet ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                _deleteProject(id);
                Navigator.of(context).pop();
              },
              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _deleteProject(String id) async {
    await _dbHelper.deleteProject(id);
    _loadProjects();
  }

  String _formatDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Liste des projets',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Rechercher un projet',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          _isLoading
              ? const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              : _filteredProjects.isEmpty
                  ? const Expanded(
                      child: Center(
                        child: Text('Aucun projet enregistré'),
                      ),
                    )
                  : Expanded(
                      child: ListView.builder(
                        itemCount: _filteredProjects.length,
                        itemBuilder: (context, index) {
                          final project = _filteredProjects[index];
                          return Card(
                            color: index % 2 == 0 ? Colors.teal[100] : Colors.teal[300],
                            child: ListTile(
                              title: Text(project.name),
                              subtitle: Text(_formatDate(project.date)),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _confirmDeleteProject(context, project.id),
                              ),
                              onTap: () {
                                widget.onProjectSelected(project);
                              },
                            ),
                          );
                        },
                      ),
                    ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
