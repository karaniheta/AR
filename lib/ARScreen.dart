import 'dart:io';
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
  late ARAnchorManager arAnchorManager;

  final String modelUrl = 'https://my-fastapi-models.vercel.app/models/calciumnew';
  String? _localModelPath;
  bool _isModelPlaced = false;

  @override
  void initState() {
    super.initState();
    _cacheModel().then((path) {
      debugPrint("[LOG] Model cached path: $path");
      setState(() {
        _localModelPath = path;
      });
    }).catchError((e) {
      debugPrint("[ERROR] Caching model failed: $e");
    });
  }

  @override
  void dispose() {
    debugPrint("[LOG] Disposing ARSessionManager");
    arSessionManager.dispose();
    super.dispose();
  }

  Future<String> _cacheModel() async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = "${modelUrl.split('/').last}.glb";
    final filePath = "${dir.path}/$fileName";
    final file = File(filePath);

    if (await file.exists()) {
      debugPrint("[LOG] Model already cached at $filePath");
      return filePath;
    }

    debugPrint("[LOG] Downloading model from $modelUrl to $filePath");
    try {
      await Dio().download(modelUrl, filePath, onReceiveProgress: (received, total) {
        debugPrint("[DOWNLOAD] $received / $total");
      });
      debugPrint("[LOG] Download succeeded");
      return filePath;
    } catch (e) {
      debugPrint("[ERROR] Download failed: $e");
      rethrow;
    }
  }

  void onARViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    debugPrint("[LOG] onARViewCreated called");

    arSessionManager = sessionManager;
    arObjectManager = objectManager;
    arAnchorManager = anchorManager;

    arSessionManager.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      showWorldOrigin: true,
      handleTaps: true,
    );
    debugPrint("[LOG] ARSessionManager initialized");

    arObjectManager.onInitialize();
    debugPrint("[LOG] ARObjectManager initialized");

    if (_localModelPath != null && !_isModelPlaced) {
      debugPrint("[LOG] Placing model from $_localModelPath");
      _placeModel(_localModelPath!);
    } else {
      debugPrint("[LOG] Model path is null or already placed.");
    }
  }

  Future<void> _placeModel(String modelPath) async {
    final node = ARNode(
      type: NodeType.fileSystemAppFolderGLB,
      uri: modelPath,
      scale: Vector3(0.5, 0.5, 0.5),
      position: Vector3(0.0, 0.0, -1.0),
      rotation: Vector4(1.0, 0.0, 0.0, 0.0),
      name: "CachedModel",
    );

    debugPrint("[LOG] Creating ARNode with uri = $modelPath");

    try {
      await arObjectManager.addNode(node);  // No return value
      debugPrint("✅ Model placed successfully.");
      setState(() {
        _isModelPlaced = true;
      });
    } catch (e) {
      debugPrint("❌ Failed to place model: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Model Viewer'),
        backgroundColor: Color.fromARGB(255, 255, 255, 255),
      ),
      body: _localModelPath == null
          ? const Center(child: CircularProgressIndicator())
          : ARView(
              onARViewCreated: onARViewCreated,
            ),
    );
  }
}
