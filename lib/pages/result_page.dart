import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ResultPage extends StatelessWidget {
  final Map<String, double> classificationResult;
  final String imagePath;
  const ResultPage({
    super.key,
    required this.classificationResult,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[600],
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          'Result Page',
          style: GoogleFonts.figtree(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Hero(
            tag: imagePath,
            child: Image.file(
              File(imagePath),
              height: 500,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  spacing: 8,
                  children: [
                    Text('Hasil Klasifikasi', style: GoogleFonts.poppins()),
                    Text(
                      classificationResult.entries.first.key,

                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
                Column(
                  spacing: 8,
                  children: [
                    Text('Persentase', style: GoogleFonts.poppins()),
                    Text(
                      '${(classificationResult.entries.first.value * 100).toStringAsFixed(2)}%',

                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
