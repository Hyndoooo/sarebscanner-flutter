import 'package:flutter/material.dart';

class ResultPage extends StatelessWidget {
  final String analysisId;
  const ResultPage({super.key, required this.analysisId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Analisis')),
      body: Center(child: Text('Hasil analisis $analysisId')),
    );
  }
}
