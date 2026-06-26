class PaymentService {
  Future<bool> processPayment(double amount) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    return amount > 0;
  }
}
