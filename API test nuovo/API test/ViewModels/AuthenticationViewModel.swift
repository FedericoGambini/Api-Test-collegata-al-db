import Foundation
import Alamofire
import SwiftKeychainWrapper

struct Credentials: Codable {
    var username: String = ""
    var password: String = ""
}

// Modello che rappresenta i token
struct AuthData: Decodable {
    let refresh: String
    let access: String
}

class AuthenticationViewModel: ObservableObject {
    @Published var credentials = Credentials()
    @Published var authData: AuthData?
    
    private var headers: HTTPHeaders = [
        "Accept": "application/json",
        "Content-Type": "application/json"
    ]
    
    private var loginURL = Environment.baseURL + "/user/login"
    
    var loginDisabled: Bool {
        credentials.username.isEmpty || credentials.password.isEmpty
    }
    
    func login(completion: @escaping (Bool) -> Void) {
        AF.request(
            loginURL,
            method: .post,
            parameters: credentials,
            encoder: JSONParameterEncoder.default,
            headers: self.headers
        )
        .validate()
        .responseDecodable(of: AuthData.self) { response in
            switch response.result {
            case .success(let authData):
                self.authData = authData
                KeychainWrapper.standard.set(authData.access, forKey: "accessToken")
                print("✅ Login Successful")
                completion(true)
                
            case .failure(let error):
                if let data = response.data,
                   let rawString = String(data: data, encoding: .utf8) {
                    print("❌ RAW RESPONSE:", rawString)
                }
                print("❌ Decoding error:", error.localizedDescription)
                completion(false)
            }
        }
    }
}
