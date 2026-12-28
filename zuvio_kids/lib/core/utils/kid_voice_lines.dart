/// Sentences the friend says out loud. They are English because the app's
/// voice is English; text shown on screen lives in the ARB files instead.
/// Layer: Core Utility
abstract final class KidVoiceLines {
  // ── Getting started ───────────────────────────────────────────────────
  static const String welcome =
      'Hello, friend! I am Panda. Tap the big button, and let us play!';
  static const String askName =
      'What is your name? A grown up can help you type it.';
  static const String askClass = 'Which class are you in? Tap one!';
  static const String askFriend = 'Who do you want to play with? Pick a friend!';

  // ── Choosing a lesson ─────────────────────────────────────────────────
  static const String alphabetHub = 'Let us learn letters! Tap a card to start.';
  static const String numbersHub = 'Let us count! Tap a card to start.';
  static const String shapesHub = 'Let us find shapes! Tap a card to start.';
  static const String animalsHub =
      'Let us meet the animals! Tap a card to hear them.';
  static const String cardLocked = 'This one is sleeping. Play the one before it!';

  // ── Listen & Play ─────────────────────────────────────────────────────
  static String foundAnimal(String cheer, String animal) =>
      '$cheer The $animal!';

  static String counted(String cheer, String number) =>
      '$cheer You counted $number!';

  static String repeated(String cheer, String word) => '$cheer $word!';

  /// Tells the child what they tapped, so a wrong answer teaches too.
  static String thatIs(String name) => 'That is $name.';
  static const String countAgain = 'Almost! Let us count again!';

  static String wonSticker(String cheer, String animal) =>
      '$cheer You won the $animal sticker!';

  // ── Adventure Path ────────────────────────────────────────────────────
  static const String adventureMap =
      'Let us go on an adventure! Tap the animal that wiggles!';
  static const String memoryGame = 'Turn over two cards. Find two the same!';

  static String foundPair(String cheer, String animal) =>
      '$cheer You found the $animal pair!';
  static const String adventureAllDone =
      'Wow! You walked the whole path! You are a superstar!';

  // ── Words ─────────────────────────────────────────────────────────────
  static const String foodHub = 'Yum, yum! I am so hungry! Tap a card!';
  static const String worldHub = 'Let us look all around us! Tap a card!';

  static String findWord(String word) => 'Can you find the $word?';

  static String foundWord(String cheer, String word) =>
      '$cheer You found the $word!';

  /// Names what was tapped, so a wrong answer teaches too.
  static String otherWord(String tapped, String word) =>
      'Oh, you tapped the $tapped! Can you find the $word?';

  // ── Stickers ──────────────────────────────────────────────────────────
  static const String stickersIntro = 'Wow! Look at your stickers! Tap one!';
  static const String stickersEmpty =
      'Play listen and play, and you will win stickers!';
  static const String stickerMissing = 'Keep playing to win this sticker!';
}
