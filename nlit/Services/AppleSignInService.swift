import Foundation
import AuthenticationServices
import UIKit

enum AppleSignInError: LocalizedError {
    case alreadyInProgress
    case unavailable
    case missingCredential

    var errorDescription: String? {
        switch self {
        case .alreadyInProgress:
            return "Apple sign-in is already in progress"
        case .unavailable:
            return "Apple sign-in is unavailable"
        case .missingCredential:
            return "Apple did not return a valid credential"
        }
    }
}

@MainActor
final class AppleSignInService: NSObject {
    static let shared = AppleSignInService()

    private var authorizationController: ASAuthorizationController?
    private var continuation: CheckedContinuation<ASAuthorizationAppleIDCredential, Error>?

    private override init() {
        super.init()
    }

    func signInWithApple() async throws -> ASAuthorizationAppleIDCredential {
        guard continuation == nil else {
            throw AppleSignInError.alreadyInProgress
        }

        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]

        let controller = ASAuthorizationController(authorizationRequests: [request])

        return try await withCheckedThrowingContinuation { [weak self] continuation in
            guard let self else {
                continuation.resume(throwing: AppleSignInError.unavailable)
                return
            }

            self.continuation = continuation
            self.authorizationController = controller
            controller.delegate = self
            controller.presentationContextProvider = self
            controller.performRequests()
        }
    }

    private func complete(with result: Result<ASAuthorizationAppleIDCredential, Error>) {
        continuation?.resume(with: result)
        continuation = nil
        authorizationController = nil
    }
}

extension AppleSignInService: ASAuthorizationControllerDelegate {
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            complete(with: .failure(AppleSignInError.missingCredential))
            return
        }
        complete(with: .success(credential))
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        complete(with: .failure(error))
    }
}

extension AppleSignInService: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        let windowScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let activeScene = windowScenes.first { $0.activationState == .foregroundActive }
        let window = activeScene?.windows.first { $0.isKeyWindow } ?? activeScene?.windows.first
        return window ?? ASPresentationAnchor()
    }
}
