class QueryNormalizer {
  static const Map<String, String> _abbreviations = {
    '아이폰': 'iphone',
    '갤럭시': 'galaxy',
    '맥북': 'macbook',
    '아이패드': 'ipad',
    '에어팟': 'airpods',
    '닌텐도': 'nintendo',
    '플스': 'playstation',
    '엑박': 'xbox',
    '다이슨': 'dyson',
    '삼성': 'samsung',
    '엘지': 'lg',
    '소니': 'sony',
  };

  static String normalize(String query) {
    String result = query.toLowerCase().replaceAll(' ', '');
    _abbreviations.forEach((korean, english) {
      result = result.replaceAll(korean, english);
    });
    return result;
  }
}
