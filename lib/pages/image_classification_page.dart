import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/classifier_service.dart';

class ImageClassificationPage extends StatefulWidget {
  const ImageClassificationPage({super.key});

  @override
  State<ImageClassificationPage> createState() =>
      _ImageClassificationPageState();
}

class _ImageClassificationPageState
    extends State<ImageClassificationPage> {

  final picker = ImagePicker();

  final classifier = ClassifierService();

  File? imageFile;

  Map<String, double>? results;

  @override
  void initState() {
    super.initState();

    classifier.loadModel();
  }

  Future<void> pickImage() async {

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (picked == null) return;

    imageFile = File(picked.path);

    final prediction = await classifier.classify(
      imageFile!,
    );

    setState(() {
      results = prediction;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TFLite Image Classification',
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            ElevatedButton(
              onPressed: pickImage,

              child: const Text(
                'Pilih Gambar',
              ),
            ),

            const SizedBox(height: 20),

            if (imageFile != null)
              Image.file(
                imageFile!,
                height: 250,
              ),

            const SizedBox(height: 20),

            if (results != null)
              ...results!.entries.map(
                (e) => Text(
                  '${e.key} : ${(e.value * 100).toStringAsFixed(2)}%',
                  style: const TextStyle(
                    fontSize: 18,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}