import 'dart:math';

import 'package:zuvio_kids/features/home/domain/entities/silly_surprise.dart';

/// Funny things the Home monsters do. Every monster goes through all of its
/// surprises before it repeats one.
/// Layer: Data
class SillySurpriseData {
  SillySurpriseData({Random? random}) : _random = random ?? Random();

  final Random _random;
  final Map<SillyMonster, List<SillySurprise>> _waiting = {};

  /// The next surprise for [monster].
  SillySurprise next(SillyMonster monster) {
    final waiting = _waiting[monster] ?? <SillySurprise>[];
    if (waiting.isEmpty) {
      waiting.addAll(List.of(allFor(monster))..shuffle(_random));
      _waiting[monster] = waiting;
    }
    return waiting.removeLast();
  }

  static List<SillySurprise> allFor(SillyMonster monster) => switch (monster) {
        SillyMonster.alphabet => _letters,
        SillyMonster.numbers => _numbers,
        SillyMonster.shapes => _shapes,
        SillyMonster.colors => _colors,
        SillyMonster.animals => _animals,
        SillyMonster.puzzles => _riddles,
        SillyMonster.food => _food,
        SillyMonster.world => _world,
      };

  /// Letter, picture, word and joke. "Letter a" is said instead of "A",
  /// because the voice reads a lone capital as "capital A".
  static const List<(String, String, String, String)> _letterJokes = [
    ('A', '🍎', 'apple', 'Crunch, crunch! Oops, I ate it!'),
    ('B', '🍌', 'banana', 'Whoops! I slipped on it!'),
    ('C', '🐱', 'cat', 'Meow! It is tickling me!'),
    ('D', '🐶', 'dog', 'Woof! It licked my nose!'),
    ('E', '🐘', 'elephant', 'Oh no! It sat on my hat!'),
    ('F', '🐟', 'fish', 'Blub, blub, blub!'),
    ('G', '🍇', 'grapes', 'Pop, pop, pop! Yummy!'),
    ('H', '🎩', 'hat', 'Where is my head? Peekaboo!'),
    ('I', '🍦', 'ice cream', 'Brrr! My tummy is cold!'),
    ('J', '👖', 'jeans', 'Hey! I put them on my head!'),
    ('K', '🔑', 'key', 'Jingle, jangle, jingle!'),
    ('L', '🍭', 'lollipop', 'Slurp! My tongue is sticky!'),
    ('M', '🐵', 'monkey', 'Ooh ooh, aah aah! It took my banana!'),
    ('N', '👃', 'nose', 'Ah, ah, ah, choo! Excuse me!'),
    ('O', '🐙', 'octopus', 'Eight arms! Give me eight high fives!'),
    ('P', '🍕', 'pizza', 'Can I eat ten? Please, please, please!'),
    ('Q', '👑', 'queen', 'Bow to me! Just joking!'),
    ('R', '🐰', 'rabbit', 'Hop, hop, hop! Ouch, my toe!'),
    ('S', '🐍', 'snake', 'Sssss! Silly, silly snake!'),
    ('T', '🐯', 'tiger', 'Roar! Did I scare you?'),
    ('U', '☔', 'umbrella', 'Drip, drop! It is raining on my nose!'),
    ('V', '🎻', 'violin', 'Squeak, squeak! Oops, that was loud!'),
    ('W', '🍉', 'watermelon', 'I ate it all! My tummy is so big!'),
    ('Y', '💛', 'yellow', 'Yay! Yippee! Yummy yellow!'),
    ('Z', '⚡', 'zigzag', 'Zoom, zoom, zoom! You cannot catch me!'),
  ];

  static final List<SillySurprise> _letters = List.unmodifiable([
    for (final (letter, emoji, word, joke) in _letterJokes)
      SillySurprise(
        line: 'Letter ${letter.toLowerCase()} is for $word! $joke',
        symbol: letter,
        emoji: emoji,
      ),
    // Hardly any words a small child knows start with x
    const SillySurprise(
      line: 'Letter x is at the end of box! Help! I am stuck in the box!',
      symbol: 'X',
      emoji: '📦',
    ),
  ]);

  static const List<String> _numberWords = [
    'one', 'two', 'three', 'four', 'five', //
    'six', 'seven', 'eight', 'nine', 'ten',
  ];
  static const int _mostHiccups = 5;

  static final List<SillySurprise> _numbers = List.unmodifiable([
    for (var number = 1; number <= _numberWords.length; number++)
      _numberJoke(number),
  ]);

  /// Small numbers are hiccups to count along with, big ones are cookies.
  static SillySurprise _numberJoke(int number) {
    final word = _numberWords[number - 1];
    if (number > _mostHiccups) {
      return SillySurprise(
        line: 'I ate $word cookies! $word! Burp! Oops, excuse me!',
        symbol: '$number',
        emoji: '🍪',
      );
    }
    final hiccups = List.filled(number, 'Hic!').join(' ');
    final noun = number == 1 ? 'hiccup' : 'hiccups';
    return SillySurprise(
      line: '$hiccups That was $word $noun! Hee hee!',
      symbol: '$number',
      emoji: '😆',
    );
  }

