/* Copyright © 2026 Pedro Costacurta ppsdcostacurta@gmail.com
   03Dec2026 - Created 1.0
   05Dec2026 - blue M ? and ABC
   06Dec2026 - More sets
*/

import 'models.dart';

class ImageSets {
  static const animals = ImageSet(
    name: 'Animals',
    preview1: '🐶🐱🦊',
    preview2: '🐧🐦🦄',    
    images: [
      '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼',
      '🐨', '🐯', '🦁', '🐮', '🐷', '🐸', '🐵', '🐔',
      '🐧', '🐦', '🦄', '🦘', '🦖', '🐢', '🐙', '🐬',
      '🐳', '🦞', '🦜', '🐒', '🐁', '🦈', '🦥', '🐿️'
    ],
  );

  static const food = ImageSet(
    name: 'Food',
    preview1: '🍎🍕🍩',
    preview2: '🍍🥥🍦',    
    images: [
      '🍎', '🍌', '🍕', '🍔', '🍟', '🍩', '🍪', '🎂',
      '🍓', '🍇', '🍉', '🍒', '🍑', '🥝', '🍍', '🥥',
      '🍦', '🥕', '🌽', '🥑', '🍆', '🥔', '🥐', '🧀',
      '🥠', '🥦', '🫐', '🥪', '🌭', '🍭', '🍨', '🧁'
    ],
  );

  static const vehicles = ImageSet(
    name: 'Vehicles',
    preview1: '🚗✈️🚀',
    preview2: '🏍️⛵️🛸',    
    images: [
      '🚗', '🚕', '🚌', '🚎', '🏎️', '🚓', '🚑', '🚒',
      '✈️', '🚀', '🚁', '🚢', '🚂', '🚜', '🚲', '🛵',
      '🏍️', '⛵️', '🛸', '🛶', '🚛', '🚚', '🚙', '🛹',
      '🚂', '🛴', '🛺', '🚤', '🛩️', '🚍', '🚅', '🛼'
    ],
  );

  static const smileys = ImageSet(
    name: 'Smileys',
    preview1: '😀🥳😍',
    preview2: '🫣🤪😘',    
    images: [
      '😀', '😁', '😂', '😴', '🥵', '😅', '😆', '😇',
      '🥶', '😉', '🥸', '😋', '🤠', '😍', '😎', '🫥',
      '🫣', '🤪', '🤯', '😘', '🥳', '🤐', '😖', '😵‍💫',
      '🤡', '🤖', '👽', '👻', '🤢', '🤩', '😭', '😱'
    ],
  );

  static const people = ImageSet(
    name: 'People',
    preview1: '👦🦸‍♀️👱',
    preview2: '🧚👩‍🦰🧜‍♀️',    
    images: [
      '👦', '👧', '🧔‍♂️', '👩', '👮', '👩‍🦰', '👱', '👲',
      '👨‍🦰', '👴', '👵', '👶', '👷', '👸', '👼', '🎅',
      '💂', '🧚', '🧜‍♂️', '🧜‍♀️', '🧑‍🍳', '🕵️', '👩‍🚒', '🦸‍♀️',
      '🧙‍♂️', '🤶', '👩‍🌾', '🥷', '🧑‍🎓', '🧞‍♂️', '👨‍⚖️', '🧝‍♂️'
    ],
  );

  static const objects = ImageSet(
    name: 'Objects',
    preview1: '🔮💎🎨',
    preview2: '🎩🪭📎',    
    images: [
      '🔮', '💎', '🎨', '💻', '💼', '🧸', '👜', '🎒',
      '🕶️', '🔦', '🔎', '📅', '🛒', '🧯', '🔑', '💣',
      '🧦', '💍', '🎩', '🪭', '📎', '📏', '🩴', '🪥',
      '🤿', '👠', '🔋', '📫', '📌', '🩹', '🧲', '📱'
    ],
  );

  static const plants = ImageSet(
    name: 'Plants',
    preview1: '🌱🌻🌼',
    preview2: '🪵💐🪻',    
    images: [
      '🌱', '🌲', '🌳', '🌴', '🌵', '🥀', '🌷', '🌸',
      '🌹', '🌺', '🌻', '🌼', '🪴', '🌾', '🌿', '🍀',
      '🍁', '🍂', '🍃', '🍄', '🪾', '🪵', '💐', '🪻',
      '☘️', '🦋', '🐝', '🕸️', '🐛', '🐞', '🏵️', '🪷'
    ],
  );

  static const weather = ImageSet(
    name: 'Weather',
    preview1: '☀️☁️⛄',
    preview2: '🌍🌔🌞',    
    images: [
      '☀️', '☁️', '⛄', '⛅', '⛈️', '🌌', '⛱️', '💧',
      '❄️', '🌪️', '🌀', '🌁', '🌂', '☔', '🌜', '🌠',
      '🌙', '🌔', '🌈', '🌞', '🌊', '⚡', '🌬️', '🌍',
      '☃️', '☂️', '🌫️', '🪐', '☄️', '🌖', '🌕', '🌦️'
    ],
  );
  
  static const music = ImageSet(
    name: 'Music',
    preview1: '🎵🎶🎼',
    preview2: '🔔🎧🥁',    
    images: [
      '🎵', '🎶', '🎷', '🎸', '🎹', '🎺', '🎻', '🎼',
      '🔊', '🔔', '🎧', '🥁', '🪇', '🎤', '📯', '🪕',
      '🪗', '🪈', '📻', '📣', '🔇', '🔕', '🎙️', '📢',
      '🪉', '🪘', '🔈', '🎚️', '📳', '🧑‍🎤', '👨‍🎤', '👩‍🎤'
    ],
  );

