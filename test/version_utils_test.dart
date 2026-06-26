import 'package:my_madec/core/utils/version_utils.dart';

void main() {
  assert(VersionUtils.compare('1.0.0', '1.0.0') == 0);
  assert(VersionUtils.isBelow('1.0.0', '1.0.1'));
  assert(VersionUtils.isBelow('1.0.9', '1.1.0'));
  assert(!VersionUtils.isBelow('2.0.0', '1.9.9'));
}