  static const List<SillySurprise> _shapes = [
    SillySurprise(
      line: 'I am a circle, like a ball! Roll, roll, roll! I am so dizzy!',
      emoji: '⚽',
    ),
    SillySurprise(
      line: 'I am a triangle, like a pizza slice! Please do not eat me!',
      emoji: '🍕',
    ),
    SillySurprise(
      line: 'I am a square, like a present! Open me! Surprise!',
      emoji: '🎁',
    ),
    SillySurprise(
      line: 'I am a star! Twinkle, twinkle! Look at me shine!',
      emoji: '⭐',
    ),
    SillySurprise(
      line: 'I am a heart! Boom boom, boom boom! Big hug!',
      emoji: '❤️',
    ),
    SillySurprise(
      line: 'I am a rectangle, like a chocolate bar! Oh no, I am melting!',
      emoji: '🍫',
    ),
    SillySurprise(
      line: 'I am an oval, like an egg! Wobble, wobble! Crack!',
      emoji: '🥚',
    ),
  ];

  static const List<SillySurprise> _colors = [
    SillySurprise(
      line: 'I ate a red strawberry! Oh no! Now I am red!',
      emoji: '🍓',
      colorId: 'red',
    ),
    SillySurprise(
      line: 'I licked a yellow lemon! So sour! Now I am yellow!',
      emoji: '🍋',
      colorId: 'yellow',
    ),
    SillySurprise(
      line: 'I kissed a green frog! Ribbit! Now I am green!',
      emoji: '🐸',
      colorId: 'green',
    ),
    SillySurprise(
      line: 'I jumped in the blue sea! Splash! Now I am blue!',
      emoji: '🐳',
      colorId: 'blue',
    ),
    SillySurprise(
      line: 'I sat on an orange! Squish! Now I am orange!',
      emoji: '🍊',
      colorId: 'orange',
    ),
    SillySurprise(
      line: 'I ate purple grapes! Too many! Now I am purple!',
      emoji: '🍇',
      colorId: 'purple',
    ),
    SillySurprise(
      line: 'I hugged a pink pig! Oink! Now I am pink!',
      emoji: '🐷',
      colorId: 'pink',
    ),
  ];

  /// Animals with sounds that are easy to tell apart by ear.
  static const List<String> _animalIds = [
    'cat', 'dog', 'cow', 'hen', 'lion', //
    'elephant', 'monkey', 'horse', 'goat', 'frog',
  ];

  static final List<SillySurprise> _animals = List.unmodifiable([
    for (final id in _animalIds)
      SillySurprise(
        line: 'I am not a monster! I am ${id == 'elephant' ? 'an' : 'a'} $id!',
        animalId: id,
      ),
  ]);

  static const List<SillySurprise> _riddles = [
    SillySurprise(
      line: 'Who am I? I am green. I jump, and I say ribbit!',
      emoji: '🐸',
      answerLine: 'A frog! Ribbit, ribbit!',
    ),
    SillySurprise(
      line: 'What is it? It is yellow, and monkeys love it!',
      emoji: '🍌',
      answerLine: 'A banana! Yum, yum!',
    ),
    SillySurprise(
      line: 'What is it? It is cold and sweet, and it melts on your hand!',
      emoji: '🍦',
      answerLine: 'Ice cream! Lick it fast!',
    ),
    SillySurprise(
      line: 'What is it? It says tick tock, tick tock!',
      emoji: '⏰',
      answerLine: 'A clock! Ring, ring! Wake up!',
    ),
    SillySurprise(
      line: 'What is it? It shines in the sky at night!',
      emoji: '🌙',
      answerLine: 'The moon! Good night, moon!',
    ),
    SillySurprise(
      line: 'What is it? You open it when it rains!',
      emoji: '☔',
      answerLine: 'An umbrella! Splish, splash!',
    ),
    SillySurprise(
      line: 'Who am I? I give you milk, and I say moo!',
      emoji: '🐮',
      answerLine: 'A cow! Moo, moo!',
    ),
    SillySurprise(
      line: 'Who am I? I am very big, and my nose is very, very long!',
      emoji: '🐘',
      answerLine: 'An elephant! Do not step on my toe!',
    ),
  ];

  static const List<SillySurprise> _food = [
    SillySurprise(
      line: 'I am a chef! Today I made shoe soup! Yuck! Just joking!',
      emoji: '🍲',
    ),
    SillySurprise(
      line: 'I ate a hot chilli! Hot, hot, hot! Water, please!',
      emoji: '🌶️',
    ),
    SillySurprise(
      line: 'I put a cake on my head! Do you like my new hat?',
      emoji: '🎂',
    ),
    SillySurprise(
      line: 'Pop, pop, pop! My corn is now popcorn!',
      emoji: '🍿',
    ),
    SillySurprise(
      line: 'I ate noodles! Slurp! One is stuck to my nose!',
      emoji: '🍜',
    ),
    SillySurprise(
      line: 'Eat your carrots! Then you can hop like a rabbit!',
      emoji: '🥕',
    ),
    SillySurprise(
      line: 'My ice cream fell down! Splat! Oh no!',
      emoji: '🍦',
    ),
  ];

  static const List<SillySurprise> _world = [
    SillySurprise(
      line: 'Beep, beep! I am a car! Oops, I forgot my wheels!',
      emoji: '🚗',
    ),
    SillySurprise(
      line: 'Three, two, one, blast off! Hello, moon!',
      emoji: '🚀',
    ),
    SillySurprise(
      line: 'Touch your nose! Honk, honk! Hee hee!',
      emoji: '👃',
    ),
    SillySurprise(
      line: 'Choo, choo! All aboard the silly train!',
      emoji: '🚂',
    ),
    SillySurprise(
      line: 'Give me a high five! Ouch! You are so strong!',
      emoji: '✋',
    ),
    SillySurprise(
      line: 'I put my shoes on my ears! Is that right?',
      emoji: '👟',
    ),
    SillySurprise(
      line: 'Let us fly! Flap, flap, flap! Oh no, I need a plane!',
      emoji: '✈️',
    ),
  ];
}
