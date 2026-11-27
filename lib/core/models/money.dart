/// An amount of money as integer kobo. Display only: never add, subtract or
/// calculate fees here. Amounts, fees and totals come from the server.
class Money {
  const Money(this.kobo);

  factory Money.fromJson(int json) => Money(json);

  final int kobo;

  int toJson() => kobo;

  @override
  bool operator ==(Object other) => other is Money && other.kobo == kobo;

  @override
  int get hashCode => kobo.hashCode;
}
