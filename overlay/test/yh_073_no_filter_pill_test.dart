import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Thư viện mẫu mới không còn nút "Bộ lọc" trùng với biểu tượng lọc trên thanh trên cùng', () {
    final tpl = File('lib/yomihub/library/library_template.dart').readAsStringSync();
    final header = tpl.substring(tpl.indexOf('class YhLibraryTemplateHeader'));
    final build = header.substring(0, header.indexOf('class YhChipTabStyle'));
    expect(build, isNot(contains('YhFilterBar(')));
    expect(build, contains('YhHistoryStrip('));
    final bar = File('lib/modules/library/widgets/library_app_bar.dart').readAsStringSync();
    expect(bar, contains('Icons.filter_list_sharp'));
    expect(bar, contains('showLibrarySettingsSheet('));
  });
}
