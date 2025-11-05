/**
 * Stripe payment gateway implementation
 * Handles all Stripe API interactions for payment processing
 */
public class StripeGatewayService implements PaymentGatewayService {

    private static final String API_ENDPOINT = 'https://api.stripe.com/v1';
    private String secretKey;
    private Boolean isTestMode;

    /**
     * Constructor - loads configuration from Custom Metadata
     */
    public StripeGatewayService() {
        loadConfiguration();
    }

    /**
     * Load Stripe configuration from Custom Metadata Type
     */
    private void loadConfiguration() {
        try {
            // Query Custom Metadata for active Stripe configuration
            // Note: In actual implementation, this would query Payment_Gateway_Config__mdt
            // For now, using placeholder logic
            this.isTestMode = true; // Default to test mode for development
            this.secretKey = 'sk_test_placeholder'; // Will be replaced with actual config
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Failed to load Stripe configuration: ' + e.getMessage());
            throw new StripeException('Stripe configuration not found or invalid');
        }
    }

    /**
     * Process a one-time payment via Stripe Payment Intents API
     */
    public PaymentResponse processPayment(PaymentRequest request) {
        PaymentResponse response = new PaymentResponse();

        try {
            // Validate request
            if (request.amount == null || request.amount <= 0) {
                throw new StripeException('Invalid payment amount');
            }

            // Build Stripe Payment Intent request
            String requestBody = buildPaymentIntentRequest(request);

            // Make HTTP callout to Stripe
            HttpResponse httpResponse = makeStripeCallout('POST', '/payment_intents', requestBody);

            // Parse response
            if (httpResponse.getStatusCode() == 200 || httpResponse.getStatusCode() == 201) {
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(httpResponse.getBody());

                response.success = true;
                response.transactionId = (String)responseMap.get('id');
                response.status = (String)responseMap.get('status');
                response.amount = request.amount;
                response.rawResponse = httpResponse.getBody();

            } else {
                handleStripeError(httpResponse, response);
            }

        } catch (Exception e) {
            response.success = false;
            response.errorMessage = e.getMessage();
            response.status = 'failed';
            System.debug(LoggingLevel.ERROR, 'Payment processing failed: ' + e.getMessage());
        }

        return response;
    }

    /**
     * Create a payment method token (for recurring donations)
     */
    public String createPaymentMethod(String cardNumber, String expMonth, String expYear, String cvc) {
        try {
            // Build request body
            String requestBody = 'type=card';
            requestBody += '&card[number]=' + EncodingUtil.urlEncode(cardNumber, 'UTF-8');
            requestBody += '&card[exp_month]=' + expMonth;
            requestBody += '&card[exp_year]=' + expYear;
            requestBody += '&card[cvc]=' + cvc;

            // Make callout
            HttpResponse httpResponse = makeStripeCallout('POST', '/payment_methods', requestBody);

            if (httpResponse.getStatusCode() == 200 || httpResponse.getStatusCode() == 201) {
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(httpResponse.getBody());
                return (String)responseMap.get('id');
            } else {
                throw new StripeException('Failed to create payment method: ' + httpResponse.getBody());
            }

        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Failed to create payment method: ' + e.getMessage());
            throw new StripeException('Payment method creation failed: ' + e.getMessage());
        }
    }

    /**
     * Create a customer in Stripe
     */
    public String createCustomer(String email, String name) {
        try {
            // Build request body
            String requestBody = 'email=' + EncodingUtil.urlEncode(email, 'UTF-8');
            if (String.isNotBlank(name)) {
                requestBody += '&name=' + EncodingUtil.urlEncode(name, 'UTF-8');
            }

            // Make callout
            HttpResponse httpResponse = makeStripeCallout('POST', '/customers', requestBody);

            if (httpResponse.getStatusCode() == 200 || httpResponse.getStatusCode() == 201) {
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(httpResponse.getBody());
                return (String)responseMap.get('id');
            } else {
                throw new StripeException('Failed to create customer: ' + httpResponse.getBody());
            }

        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Failed to create customer: ' + e.getMessage());
            throw new StripeException('Customer creation failed: ' + e.getMessage());
        }
    }

