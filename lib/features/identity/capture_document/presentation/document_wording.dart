import '../domain/document.dart';
import 'capture_document_state.dart';

extension DocumentTypeWording on DocumentType {
  /// Short, to fit the picker.
  String get label => switch (this) {
    DocumentType.passport => 'Passport',
    DocumentType.nationalId => 'National ID',
    DocumentType.licence => 'Licence',
  };

  /// What is photographed.
  String get subject => switch (this) {
    DocumentType.passport => 'Passport photo page',
    DocumentType.nationalId => 'National ID, front',
    DocumentType.licence => 'Driver\'s licence, front',
  };

  String get framingHint => switch (this) {
    DocumentType.passport =>
      'Fit the photo page inside the frame, with all 4 corners showing',
    DocumentType.nationalId =>
      'Fit the front of your ID inside the frame, with all 4 corners showing',
    DocumentType.licence =>
      'Fit the front of your licence inside the frame, with all 4 corners '
          'showing',
  };
}

extension UploadErrorWording on UploadError {
  String get message => switch (this) {
    UploadError.tooLarge =>
      'That file is over 5 MB. Choose a smaller one, or take a photo.',
    UploadError.wrongType =>
      'We can\'t use that kind of file. Choose a JPG, PNG or PDF.',
    UploadError.unreadable =>
      'We couldn\'t open that file. Try again, or choose another one.',
    UploadError.cornerCutOff =>
      'A corner of the document is cut off. Choose a file that shows all 4.',
  };
}
