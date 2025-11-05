/**
 * Wrapper class for payment processing responses
 */
public class PaymentResponse {
    public Boolean success { get; set; }
    public String transactionId { get; set; }
    public String status { get; set; }
    public Decimal amount { get; set; }
    public String errorMessage { get; set; }
    public String rawResponse { get; set; }
    public Map<String, Object> metadata { get; set; }

    public PaymentResponse() {
        this.success = false;
        this.metadata = new Map<String, Object>();
    }

    public PaymentResponse(Boolean success, String transactionId) {
        this();
        this.success = success;
        this.transactionId = transactionId;
    }
}
