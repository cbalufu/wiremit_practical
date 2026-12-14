import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wire/features/identity/capture_document/domain/document.dart';
import 'package:wire/features/identity/capture_document/domain/document_file_check.dart';

import 'fakes.dart';

void main() {
  final jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);
  final pdf = utf8.encode('%PDF-1.7 and the rest');

  test('knows each format by its contents', () {
    expect(documentFormatOf(jpg), DocumentFormat.jpg);
    expect(documentFormatOf(tinyPng), DocumentFormat.png);
    expect(documentFormatOf(pdf), DocumentFormat.pdf);
    for (final file in [jpg, tinyPng, pdf]) {
      expect(checkDocumentFile(file), isNull);
    }
  });

  test('turns down anything else, however it is named', () {
    for (final file in [
      utf8.encode('GIF89a'),
      utf8.encode('just some text'),
      Uint8List(0),
      Uint8List.fromList([0xFF, 0xD8]),
    ]) {
      expect(checkDocumentFile(file), DocumentFileProblem.wrongType);
    }
  });

  test('allows exactly 5 MB and not a byte more', () {
    Uint8List jpgOf(int length) => Uint8List(length)..setAll(0, jpg);

    expect(checkDocumentFile(jpgOf(maxDocumentBytes)), isNull);
    expect(
      checkDocumentFile(jpgOf(maxDocumentBytes + 1)),
      DocumentFileProblem.tooLarge,
    );
  });
}
