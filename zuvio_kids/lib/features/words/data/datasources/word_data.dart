import 'dart:math';

import 'package:zuvio_kids/features/words/domain/entities/word_item.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';

/// The words of every topic, and the finding game made from them.
///
/// The pictures are emoji that Android 7 already has, so they never show up
/// as empty boxes on old phones.
/// Layer: Data
class WordData {
  WordData({Random? random}) : _random = random ?? Random();

  /// How many pictures to choose from in each round: a little harder each time.
  static const List<int> optionCounts = [2, 2, 3, 3, 4];

  final Random _random;

  static List<WordItem> wordsOf(WordTopic topic) => switch (topic) {
        WordTopic.fruits => _fruits,
        WordTopic.vegetables => _vegetables,
        WordTopic.meals => _meals,
        WordTopic.vehicles => _vehicles,
        WordTopic.body => _body,
        WordTopic.clothes => _clothes,
      };

  /// One question per round, each about a different word.
  List<WordQuestion> createQuestions(WordTopic topic) {
    final words = wordsOf(topic);
    final answers = List.of(words)..shuffle(_random);

    return [
      for (final (round, optionCount) in optionCounts.indexed)
        _createQuestion(words, answers[round], optionCount),
    ];
  }

  WordQuestion _createQuestion(
    List<WordItem> words,
    WordItem answer,
    int optionCount,
  ) {
    final others = [for (final word in words) if (word != answer) word]
      ..shuffle(_random);
    final options = [answer, ...others.take(optionCount - 1)]..shuffle(_random);
    return WordQuestion(
      options: options,
      answerIndex: options.indexOf(answer),
    );
  }

  static const List<WordItem> _fruits = [
    WordItem('apple', '🍎', 'An apple! Crunch, crunch, crunch!'),
    WordItem('banana', '🍌', 'A banana! Peel it, and go bananas!'),
    WordItem('grapes', '🍇', 'Grapes! Pop them in your mouth! Pop, pop!'),
    WordItem('orange', '🍊', 'An orange! Squeeze it! Oops, juice on my nose!'),
    WordItem('strawberry', '🍓', 'A strawberry! It is red, sweet and tiny!'),
    WordItem('watermelon', '🍉', 'A watermelon! So big! Do not eat it all!'),
    WordItem('pineapple', '🍍', 'A pineapple! It has very silly hair!'),
    WordItem('cherries', '🍒', 'Cherries! Look, they are best friends!'),
  ];

  static const List<WordItem> _vegetables = [
    WordItem('carrot', '🥕', 'A carrot! Rabbits say, yum, yum, yum!'),
    WordItem('corn', '🌽', 'Corn! It wants to be popcorn! Pop!'),
    WordItem('tomato', '🍅', 'A tomato! Squish! It is red and juicy!'),
    WordItem('potato', '🥔', 'A potato! It sleeps under the ground! Snore!'),
    WordItem('cucumber', '🥒', 'A cucumber! It is cool, cool, cool!'),
    WordItem('brinjal', '🍆', 'A brinjal! It is purple, with a green hat!'),
    WordItem('chilli', '🌶️', 'A chilli! Hot, hot, hot! Water, please!'),
    WordItem('mushroom', '🍄', 'A mushroom! It looks like an umbrella!'),
  ];

  static const List<WordItem> _meals = [
    WordItem('rice', '🍚', 'Rice! Yummy rice in my tummy!'),
    WordItem('bread', '🍞', 'Bread! It is soft, like a pillow!'),
    WordItem('egg', '🥚', 'An egg! Knock, knock! Who is inside?'),
    WordItem('milk', '🥛', 'Milk! Look, I have a milk moustache!'),
    WordItem('honey', '🍯', 'Honey! Sticky, sticky fingers! Thank you, bees!'),
    WordItem('cake', '🎂', 'A cake! Blow the candles! Whoosh!'),
    WordItem('ice cream', '🍦', 'Ice cream! Brrr! Lick it fast!'),
    WordItem('cookie', '🍪', 'A cookie! Munch, munch! Where did it go?'),
  ];

  static const List<WordItem> _vehicles = [
    WordItem('car', '🚗', 'A car! Beep, beep! Get in!'),
    WordItem('bus', '🚌', 'A bus! Brrm, brrm! All my friends fit in!'),
    WordItem('train', '🚂', 'A train! Choo, choo! Chugga, chugga!'),
    WordItem('plane', '✈️', 'A plane! Zoom! Up, up, in the sky!'),
    WordItem('bicycle', '🚲', 'A bicycle! Ring, ring! Pedal, pedal!'),
    WordItem('boat', '⛵', 'A boat! Splash! Do not wake the fish!'),
    WordItem('rocket', '🚀', 'A rocket! Three, two, one, blast off!'),
    WordItem('tractor', '🚜', 'A tractor! Bumpy, bumpy, bump!'),
  ];

  static const List<WordItem> _body = [
    WordItem('eyes', '👀', 'Eyes! Blink, blink! I can see you!'),
    WordItem('nose', '👃', 'A nose! Ah, ah, choo! Touch your nose!'),
    WordItem('ear', '👂', 'An ear! Wiggle your ears! Can you hear me?'),
    WordItem('mouth', '👄', 'A mouth! Open wide! Say, aah!'),
    WordItem('tongue', '👅', 'A tongue! Stick it out! Bleh! So silly!'),
    WordItem('hand', '✋', 'A hand! Give me a high five!'),
    WordItem('arm', '💪', 'An arm! Wow, you are so strong!'),
    WordItem('feet', '👣', 'Feet! Stomp, stomp, stomp!'),
  ];

  static const List<WordItem> _clothes = [
    WordItem('shirt', '👕', 'A shirt! Where is my head? Peekaboo!'),
    WordItem('jeans', '👖', 'Jeans! One leg, two legs! Hop, hop!'),
    WordItem('dress', '👗', 'A dress! Twirl around and around!'),
    WordItem('shoes', '👟', 'Shoes! Run, run, run! So fast!'),
    WordItem('boots', '👢', 'Boots! Jump in the puddle! Splash!'),
    WordItem('hat', '👒', 'A hat! Oh no, the wind took it! Whoosh!'),
    WordItem('glasses', '👓', 'Glasses! Now I look so clever!'),
    WordItem('school bag', '🎒', 'A school bag! Is my lunch in there?'),
  ];
}
