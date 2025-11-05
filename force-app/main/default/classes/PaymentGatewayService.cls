/**
 * Abstract interface for payment gateway integrations
 * Allows swapping payment processors without changing donation logic
 */
public interface PaymentGatewayService {
    /**
     * Process a one-time payment
     * @param request Payment request details
     * @return PaymentResponse with transaction details
     */
    PaymentResponse processPayment(PaymentRequest request);

    /**
     * Create a payment method token for future use
     * @param cardNumber Credit card number
     * @param expMonth Expiration month
     * @param expYear Expiration year
     * @param cvc CVC code
     * @return Token string for saved payment method
     */
    String createPaymentMethod(String cardNumber, String expMonth, String expYear, String cvc);

    /**
     * Create a customer in the payment gateway
     * @param email Customer email
     * @param name Customer name
     * @return Customer ID from gateway
     */
    String createCustomer(String email, String name);

    /**
     * Refund a payment
     * @param transactionId Original transaction ID
     * @param amount Amount to refund (null for full refund)
     * @return PaymentResponse with refund details
     */
    PaymentResponse refundPayment(String transactionId, Decimal amount);

    /**
     * Retrieve payment status from gateway
     * @param transactionId Transaction ID to check
     * @return Current payment status
     */
    String getPaymentStatus(String transactionId);
}
