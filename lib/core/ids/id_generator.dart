import 'package:uuid/uuid.dart';

/// Local UUID generator interface.
abstract interface class IdGenerator {
  String newId();
}

/// Standard UUID v4 generator implementation.
class UuidGenerator implements IdGenerator {
  const UuidGenerator();

  static const _uuid = Uuid();

  @override
  String newId() => _uuid.v4();
}
