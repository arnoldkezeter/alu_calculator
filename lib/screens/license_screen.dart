import 'dart:io';
import 'package:filesystem_picker/filesystem_picker.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main_screen.dart';

class LicenseScreen extends StatefulWidget {
  @override
  _LicenseScreenState createState() => _LicenseScreenState();
}

class _LicenseScreenState extends State<LicenseScreen> {
  String? _selectedFilePath;

  Future<void> _pickFile() async {
    if (await _requestStoragePermission()) {
      String? pickedPath = await FilesystemPicker.open(
        allowedExtensions: ['.txt'],
        title: 'Sélectionnez un fichier',
        context: context,
        rootDirectory: Directory('/storage/emulated/0'),
        fsType: FilesystemType.file,
        requestPermission: _requestStoragePermission,
      );

      if (pickedPath != null) {
        setState(() {
          _selectedFilePath = pickedPath;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permission d\'accès au stockage non accordée')),
      );
    }
  }

  // Future<Directory> _getRootDirectory() async {
  //   if (Platform.isAndroid) {
  //     Directory? externalStorageDirectory = await getExternalStorageDirectory();
  //     print(getExternalStorageDirectort)
  //     if (externalStorageDirectory != null) {
  //       return externalStorageDirectory;
  //     } else {
  //       return Directory('/storage/emulated/0/');
  //     }
  //     // final directory = Directory('/storage/emulated/1/');
  //     // if (await directory.exists()) {
  //     //   return directory;
  //     // } else {
  //     //   return Directory('/storage');
  //     // }
  //   } else {
  //     return Directory.systemTemp; // Fallback pour d'autres plateformes
  //   }
  // }
  
  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid && await Permission.storage.isGranted) {
      return true;
    } else {
      if(await Permission.manageExternalStorage.request().isGranted){
        return true;
      }
      final status = await Permission.storage.request();
      return status.isGranted;
    }
  }

  Future<void> _validateLicenseFile() async {
    if (_selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un fichier'),
        ),
      );
      return;
    }

    try {
      final file = File(_selectedFilePath!);
      final lines = await file.readAsLines();

      if (lines.length != 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Le fichier de licence n\'est plus à jour'),
          ),
        );
        return;
      }

      for (var line in lines) {
        if (!RegExp(r'^[01]{20}$').hasMatch(line)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Le fichier de licence n\'est plus à jour'),
            ),
          );
          return;
        }
      }

      if (lines[3][6] == '0') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('activate', true);

        // Mettre à jour le fichier
        final updatedLine = '${lines[3].substring(0, 6)}1${lines[3].substring(7)}';
        lines[3] = updatedLine;
        await file.writeAsString(lines.join('\n'));

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MainScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Le fichier de licence n\'est plus à jour'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la lecture du fichier : $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal,
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'BIENVENUE SUR ALU CALCULATOR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Sélectionnez le fichier de licence',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: 300,
                    child: TextField(
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: _selectedFilePath ?? 'Sélectionnez un fichier',
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      onTap: _pickFile,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _validateLicenseFile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: const Text('Activer'),
                  ),
                ],
              ),
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'By Royal Touch Aluminium',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
