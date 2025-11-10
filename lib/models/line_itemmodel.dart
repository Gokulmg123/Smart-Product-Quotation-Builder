class LineItem {
  String productName;
  int quantity;
  double rate;
  double discount;
  double tax;
  double total;
  double baseAmount;

  LineItem({
    this.productName = '',
    this.quantity = 1,
    this.rate = 0,
    this.discount = 0,
    this.tax = 0,
    this.baseAmount = 0,
  }) : total = 0 {
    calculateTotal();
  }

  void calculateTotal() {
    double base = quantity * rate;
    double discountAmount = base * (discount / 100);
    double taxed = (base - discountAmount) * (tax / 100);
    total = base - discountAmount + taxed;
  }

  LineItem copyWith({
    String? productName,
    int? quantity,
    double? rate,
    double? discount,
    double? tax,
    double? baseAmount,
  }) {
    return LineItem(
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      baseAmount: baseAmount ?? this.baseAmount,
    );
  }
}