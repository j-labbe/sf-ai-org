/**
 * Mock HTTP response for Stripe API testing
 * Implements HttpCalloutMock for unit testing
 */
@isTest
public class StripeMockHttpResponse implements HttpCalloutMock {

    private Integer statusCode;
    private String responseBody;

    public StripeMockHttpResponse(Integer statusCode, String responseBody) {
        this.statusCode = statusCode;
        this.responseBody = responseBody;
    }

    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(this.statusCode);
        res.setBody(this.responseBody);
        return res;
    }

    /**
     * Create successful payment intent response
     */
    public static StripeMockHttpResponse successfulPayment() {
        String responseJson = '{"id": "pi_test_123456", "status": "succeeded", "amount": 10000}';
        return new StripeMockHttpResponse(200, responseJson);
    }

    /**
     * Create failed payment response
     */
    public static StripeMockHttpResponse failedPayment() {
        String responseJson = '{"error": {"message": "Your card was declined", "type": "card_error"}}';
        return new StripeMockHttpResponse(402, responseJson);
    }

    /**
     * Create successful customer creation response
     */
    public static StripeMockHttpResponse successfulCustomer() {
        String responseJson = '{"id": "cus_test_123456", "email": "test@example.com"}';
        return new StripeMockHttpResponse(200, responseJson);
    }

    /**
     * Create successful payment method response
     */
    public static StripeMockHttpResponse successfulPaymentMethod() {
        String responseJson = '{"id": "pm_test_123456", "type": "card"}';
        return new StripeMockHttpResponse(200, responseJson);
    }
}
