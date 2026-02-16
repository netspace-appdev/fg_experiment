class CommonFunction{
  static String capitalizeFirstWord(String input) {
    if (input.trim().isEmpty) return input;

    List<String> words = input.trim().split(' ');
    words[0] = words[0][0].toUpperCase() + words[0].substring(1);
    return words.join(' ');
  }
 static String capitalizeWordsNew(String text) {
    if (text.trim().isEmpty) return text;
    return text
        .split(' ')
        .map((word) => word.isEmpty
        ? ''
        : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }
  static String cleanAndTrim(String input) {
    return input.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}