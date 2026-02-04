import 'dart:math';

String generate6digit() {
  final rng = Random();
  final rand = rng.nextInt(900000) + 100000;
  return rand.toString();
}

double generateDoublePrecised(double val, int places) {
  final num mod = pow(10.0, places);
  return ((val * mod).round().toDouble() / mod);
}
