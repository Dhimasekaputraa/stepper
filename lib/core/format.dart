/// 10000 -> "10.000" (pemisah ribuan gaya Indonesia).
String formatThousands(int n) => n
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
