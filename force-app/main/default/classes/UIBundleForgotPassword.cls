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
    private static Boolean mockSiteForgotPassword = false;
    @TestVisible
    private static Boolean mockForgotPasswordThrows = false;

    @HttpPost
    global static ForgotPasswordResponse forgotPassword(String username) {
        try {
            username = username.trim().toLowerCase();

            if (String.isBlank(username)) {
                RestContext.response.statusCode = 400;
                return new ErrorForgotPasswordResponse('Username is required.');
            }

            if (mockSiteForgotPassword) {
                if (mockForgotPasswordThrows) { throw new CalloutException('mock'); }
            } else {
                Site.forgotPassword(username);
            }

            return new SuccessForgotPasswordResponse();
        } catch (Exception ex) {
            UIBundleAuthUtils.debugLog(ex, LoggingLevel.ERROR);
            RestContext.response.statusCode = 500;
            return new ErrorForgotPasswordResponse('Could not send password reset link.');
        }
    }

    global abstract class ForgotPasswordResponse {
        protected final Boolean success;
    }

    global class SuccessForgotPasswordResponse extends ForgotPasswordResponse {
        private SuccessForgotPasswordResponse() {
            this.success = true;
        }
    }

    global class ErrorForgotPasswordResponse extends ForgotPasswordResponse {
        private final String error;
        private ErrorForgotPasswordResponse(String error) {
            this.success = false;
            this.error = error;
        }
    }
}
