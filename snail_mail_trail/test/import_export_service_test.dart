import 'package:flutter_test/flutter_test.dart';
import 'package:snail_mail_trail/domain/services/import_export_service_impl.dart';
import 'package:path/path.dart' as p;

void main() {
  test('Test that a typical vCard file with multiple contacts can be read', () async {
    // arrange
    final path = p.join("test", "files", "sample-multiple.vcf");

    // act
    final contacts = await ImportExportService.importVCFFile(path);

    // assert 
    expect(contacts.length, 7);
  });
}