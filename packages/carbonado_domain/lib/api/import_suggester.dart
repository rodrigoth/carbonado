import 'dart:math';

import 'package:carbonado_domain/dto/import_suggestion.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/util/payee_text.dart';

// ---------------------------------------------------------------------------
// Suggestions from similar past transactions
// ---------------------------------------------------------------------------

class ImportSuggester {
  static const double similarityMinDefault = 0.60;
  static const double agreementMinDefault = 0.70;
  static const int neighbourCount = 5;

  final double similarityMin;
  final double agreementMin;
  final _PayeeIndex _moneyIn;
  final _PayeeIndex _moneyOut;

  ImportSuggester(
    List<Transaction> history, {
    this.similarityMin = similarityMinDefault,
    this.agreementMin = agreementMinDefault,
  }) : _moneyIn = _PayeeIndex(history.where((transaction) => transaction.amountCents > 0)),
      _moneyOut = _PayeeIndex(history.where((transaction) => transaction.amountCents < 0));

  ImportSuggestion? suggest(StagedTransaction row) {
    final text = PayeeText.of(payee: row.payee, notes: row.notes);
    if (text.isEmpty) return null;

    final index = row.amountCents > 0 ? _moneyIn : _moneyOut;
    return _vote(index.closest(text, neighbourCount, similarityMin));
  }

  ImportSuggestion? _vote(List<_Neighbour> neighbours) {
    if (neighbours.isEmpty) return null;

    final votes = <ImportSuggestion, double>{};
    var total = 0.0;
    for (final neighbour in neighbours) {
      final transaction = neighbour.transaction;
      final suggestion = ImportSuggestion(
        categoryId: transaction.categoryId,
        transferAccountId: transaction.transferAccountId,
      );
      votes[suggestion] = (votes[suggestion] ?? 0) + neighbour.similarity;
      total += neighbour.similarity;
    }
    final winner = votes.entries.reduce((best, entry) => entry.value > best.value ? entry : best);
    return winner.value / total >= agreementMin ? winner.key : null;
  }
}

// ---------------------------------------------------------------------------
// Past transactions by cleaned description
// ---------------------------------------------------------------------------

class _PayeeIndex {
  final Map<String, List<Transaction>> _byText = {};
  final Map<String, Set<String>> _textsByWord = {};
  late final Map<String, double> _lengths = {for (final text in _byText.keys) text: _length(PayeeText.words(text))};

  _PayeeIndex(Iterable<Transaction> history) {
    for (final transaction in history) {
      final text = PayeeText.of(payee: transaction.payee, notes: transaction.notes);
      if (text.isEmpty) continue;

      _byText.putIfAbsent(text, () => []).add(transaction);
      for (final word in PayeeText.words(text)) {
        _textsByWord.putIfAbsent(word, () => {}).add(text);
      }
    }
  }

  List<_Neighbour> closest(String text, int count, double similarityMin) {
    final same = _byText[text];
    final neighbours = same == null
        ? _similar(text, similarityMin)
        : [for (final transaction in same) _Neighbour(transaction: transaction, similarity: 1)];
    return (neighbours..sort(_compare)).take(count).toList();
  }

  List<_Neighbour> _similar(String text, double similarityMin) {
    final words = PayeeText.words(text);
    final products = <String, double>{};
    for (final word in words) {
      final square = _square(word);
      for (final candidate in _textsByWord[word] ?? const <String>{}) {
        products[candidate] = (products[candidate] ?? 0) + square;
      }
    }
    final length = _length(words);
    final neighbours = <_Neighbour>[];
    for (final MapEntry(key: candidate, value: product) in products.entries) {
      final similarity = product / (length * _lengths[candidate]!);
      if (similarity < similarityMin) continue;

      for (final transaction in _byText[candidate]!) {
        neighbours.add(_Neighbour(transaction: transaction, similarity: similarity));
      }
    }
    return neighbours;
  }

  double _length(Set<String> words) => sqrt(words.fold(0.0, (sum, word) => sum + _square(word)));

  double _square(String word) {
    final rarity = log((_byText.length + 1) / ((_textsByWord[word]?.length ?? 0) + 1)) + 1;
    return rarity * rarity;
  }

  int _compare(_Neighbour a, _Neighbour b) {
    final bySimilarity = b.similarity.compareTo(a.similarity);
    return bySimilarity != 0 ? bySimilarity : b.transaction.dateOccurred.compareTo(a.transaction.dateOccurred);
  }
}

class _Neighbour {
  final Transaction transaction;
  final double similarity;

  const _Neighbour({required this.transaction, required this.similarity});
}
