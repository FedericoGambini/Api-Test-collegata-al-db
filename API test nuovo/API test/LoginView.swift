import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authentication: AuthenticationViewModel
    @EnvironmentObject var authenticated: Authenticated
    @EnvironmentObject var userVM: UserViewModel
    
    @State private var loginSuccess = false
    @State private var showErrorAlert = false
    @State private var showPassword: Bool = true
    
    var body: some View {
        VStack(spacing: 64) {
            Image("CXLogo_White_Green")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 200)
            
            VStack {
                TextField("Username", text: $authentication.credentials.username)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .padding(.bottom, 16)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(Color.gray.opacity(0.5)),
                        alignment: .bottom
                    )
                    .padding(.bottom, 24)
                    .colorInvert()
                
                ZStack(alignment: .trailing) {
                    Group {
                        if showPassword {
                            SecureField("Password", text: $authentication.credentials.password)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                        } else {
                            TextField("Password", text: $authentication.credentials.password)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                        }
                    }
                    .padding(.bottom, 16)
                    .overlay(
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(Color.gray.opacity(0.5)),
                        alignment: .bottom
                    )
                    .colorInvert()
                    
                    Button(action: {
                        showPassword.toggle()
                    }) {
                        Image(showPassword ? "Hide" : "Show")
                            .foregroundColor(.gray)
                    }
                    .padding(.bottom, 16)
                }
            }
            .padding(.bottom, 24)
            
            Button(action: {
                authentication.login { success in
                    if success {
                        print("✅ Login OK")
                        userVM.retrieveUserData(token: authentication.authData?.access ?? "") { success in
                            authenticated.authenticated = true
                        }
                    } else {
                        print("❌ Login FAILED")
                        showErrorAlert = true
                    }

                }
            }, label: {
                Text("LOGIN")
            })
            .buttonStyle(PrimaryButton())
        }
        .frame(maxWidth: 263, maxHeight: .infinity)
        .modifier(BackgroundOnBoarding())
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthenticationViewModel())
        .environmentObject(Authenticated())
        .environmentObject(UserViewModel())
}
