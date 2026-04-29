import 'package:intl/intl.dart';

class ParsedTransaction {
  final double amount;
  final String description;
  final String categoryName;
  final DateTime date;

  const ParsedTransaction({
    required this.amount,
    required this.description,
    required this.categoryName,
    required this.date,
  });
}

// Keywords grouped by category — order matters (first match wins).
const Map<String, List<String>> _categoryKeywords = {
  'Alimentação': [
    'almoço', 'lanche', 'restaurante', 'ifood', 'janta', 'café',
    'padaria', 'pizza', 'comida', 'burger', 'hamburger', 'sushi',
    'mercado', 'supermercado', 'delivery',
  ],
  'Transporte': [
    'uber', 'gasolina', 'ônibus', 'táxi', 'metrô', '99',
    'combustível', 'estacionamento', 'posto', 'mototáxi',
  ],
  'Saúde': [
    'farmácia', 'médico', 'hospital', 'remédio', 'consulta',
    'dentista', 'academia', 'psicólogo', 'exame', 'plano',
  ],
  'Diversão': [
    'netflix', 'cinema', 'jogo', 'show', 'streaming', 'spotify',
    'bar', 'balada', 'ingresso', 'teatro', 'disney', 'amazon prime',
  ],
};

const String _fallbackCategory = 'Outro';

/// Parses natural language into a [ParsedTransaction].
/// Returns null when no monetary amount is identified.
ParsedTransaction? parseTransaction(String input) {
  // Matches: "22", "22,50", "22.50", "R$ 22", "R$22", "22 reais"
  final amountRegex = RegExp(
    r'r?\$?\s*(\d{1,6}(?:[.,]\d{1,2})?)\s*(?:reais?|brl)?',
    caseSensitive: false,
  );

  final match = amountRegex.firstMatch(input);
  if (match == null) return null;

  final raw = match.group(1)!.replaceAll(',', '.');
  final amount = double.tryParse(raw);
  if (amount == null || amount <= 0) return null;

  final lower = input.toLowerCase();
  String categoryName = _fallbackCategory;
  for (final entry in _categoryKeywords.entries) {
    if (entry.value.any((kw) => lower.contains(kw))) {
      categoryName = entry.key;
      break;
    }
  }

  return ParsedTransaction(
    amount: amount,
    description: input.trim(),
    categoryName: categoryName,
    date: DateTime.now(),
  );
}

/// BRL currency formatter — shared across features.
String formatCurrency(double amount) {
  return NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(amount);
}
