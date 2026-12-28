@isTest
private class UIBundleRegistration_Test {

    private static void setupRestContext() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/register';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    @isTest
    static void testRegistrationMissingFirstName() {
        setupRestContext();

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'test@test.com';
        request.firstName = '';
        request.lastName = 'Test';
        request.password = 'Test1234!';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result =
            UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleRegistration.ErrorRegistrationResponse);
    }

    @isTest
    static void testRegistrationMissingLastName() {
        setupRestContext();

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'test@test.com';
        request.firstName = 'Test';
        request.lastName = '';
        request.password = 'Test1234!';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result =
            UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testRegistrationMissingPassword() {
        setupRestContext();

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'test@test.com';
        request.firstName = 'Test';
        request.lastName = 'User';
        request.password = '';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result =
            UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
    }

    @isTest
    static void testRegistrationMissingAllFields() {
        setupRestContext();

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = '';
        request.firstName = '';
        request.lastName = '';
        request.password = '';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result =
            UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleRegistration.ErrorRegistrationResponse errorResp =
            (UIBundleRegistration.ErrorRegistrationResponse) result;
        System.assert(errorResp.errors.size() >= 3);
    }

    @isTest
    static void testRegistrationInvalidEmail() {
        setupRestContext();

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'not-an-email';
        request.firstName = 'Test';
        request.lastName = 'User';
        request.password = 'Test1234!';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result =
            UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assert(result instanceof UIBundleRegistration.ErrorRegistrationResponse);
    }

    @isTest
    static void testResponseClasses() {
        UIBundleRegistration.SuccessRegistrationResponse success =
            new UIBundleRegistration.SuccessRegistrationResponse('/home');
        System.assertEquals(true, success.success);
        System.assertEquals('/home', success.redirectUrl);

        UIBundleRegistration.ErrorRegistrationResponse errorSingle =
            new UIBundleRegistration.ErrorRegistrationResponse('error');
        System.assertEquals(1, errorSingle.errors.size());

        UIBundleRegistration.ErrorRegistrationResponse errorMulti =
            new UIBundleRegistration.ErrorRegistrationResponse(
                new List<String>{ 'err1', 'err2' }
            );
        System.assertEquals(2, errorMulti.errors.size());
    }

    @isTest
    static void testValidateMethod() {
        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = null;
        request.firstName = null;
        request.lastName = null;
        request.password = null;

        try {
            request.validate();
            System.assert(false, 'Should have thrown AuthException');
        } catch (UIBundleAuthUtils.AuthException ex) {
            System.assertEquals(400, ex.statusCode);
            System.assert(ex.messages.size() >= 3);
        }
    }
}
