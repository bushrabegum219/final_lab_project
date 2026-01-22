import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/supabase_client.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  Uint8List? _imageBytes;
  String? _fileName;
  String? _uploadedUrl;
  final supabase = SupabaseService.client;

  
  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        _imageBytes = await image.readAsBytes();
        _fileName = image.name;
        setState(() {});
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking image: $e")),
      );
    }
  }

  
  Future<void> uploadImage() async {
    if (_imageBytes == null || _fileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No image selected")),
      );
      return;
    }

    try {
      final path =
          'uploads/${DateTime.now().millisecondsSinceEpoch}_$_fileName';

      
      await supabase.storage.from('images').uploadBinary(path, _imageBytes!);

      
      final publicUrl =
    supabase.storage.from('images').getPublicUrl(path);

_uploadedUrl = publicUrl;


      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image uploaded successfully!")),
      );
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error uploading image: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Product Image")),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _imageBytes != null
                  ? Column(
                      children: [
                        Text(_fileName ?? ""),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 150,
                          child: Image.memory(_imageBytes!),
                        ),
                      ],
                    )
                  : const Text("No image selected"),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: pickImage,
                child: const Text("Pick Image"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: uploadImage,
                child: const Text("Upload Image"),
              ),
              const SizedBox(height: 20),
              if (_uploadedUrl != null)
                Column(
                  children: [
                    const Text("Uploaded URL:"),
                    const SizedBox(height: 5),
                    SelectableText(
                      _uploadedUrl!,
                      style: const TextStyle(color: Colors.blue),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
