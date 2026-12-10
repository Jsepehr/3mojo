import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:threemojo_app/features/chat/domain/chat_text_filter.dart';

void main() {
  group('ChatTextFilter', () {
    test('lets normal messages through, in every language', () {
      for (final text in [
        'Hi! Want a coffee?',
        'Ciao, ci vediamo al bar?',
        'Hallo, ich bin vorne am Eingang',
        'Hola, estoy en la barra',
        'Salut, je suis près de la porte',
        'مرحبا، أنا عند الباب',
        'Call me on 112 if you get lost',
        'The Scunthorpe classic, a class assessment',
        'Sono al secondo piano, vicino alla puntata di Bologna',
      ]) {
        expect(ChatTextFilter.isObjectionable(text), isFalse, reason: text);
      }
    });

    test('blocks listed terms in the six languages', () {
      for (final text in [
        'you are a bitch',
        'sei una puttana',
        'du Hurensohn',
        'eres una zorra',
        'espèce de connard',
        'يا شرموطة',
        'go kill yourself',
        'ti uccido',
        'ich töte dich',
        'je vais te tuer',
        'te voy a matar',
        'send nudes',
      ]) {
        expect(ChatTextFilter.isObjectionable(text), isTrue, reason: text);
      }
    });

    test('sees through accents, symbols, repeated letters and separators', () {
      for (final text in [
        'f0ck you',
        'FUUUCK',
        'f.u.c.k',
        'f u c k',
        'p*ttana',
        'put@na',
        'ENCULÉ',
      ]) {
        expect(ChatTextFilter.isObjectionable(text), isTrue, reason: text);
      }
    });

    test('catches regional variants, glued words and short forms', () {
      for (final text in [
        'Ciao buttana',
        'Figlio di troiabuttano',
        'Fuc',
        'fuckyou',
        'unfuckingbelievable',
        'andiamo a puttane',
      ]) {
        expect(ChatTextFilter.isObjectionable(text), isTrue, reason: text);
      }
    });

    test('does not block innocent words that contain a blocked root', () {
      for (final text in [
        'Mi chiamo Stefano Troiano',
        'Spaghetti alla puttanesca?',
        'Scunthorpe',
      ]) {
        expect(ChatTextFilter.isObjectionable(text), isFalse, reason: text);
      }
    });

    test('matches whole words only', () {
      expect(
        ChatTextFilter.isObjectionable('therapist at the grape stand'),
        isFalse,
      );
      expect(ChatTextFilter.isObjectionable('computer'), isFalse);
    });

    test('is the same code as the server filter (same list, same rules)', () {
      String body(String path) {
        final text = File(path).readAsStringSync();
        return text.substring(text.indexOf('\nclass ChatTextFilter {'));
      }

      expect(
        body('lib/features/chat/domain/chat_text_filter.dart'),
        body('server/lib/src/chat_text_filter.dart'),
        reason:
            'Il filtro dell\'app e quello del server devono restare '
            'identici da "class ChatTextFilter" in poi.',
      );
    });

    test('is fast: a 1000-character message is checked in a few '
        'milliseconds at most', () {
      final text = 'ciao come stai oggi, vediamo al bar? ' * 27;
      final watch = Stopwatch()..start();
      for (var i = 0; i < 1000; i++) {
        ChatTextFilter.isObjectionable(text);
      }
      watch.stop();
      final perMessageMicros = watch.elapsedMicroseconds / 1000;
      // ignore: avoid_print
      print('filtro: ${perMessageMicros.toStringAsFixed(0)} µs per messaggio');
      expect(perMessageMicros, lessThan(5000));
    });
  });
}
