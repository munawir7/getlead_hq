/// One question of the daily report form, as the web defines it in `STEPS`.
///
/// Every answer is optional in the mobile app (like the web); [optional]
/// only mirrors the web's `opt` flag.
class ReportStep {
  /// The key in `report_data` (for a list question, the key of the list).
  final String key;
  final String emoji;
  final String question;
  final ReportStepKind kind;

  /// The answer boxes: one for a single answer, two for a pair, or the
  /// columns of one row for a list.
  final List<ReportInput> inputs;

  /// Placeholder text for a single text answer.
  final String hint;
  final bool optional;

  const ReportStep._(
    this.key,
    this.emoji,
    this.question,
    this.kind,
    this.inputs, {
    this.hint = '',
    this.optional = false,
  });

  /// web `type: 'number'`: one whole number.
  ReportStep.number(String key, String emoji, String question, {bool decimal = false})
    : this._(key, emoji, question, ReportStepKind.single, [
        ReportInput(key, decimal ? ReportInputKind.decimal : ReportInputKind.whole),
      ]);

  /// web `type: 'textarea'`: free text.
  ReportStep.text(
    String key,
    String emoji,
    String question, {
    String hint = '',
    bool optional = false,
  }) : this._(
         key,
         emoji,
         question,
         ReportStepKind.single,
         [ReportInput(key, ReportInputKind.longText)],
         hint: hint,
         optional: optional,
       );

  /// web `type: 'dual'` / `'dual_text'`: two answers saved under their own keys.
  ReportStep.pair(String key, String emoji, String question, ReportInput first, ReportInput second)
    : this._(key, emoji, question, ReportStepKind.pair, [first, second]);

  /// web `type: 'repeatable'`: any number of rows, saved as a list under [key].
  ReportStep.list(String key, String emoji, String question, List<ReportInput> columns)
    : this._(key, emoji, question, ReportStepKind.list, columns);

  /// Every `report_data` key this question fills.
  Iterable<String> get dataKeys =>
      kind == ReportStepKind.list ? [key] : inputs.map((input) => input.key);
}

enum ReportStepKind { single, pair, list }

/// What one answer box accepts.
enum ReportInputKind { whole, decimal, shortText, longText, choice }

class ReportInput {
  final String key;
  final ReportInputKind kind;

  /// Shown above the box in a pair or a list row ("Count", "Amount ₹").
  final String label;

  /// The choices of a [ReportInputKind.choice] box.
  final List<String> options;

  const ReportInput(this.key, this.kind, {this.label = '', this.options = const []});

  bool get isNumber => kind == ReportInputKind.whole || kind == ReportInputKind.decimal;
}