  static const flags = ImageSet(
    name: 'Flags',
    preview1: '🇺🇸🏁🇪🇺',
    preview2: '🇲🇽🏳️🇧🇷',    
    images: [
      '🏁', '🚩', '🏴‍☠️', '🇺🇳', '🏳️', '🇷🇺', '🇺🇦', '🇸🇪',
      '🇺🇸', '🇦🇷', '🇧🇷', '🇯🇵', '🇮🇱', '🇳🇵', '🇰🇷', '🇦🇺',
      '🇱🇧', '🇬🇧', '🇩🇪', '🇮🇹', '🇫🇷', '🇪🇸', '🇪🇺', '🇨🇳',
      '🇨🇦', '🇻🇦', '🇵🇹', '🇲🇽', '🇬🇷', '🇰🇪', '🇳🇴', '🇵🇱'
    ],
  );  
 
  static const symbols = ImageSet(
    name: 'Symbols',
    preview1: '🗨️♻️💭',
    preview2: '⚕️💲🫟',    
    images: [
      '💘', '❤️‍🩹', '💋', '💯', '⛔', '🚸', '🚭', '🚮',
      '✡️', '✝️', '☯️', '♻️', '⚕️', '⚜️', '🕳️', '🫟',
      '💬', '💤', '💌', '❤️‍🔥', '🗨️', '🗯️', '💭', '💦',
      '☢️', '☣️', '🎦', '📶', '🛜', '🚳', '🚯', '💲'
    ],
  );
 
  static const games = ImageSet(
    name: 'Games',
    preview1: '⚽🧩🎯',
    preview2: '🏀⛳🏓',    
    images: [
      '🎃', '🎄', '🎏', '🎁', '🎖️', '⚽', '🏈', '🎭',
      '🪄', '⛳', '🥋', '🎮', '🧩', '🪆', '♟️', '🃏',
      '♠️', '♥️', '♦️', '♣️', '🎲', '🎇', '🏀', '🏐',
      '⚾', '🪩', '🎯', '🥏', '🎈', '🎱', '🏓', '🏮'
    ],
  );
  
  // Original 'Ⓜ︎ⓜ', '🌘', 'MOON', 'moon', ends up being the (blue) Metro sign
  // 'M\u{24C2}\u{FE0E}m\u{24DC}' not honoring FE0E
  static const alphabet = ImageSet(
    name: 'Alphabet',
    preview1: 'CAT🐱cat',
    preview2: '🅐︎ⓐ🍌🅒ⓒ',    
    images: [
      '🅐︎ⓐ', '🍎', 'APPLE', 'apple',
      '🅑︎ⓑ', '🍌', 'BANANA', 'banana',
      '🅒ⓒ', '🐱', 'CAT', 'cat',
      '🅓ⓓ', '🐶', 'DOG', 'dog',
      '🅔ⓔ', '🥚', 'EGG', 'egg',
      '🅕ⓕ', '🐠', 'FISH', 'fish',
      '🅖ⓖ', '🍇', 'GRAPE', 'grape',      
      '🅗ⓗ', '👒', 'HAT', 'hat',
      '🅘ⓘ', '🧊', 'ICE', 'ice',
      '🅙ⓙ', '🧃', 'JUICE', 'juice',
      '🅚ⓚ', '🗝️', 'KEY', 'key',
      '🅛ⓛ', '🦁', 'LION', 'lion',
      '🅜ⓜ', '🌘', 'MOON', 'moon',
      '🅝ⓝ', '👃', 'NOSE', 'nose',
      '🅞︎ⓞ', '🍊', 'ORANGE', 'orange',
      '🅟ⓟ', '🍕', 'PIZZA', 'pizza',
      '🅠ⓠ', '👑', 'QUEEN', 'queen',
      '🅡ⓡ', '🌧️', 'RAIN', 'rain',
      '🅢ⓢ', '⭐', 'STAR', 'star',
      '🅣ⓣ', '🐅', 'TIGER', 'tiger',
      '🅤ⓤ', '🦄', 'UNICORN', 'unicorn',
      '🅥ⓥ', '🎻', 'VIOLIN', 'violin',
      '🅦ⓦ', '🐺', 'WOLF', 'wolf',
      '🅧ⓧ', '🩻', 'X-RAY', 'x-ray',
      '🅨ⓨ', '🪀', 'YO-YO', 'yo-yo',
      '🅩ⓩ', '🦓', 'ZEBRA', 'zebra',
    ],
  );

  static const abc = ImageSet(
    name: 'A B C',
    preview1: '🅐︎ⓐ🍌🅒ⓒ',
    preview2: '🍎🅑︎ⓑ🐱',    
    images: [], // derived at runtime via getAbcImages()
  );

  /// Returns A B C images by taking only [0] and [1] from each group of 4 in Alphabet.
  static List<String> getAbcImages() {
    final full = alphabet.images;
    final List<String> result = [];
    for (int i = 0; i < full.length; i += 4) {
      result.add(full[i]);     // letter pair
      result.add(full[i + 1]); // image
    }
    return result;
  }

  static List<ImageSet> get all => [animals, food, games, flags, objects, vehicles, people, abc, smileys, alphabet, plants, weather, music, symbols];
  
}
  
