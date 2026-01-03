import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/project.dart';
import '../db/db_helper.dart';

class NewProjectScreen extends StatefulWidget {
  Project? project;

  NewProjectScreen({this.project});

  @override
  _NewProjectScreenState createState() => _NewProjectScreenState();
}

class _NewProjectScreenState extends State<NewProjectScreen> {
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _projectNameController = TextEditingController();
  List<Dimension> _projectEntries = [];
  final DBHelper _dbHelper = DBHelper();

  // @override
  // void initState() {
  //   super.initState();
  //   if (widget.project != null) {
  //     _projectNameController.text = widget.project!.name;
  //     _projectEntries.addAll(widget.project!.dimensions);
  //   }
  // }

  @override
  void initState() {
    super.initState();
    _initializeProject();
  }

  @override
  void didUpdateWidget(NewProjectScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project != widget.project) {
      _initializeProject();
    }
  }

  void _initializeProject() {
    if (widget.project != null) {
      _projectNameController.text = widget.project!.name;
      _projectEntries = List.from(widget.project!.dimensions);
    } else {
      _projectNameController.clear();
      _projectEntries.clear();
    }
  }

  void _addEntry(BuildContext context) {
    if (_widthController.text.isEmpty || _heightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Les champs Largeur et Hauteur doivent être remplis'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _projectEntries.add(Dimension(
        width: double.parse(_widthController.text),
        height: double.parse(_heightController.text),
      ));
      _widthController.clear();
      _heightController.clear();
    });
  }

  void _removeEntry(int index) {
    setState(() {
      _projectEntries.removeAt(index);
    });
  }

  double _calculateSum(String key) {
    return _projectEntries.fold(0, (sum, entry) => sum + (key == "width" ? entry.width : entry.height));
  }

  Future<void> _saveProject(BuildContext context) async {
    if (_projectNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le nom du projet doit être renseigné'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final Project project = Project(
      id: widget.project?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _projectNameController.text.trim(),
      dimensions: _projectEntries,
      date: widget.project?.date ?? DateTime.now(),
    );

    if (widget.project == null) {
      await _dbHelper.insertProject(project);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Projet enregistré avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      await _dbHelper.updateProject(project);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Projet mis à jour avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    }

    setState(() {
      _projectEntries.clear();
      _projectNameController.clear();
    });
  }

  void _showSaveProjectDialog(BuildContext context) {
    if (_projectEntries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Au moins une dimension doit être définie'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (BuildContext context) {
        TextEditingController _dialogController = TextEditingController(text: _projectNameController.text);
        return AlertDialog(
          title: const Text('Nom du projet'),
          content: TextField(
            controller: _dialogController,
            decoration: const InputDecoration(
              labelText: 'Nom du projet',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _projectNameController.text = _dialogController.text;
                });
                _saveProject(context).then((_) {
                  Navigator.of(context).pop();
                });
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  String formatNumber(double number) {
    return number % 1 == 0 ? number.toInt().toString() : ((number * 10).truncateToDouble() / 10).toStringAsFixed(1);
  }

  String formatNumberT(double number) {
    double truncated = (number * 100).truncateToDouble() / 100;
    return truncated % 1 == 0
        ? truncated.toInt().toString()
        : truncated.toString();
  }

  double _calculateSumRail() {
    double sum = 0.0;
    for (var entry in _projectEntries) {
        sum += (entry.width-2.2);
    }
    return sum;
  }
  double _calculateSumTraverse() {
    double sum = 0.0;
    for (var entry in _projectEntries) {
        sum += ((entry.width-2.2)/2);
    }
    return sum;
  }
  double _calculateSumDormant() {
    double sum = 0.0;
    for (var entry in _projectEntries) {
        sum += (entry.height);
    }
    return sum;
  }
  double _calculateSumChicane() {
    double sum = 0.0;
    for (var entry in _projectEntries) {
        sum += (entry.height-5.5);
    }
    return sum;
  }
  double _calculateSumSerrure() {
    double sum = 0.0;
    for (var entry in _projectEntries) {
        sum += (entry.height-5.5);
    }
    return sum;
  }

  double _calculateSumCJL() {
    double sum = 0.0;
    for (var entry in _projectEntries) {
        sum += (entry.width+10);
    }
    return sum;
  }

  double _calculateSumCJH() {
    double sum = 0.0;
    for (var entry in _projectEntries) {
        sum += (entry.height+10);
    }
    return sum;
  }
  @override
  Widget build(BuildContext context) {
    double totalRail = (_calculateSumRail() * 2) / 585;
    double totalTraverse = (_calculateSumTraverse() * 4) / 585;
    double totalDormant = (_calculateSumDormant() * 2) / 585;
    double totalChicane = (_calculateSumChicane() * 2) / 585;
    double totalSerrure = (_calculateSumSerrure() * 2) / 585;
    double totalCJL = (_calculateSumCJL() * 2) / 585;
    double totalCJH = (_calculateSumCJH() * 2) / 585;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dimension de la fenêtre',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _widthController,
                      decoration: const InputDecoration(
                        labelText: 'Largeur',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _heightController,
                      decoration: const InputDecoration(
                        labelText: 'Hauteur',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () => _addEntry(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                        ),
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text('Ajouter',
                        style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _projectEntries.isEmpty
                        ? const Center(
                          child: Text(
                              'Aucun élément',
                              style: TextStyle(
                                color: Colors.teal,
                              ),
                            ),
                        )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const <DataColumn>[
                                DataColumn(label: Text('#')),
                                DataColumn(label: Text('L*H')),
                                DataColumn(label: Text('RAIL')),
                                DataColumn(label: Text('TRAVERSE')),
                                DataColumn(label: Text('DORMANT')),
                                DataColumn(label: Text('CHICANE')),
                                DataColumn(label: Text('SERRURE')),
                                DataColumn(label: Text('CJ')),
                                DataColumn(label: Text('SUPP.')),
                              ],
                              rows: List<DataRow>.generate(
                                _projectEntries.length,
                                (index) => DataRow(
                                  cells: <DataCell>[
                                    DataCell(Text((index + 1).toString())),
                                    DataCell(Text('${formatNumber(_projectEntries[index].width)} * ${formatNumber(_projectEntries[index].height)}')),
                                    DataCell(Text(formatNumber(_projectEntries[index].width - 2.2))),
                                    DataCell(Text(formatNumber((_projectEntries[index].width - 2.2) / 2))),
                                    DataCell(Text(formatNumber(_projectEntries[index].height))),
                                    DataCell(Text(formatNumber(_projectEntries[index].height - 5.5))),
                                    DataCell(Text(formatNumber(_projectEntries[index].height - 5.5))),
                                    DataCell(Text('${formatNumber(_projectEntries[index].width + 10)} * ${formatNumber((_projectEntries[index].height + 10))}')),
                                    DataCell(
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _removeEntry(index),
                                      ),
                                    ),
                                  ],
                                ),
                              )..add(
                                  DataRow(
                                    cells: <DataCell>[
                                      const DataCell(Text('')),
                                      const DataCell(Text('Nb. barres', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataCell(Text(formatNumberT(totalRail))),
                                      DataCell(Text(formatNumberT(totalTraverse))),
                                      DataCell(Text(formatNumberT(totalDormant))),
                                      DataCell(Text(formatNumberT(totalChicane))),
                                      DataCell(Text(formatNumberT(totalSerrure))),
                                      DataCell(Text((formatNumberT(totalCJL+totalCJH)))),
                                      const DataCell(Text('')),
                                    ],
                                  ),
                                ),
                            ),
                          ),
                    const SizedBox(height: 20),
                    _projectEntries.isEmpty?const SizedBox(height: 0):Center(
                      child: Column(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _showSaveProjectDialog(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                            ),
                            icon: const Icon(Icons.save, color: Colors.white),
                            label: const Text('Enregistrer',
                            style: TextStyle(color: Colors.white)),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () {
                              
                              setState(() {
                                _projectEntries.clear();
                                _widthController.clear();
                                _heightController.clear();
                                _projectNameController.clear();
                                widget.project = null;
                                
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                            ),
                            icon: const Icon(Icons.refresh, color: Colors.white),
                            label: const Text('Réinitialiser',
                            style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                 
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}