class PaymentResponse {
  final String paymentUrl;

  PaymentResponse({required this.paymentUrl});

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(paymentUrl: json['payment_url']);
  }
}
