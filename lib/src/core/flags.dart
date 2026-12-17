const _flaglessCurrencies = {
  'xaf',
  'xag',
  'xau',
  'xcd',
  'xdr',
  'xof',
  'xpd',
  'xpt',
};

/// Currencies whose code does not start with the issuing country's code.
///
/// The Netherlands Antillean guilder is the currency of Curaçao (and Sint
/// Maarten), not of the Netherlands; the CFP franc is issued for French
/// Polynesia, New Caledonia and Wallis and Futuna, of which French Polynesia
/// is the largest.
const _currencyCountries = {'ang': 'CW', 'xpf': 'PF'};

String? countryFlag(String? country) {
  final upper = country?.toUpperCase() ?? '';

  if (!RegExp(r'^[A-Z]{2}$').hasMatch(upper)) return null;

  return String.fromCharCodes(upper.codeUnits.map((unit) => unit + 0x1F1A5));
}

String? currencyFlag(String code) {
  final lower = code.toLowerCase();

  if (lower.length < 2 || _flaglessCurrencies.contains(lower)) return null;

  return countryFlag(_currencyCountries[lower] ?? lower.substring(0, 2));
}
