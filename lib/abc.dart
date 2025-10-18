/*import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';
import 'package:ar_flutter_plugin_2/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_2/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_2/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_2/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_2/models/ar_node.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class ARScreen extends StatefulWidget {
  const ARScreen({Key? key}) : super(key: key);

  @override
  State<ARScreen> createState() => _ARScreenState();
}

class _ARScreenState extends State<ARScreen> {
  late ARSessionManager arSessionManager;
  late ARObjectManager arObjectManager;

  // 🦆 USING A KNOWN, HIGHLY OPTIMIZED OPEN-SOURCE GLB MODEL (Duck)
  final String modelUrl = 'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Duck/glTF-Binary/Duck.glb';
  
  Future<String>? _localModelPathFuture;
  final String localFileName = 'Duck.glb'; // Use a specific filename

  @override
  void initState() {
    super.initState();
    _localModelPathFuture = _getAndCacheModel();
  }

  @override
  void dispose() {
    arSessionManager.dispose(); 
    super.dispose();
  }

  // --- Caching and Downloading ---
  Future<String> _getAndCacheModel() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final File modelFile = File("${dir.path}/$localFileName");

      if (await modelFile.exists()) {
        print("Model found in cache: ${modelFile.path}");
        return modelFile.path;
      }

      print("Downloading model from $modelUrl...");
      final dio = Dio();
      await dio.download(modelUrl, modelFile.path);
      print("Download complete. Saved to ${modelFile.path}");
      
      return modelFile.path;
    } catch (e) {
      print("Error caching model: $e");
      // If the download fails, return a string that will trigger the error screen.
      throw Exception("Failed to load or cache AR model: $e");
    }
  }

  // --- AR Session and Object Initialization ---
  void onARViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager, 
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
    String localModelPath,
  ) {
    arSessionManager = sessionManager;
    arObjectManager = objectManager;

    // Session Initialization: Disable features that require tracking (planes/features)
    arSessionManager.onInitialize(
      showFeaturePoints: false,
      showPlanes: false, 
      showWorldOrigin: false,
    );
    
    // Object Manager Initialization
    arObjectManager.onInitialize();

    addModel(localModelPath);
  }

  Future<void> addModel(String modelPath) async {
    // 💡 NOTE: The model is placed 1 meter in front of the camera (0, 0, -1)
    final node = ARNode(
      type: NodeType.fileSystemAppFolderGLB, 
      uri: modelPath, 
      scale: Vector3(0.5, 0.5, 0.5), // Scale it down slightly
      position: Vector3(0.0, 0.0, -1.0),
      name: "DuckModel",
    );
    await arObjectManager.addNode(node);
  }

  // --- Widget Build ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Duck Viewer (Optimized)'),
        // Hex color for white
        backgroundColor: const Color(0xFFFFFFFF), 
      ),
      body: FutureBuilder<String>(
        future: _localModelPathFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  "Error loading AR model: ${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFFF0000)), // Hex color for red
                ),
              ),
            );
          }

          if (snapshot.hasData) {
            final localModelPath = snapshot.data!;
            return ARView(
              onARViewCreated: (ses, obj, anc, loc) {
                onARViewCreated(ses, obj, anc, loc, localModelPath);
              },
              // Disable gestures to prevent LateInitializationError
              
            );
          }

          return const Center(child: Text("Initializing..."));
        },
      ),
    );
  }
}*/