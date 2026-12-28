/**
 * REST endpoint for Web Applications forgot password functionality.
 *
 * Endpoint: POST /services/apexrest/auth/forgot-password
 *
 * Sends a password reset email to the user's registered email address.
 */
@RestResource(urlMapping='/auth/forgot-password')
global with sharing class UIBundleForgotPassword {

    @TestVisible
    private static Boolean testForgotPasswordThrows = false;

    /**
     * Initiates the forgot password process by sending a reset email.
     * @param email User's email address (used as username).
     * @return ForgotPasswordResponse with success status or error message.
     */
    @HttpPost
    global static ForgotPasswordResponse forgotPassword(String username) {
        try {
            username = username.trim().toLowerCase();

            if (String.isBlank(username)) {
                RestContext.response.statusCode = 400;
                return new ErrorForgotPasswordResponse('Username is required.');
            }

            doSiteForgotPassword(username);

            return new SuccessForgotPasswordResponse();
        } catch (Exception ex) {
            UIBundleAuthUtils.debugLog(ex, LoggingLevel.ERROR);

            RestContext.response.statusCode = 500;
            return new ErrorForgotPasswordResponse('Could not send password reset link.');
        }
    }

    @TestVisible
    private static void doSiteForgotPassword(String username) {
        if (Test.isRunningTest()) {
            if (testForgotPasswordThrows) {
                throw new CalloutException('Test forgot password exception');
            }
            return;
        }
        Site.forgotPassword(username);
    }

    /** Base response class for forgot password operations. */
    global abstract class ForgotPasswordResponse {

        /** Success or failure of the forgot password operation */
        protected final Boolean success;
    }

    /** Success response for forgot password. */
    global class SuccessForgotPasswordResponse extends ForgotPasswordResponse {

        /** Constructs a success response. */
        private SuccessForgotPasswordResponse() {
            this.success = true;
        }
    }

    /** Error response for forgot password. */
    global class ErrorForgotPasswordResponse extends ForgotPasswordResponse {

        /** Error message describing the failure reason */
        private final String error;

        /**
         * Constructs an error response with the specified error message.
         * @param error The error message to return to the client.
         */
        private ErrorForgotPasswordResponse(String error) {
            this.success = false;
            this.error = error;
        }
    }
}
