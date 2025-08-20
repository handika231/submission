import 'dart:developer';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_solidart/flutter_solidart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:submission_ml/helper/picker_helper.dart';
import 'package:submission_ml/state/classification_state.dart';
import 'package:submission_ml/state/image_state.dart';

import '../helper/image_classification_helper.dart';
import 'camera_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[600],
        centerTitle: true,
        title: Text(
          'Food Tracking',
          style: GoogleFonts.figtree(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: Center(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SignalBuilder(
              builder: (_, __) {
                if (imagePathState.value == null) {
                  return Align(
                    alignment: Alignment.center,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        await showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text(
                                'Pilih Gambar',
                                style: GoogleFonts.figtree(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              content: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  GestureDetector(
                                    onTap: () async {
                                      imagePathState.value = await PickerHelper
                                          .instance
                                          .pickFromCamera();
                                      classificationState.value =
                                          await ImageClassificationHelper
                                              .instance
                                              .inferenceCameraFrame(
                                                imageFile: imagePathState.value,
                                              );

                                      log(
                                        'classification ${classificationState.value}',
                                      );
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    },
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.camera_alt, size: 36),
                                        Text(
                                          'Camera',
                                          style: GoogleFonts.figtree(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      imagePathState.value = await PickerHelper
                                          .instance
                                          .pickFromGallery();

                                      classificationState.value =
                                          await ImageClassificationHelper
                                              .instance
                                              .inferenceCameraFrame(
                                                imageFile: imagePathState.value,
                                              );

                                      log(
                                        'classification ${classificationState.value}',
                                      );
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    },
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.photo, size: 36),
                                        Text(
                                          'Gallery',
                                          style: GoogleFonts.figtree(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: DottedBorder(
                        options: RoundedRectDottedBorderOptions(
                          radius: Radius.circular(12),
                          padding: EdgeInsets.symmetric(
                            horizontal: 60,
                            vertical: 24,
                          ),

                          strokeWidth: 2,

                          dashPattern: [8, 4],
                        ),
                        child: Icon(Icons.camera_alt_outlined, size: 100),
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(left: 24, right: 24, top: 48),
                  child: Column(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Food Image',
                        style: GoogleFonts.figtree(
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          children: [
                            Image.file(
                              File(imagePathState.value!.path),
                              height: 400,
                              fit: BoxFit.cover,
                              width: MediaQuery.sizeOf(context).width,
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: GestureDetector(
                                onTap: () async {
                                  await showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(
                                        'Yakin menghapus gambar ini?',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.figtree(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                          child: Text(
                                            'Batal',
                                            style: GoogleFonts.figtree(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            imagePathState.value = null;
                                            Navigator.of(context).pop();
                                          },
                                          child: Text(
                                            'Hapus',
                                            style: GoogleFonts.figtree(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: Icon(
                                  Icons.delete,
                                  size: 32,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green[400],
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => CameraPage()),
                      );
                    },
                    child: Text(
                      'Custom Camera',
                      style: GoogleFonts.figtree(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
