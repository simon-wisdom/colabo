/// A bank in the withdraw bank list.
class Bank {
  const Bank({
    required this.code,
    required this.name,
  });

  factory Bank.fromJson(Map<String, dynamic> json) {
    return Bank(
      code: json['code'] as String,
      name: json['name'] as String,
    );
  }

  final String code;
  final String name;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'code': code,
      'name': name,
    };
  }

  Bank copyWith({
    String? code,
    String? name,
  }) {
    return Bank(
      code: code ?? this.code,
      name: name ?? this.name,
    );
  }
}
