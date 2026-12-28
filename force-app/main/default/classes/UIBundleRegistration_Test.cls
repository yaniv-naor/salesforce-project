@isTest
private class UIBundleRegistration_Test {

    private static void setupRestContext() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/auth/register';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    // ---- Validation failures ----

    @isTest
    static void testRegistrationMissingFirstName() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'test@test.com';
        request.firstName = '';
        request.lastName = 'Test';
        request.password = 'Test1234!';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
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
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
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
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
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
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        UIBundleRegistration.ErrorRegistrationResponse errorResp =
            (UIBundleRegistration.ErrorRegistrationResponse) result;
        System.assert(errorResp.errors.size() >= 3);
    }

    @isTest
    static void testRegistrationNullFields() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = null;
        request.firstName = null;
        request.lastName = null;
        request.password = null;

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertNotEquals(null, result);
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
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assert(result instanceof UIBundleRegistration.ErrorRegistrationResponse);
    }

    // ---- Success path (all Site methods mocked) ----

    @isTest
    static void testRegistrationSuccess() {
        setupRestContext();
        UIBundleRegistration.testCreateUserResult = 'fakeUserId';
        UIBundleRegistration.testLoginResult = new PageReference('/home');

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'newuser_unique_xyz@test.com';
        request.firstName = 'Test';
        request.lastName = 'User';
        request.password = 'Test1234!';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assert(result instanceof UIBundleRegistration.SuccessRegistrationResponse);
        UIBundleRegistration.SuccessRegistrationResponse successResp =
            (UIBundleRegistration.SuccessRegistrationResponse) result;
        System.assertEquals(true, successResp.success);
    }

    @isTest
    static void testRegistrationSuccessNullLogin() {
        setupRestContext();
        UIBundleRegistration.testCreateUserResult = 'fakeUserId';
        UIBundleRegistration.testLoginResult = null;

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'newuser_unique_abc@test.com';
        request.firstName = 'Test';
        request.lastName = 'User';
        request.password = 'Test1234!';
        request.startUrl = '/dashboard';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assert(result instanceof UIBundleRegistration.SuccessRegistrationResponse);
    }

    // ---- Password validation failure ----

    @isTest
    static void testRegistrationPasswordValidationFails() {
        setupRestContext();
        UIBundleRegistration.testValidatePasswordThrows = true;
        UIBundleRegistration.testValidatePasswordError = 'Password must be at least 8 characters';

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'newuser_pass_fail@test.com';
        request.firstName = 'Test';
        request.lastName = 'User';
        request.password = 'weak';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleRegistration.ErrorRegistrationResponse);
    }

    // ---- User creation failure ----

    @isTest
    static void testRegistrationCreateUserFails() {
        setupRestContext();
        UIBundleRegistration.testCreateUserThrows = true;

        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = 'newuser_create_fail@test.com';
        request.firstName = 'Test';
        request.lastName = 'User';
        request.password = 'Test1234!';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(500, RestContext.response.statusCode);
        System.assert(result instanceof UIBundleRegistration.ErrorRegistrationResponse);
    }

    // ---- Response class coverage ----

    @isTest
    static void testSuccessRegistrationResponse() {
        UIBundleRegistration.SuccessRegistrationResponse success =
            new UIBundleRegistration.SuccessRegistrationResponse('/home');
        System.assertEquals(true, success.success);
        System.assertEquals('/home', success.redirectUrl);
    }

    @isTest
    static void testErrorRegistrationResponseSingleMessage() {
        UIBundleRegistration.ErrorRegistrationResponse errorResp =
            new UIBundleRegistration.ErrorRegistrationResponse('error');
        System.assertEquals(1, errorResp.errors.size());
    }

    @isTest
    static void testErrorRegistrationResponseMultipleMessages() {
        UIBundleRegistration.ErrorRegistrationResponse errorResp =
            new UIBundleRegistration.ErrorRegistrationResponse(
                new List<String>{ 'err1', 'err2' }
            );
        System.assertEquals(2, errorResp.errors.size());
    }

    @isTest
    static void testValidateMethodDirectly() {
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

    @isTest
    static void testRegistrationMissingEmailAndPassword() {
        setupRestContext();
        UIBundleRegistration.RegistrationRequest request = new UIBundleRegistration.RegistrationRequest();
        request.email = '';
        request.firstName = 'Test';
        request.lastName = 'User';
        request.password = '';

        Test.startTest();
        UIBundleRegistration.RegistrationResponse result = UIBundleRegistration.registerUser(request);
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
    }
}
