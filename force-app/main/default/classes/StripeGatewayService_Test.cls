/**
 * Test class for StripeGatewayService
 */
@isTest
private class StripeGatewayService_Test {

    @isTest
    static void testProcessPayment_Success() {
        // Set mock response
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.successfulPayment());

        Test.startTest();
        StripeGatewayService gateway = new StripeGatewayService();
        PaymentRequest request = new PaymentRequest(100.00, 'pm_test_123');
        PaymentResponse response = gateway.processPayment(request);
        Test.stopTest();

        System.assert(response.success, 'Payment should succeed');
        System.assertEquals('pi_test_123456', response.transactionId, 'Transaction ID should match');
        System.assertEquals('succeeded', response.status, 'Status should be succeeded');
    }

    @isTest
    static void testProcessPayment_Failure() {
        // Set mock response for failed payment
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.failedPayment());

        Test.startTest();
        StripeGatewayService gateway = new StripeGatewayService();
        PaymentRequest request = new PaymentRequest(100.00, 'pm_test_123');
        PaymentResponse response = gateway.processPayment(request);
        Test.stopTest();

        System.assertEquals(false, response.success, 'Payment should fail');
        System.assert(response.errorMessage.contains('declined'), 'Error message should contain declined');
    }

    @isTest
    static void testCreateCustomer_Success() {
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.successfulCustomer());

        Test.startTest();
        StripeGatewayService gateway = new StripeGatewayService();
        String customerId = gateway.createCustomer('test@example.com', 'Test Donor');
        Test.stopTest();

        System.assertEquals('cus_test_123456', customerId, 'Customer ID should match');
    }

    @isTest
    static void testCreatePaymentMethod_Success() {
        Test.setMock(HttpCalloutMock.class, StripeMockHttpResponse.successfulPaymentMethod());

        Test.startTest();
        StripeGatewayService gateway = new StripeGatewayService();
        String paymentMethodId = gateway.createPaymentMethod('4242424242424242', '12', '2025', '123');
        Test.stopTest();

        System.assertEquals('pm_test_123456', paymentMethodId, 'Payment method ID should match');
    }

    @isTest
    static void testProcessPayment_InvalidAmount() {
        Test.startTest();
        StripeGatewayService gateway = new StripeGatewayService();
        PaymentRequest request = new PaymentRequest(0, 'pm_test_123');
        PaymentResponse response = gateway.processPayment(request);
        Test.stopTest();

        System.assertEquals(false, response.success, 'Payment should fail for invalid amount');
        System.assert(response.errorMessage != null, 'Error message should be present');
    }
}
