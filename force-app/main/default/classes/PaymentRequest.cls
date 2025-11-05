/**
 * Wrapper class for payment processing requests
 */
public class PaymentRequest {
    public Decimal amount { get; set; }
    public String currencyCode { get; set; }
    public String paymentMethodToken { get; set; }
    public String customerEmail { get; set; }
    public String customerName { get; set; }
    public String description { get; set; }
    public Map<String, String> metadata { get; set; }

    public PaymentRequest() {
        this.currencyCode = 'USD';
        this.metadata = new Map<String, String>();
    }

    public PaymentRequest(Decimal amount, String paymentMethodToken) {
        this();
        this.amount = amount;
        this.paymentMethodToken = paymentMethodToken;
    }
}
