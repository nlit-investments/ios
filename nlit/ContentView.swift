import SwiftUI

enum AuthScreen {
    case login
    case register
}

struct ContentView: View {

    @EnvironmentObject private var appState: AppState
    @State private var currentAuthScreen: AuthScreen = .login

    var body: some View {
        Group {
            if appState.isAuthenticated {
                MainTabView()
                    .transition(.opacity.animation(.easeInOut(duration: 0.3)))
            } else if !appState.hasCompletedOnboarding {
                OnboardingView(
                    onGetStarted: {
                        appState.completeOnboarding()
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentAuthScreen = .register
                        }
                    },
                    onSignIn: {
                        appState.completeOnboarding()
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentAuthScreen = .login
                        }
                    },
                    onExploreDemo: {
                        appState.completeOnboarding()
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentAuthScreen = .login
                        }
                    }
                )
                .transition(.opacity.animation(.easeInOut(duration: 0.3)))
            } else {
                ZStack {
                    switch currentAuthScreen {
                    case .login:
                        LoginView(
                            onNavigateToRegister: {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    currentAuthScreen = .register
                                }
                            },
                            onLoginSuccess: {}
                        )
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .leading).combined(with: .opacity),
                                removal: .move(edge: .trailing).combined(with: .opacity)
                            )
                        )

                    case .register:
                        RegisterView(
                            onNavigateToLogin: {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    currentAuthScreen = .login
                                }
                            },
                            onRegisterSuccess: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentAuthScreen = .login
                                }
                            }
                        )
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            )
                        )
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: currentAuthScreen)
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AppState.shared)
    }
}