    /**
     * Refund a payment
     */
    public PaymentResponse refundPayment(String transactionId, Decimal amount) {
        PaymentResponse response = new PaymentResponse();

        try {
            // Build request body
            String requestBody = 'payment_intent=' + transactionId;
            if (amount != null) {
                // Convert to cents
                requestBody += '&amount=' + String.valueOf((amount * 100).intValue());
            }

            // Make callout
            HttpResponse httpResponse = makeStripeCallout('POST', '/refunds', requestBody);

            if (httpResponse.getStatusCode() == 200 || httpResponse.getStatusCode() == 201) {
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(httpResponse.getBody());

                response.success = true;
                response.transactionId = (String)responseMap.get('id');
                response.status = (String)responseMap.get('status');
                response.rawResponse = httpResponse.getBody();

            } else {
                handleStripeError(httpResponse, response);
            }

        } catch (Exception e) {
            response.success = false;
            response.errorMessage = e.getMessage();
            System.debug(LoggingLevel.ERROR, 'Refund failed: ' + e.getMessage());
        }

        return response;
    }

    /**
     * Get payment status from Stripe
     */
    public String getPaymentStatus(String transactionId) {
        try {
            HttpResponse httpResponse = makeStripeCallout('GET', '/payment_intents/' + transactionId, null);

            if (httpResponse.getStatusCode() == 200) {
                Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(httpResponse.getBody());
                return (String)responseMap.get('status');
            } else {
                throw new StripeException('Failed to get payment status: ' + httpResponse.getBody());
            }

        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Failed to get payment status: ' + e.getMessage());
            return 'unknown';
        }
    }

    /**
     * Build Payment Intent request body for Stripe API
     */
    private String buildPaymentIntentRequest(PaymentRequest request) {
        // Convert amount to cents (Stripe uses smallest currency unit)
        Integer amountInCents = (request.amount * 100).intValue();

        String requestBody = 'amount=' + amountInCents;
        requestBody += '&currency=' + request.currencyCode.toLowerCase();
        requestBody += '&payment_method=' + request.paymentMethodToken;
        requestBody += '&confirm=true';
        requestBody += '&automatic_payment_methods[enabled]=false';

        if (String.isNotBlank(request.description)) {
            requestBody += '&description=' + EncodingUtil.urlEncode(request.description, 'UTF-8');
        }

        // Add metadata
        if (request.metadata != null && !request.metadata.isEmpty()) {
            for (String key : request.metadata.keySet()) {
                requestBody += '&metadata[' + key + ']=' + EncodingUtil.urlEncode(request.metadata.get(key), 'UTF-8');
            }
        }

        return requestBody;
    }

    /**
     * Make HTTP callout to Stripe API
     */
    private HttpResponse makeStripeCallout(String method, String endpoint, String body) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();

        req.setEndpoint(API_ENDPOINT + endpoint);
        req.setMethod(method);
        req.setHeader('Authorization', 'Bearer ' + this.secretKey);
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setTimeout(120000); // 2 minute timeout

        if (String.isNotBlank(body)) {
            req.setBody(body);
        }

        return http.send(req);
    }

    /**
     * Handle Stripe API errors
     */
    private void handleStripeError(HttpResponse httpResponse, PaymentResponse response) {
        response.success = false;
        response.status = 'failed';
        response.rawResponse = httpResponse.getBody();

        try {
            Map<String, Object> errorMap = (Map<String, Object>)JSON.deserializeUntyped(httpResponse.getBody());
            Map<String, Object> error = (Map<String, Object>)errorMap.get('error');

            if (error != null) {
                response.errorMessage = (String)error.get('message');
            } else {
                response.errorMessage = 'Unknown error from Stripe';
            }
        } catch (Exception e) {
            response.errorMessage = 'Failed to parse Stripe error: ' + httpResponse.getBody();
        }
    }

    /**
     * Custom exception for Stripe errors
     */
    public class StripeException extends Exception {}
}
