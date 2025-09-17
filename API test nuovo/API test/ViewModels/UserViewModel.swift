import Foundation
import Alamofire

class UserViewModel: ObservableObject {
    
    static let shared = UserViewModel()
    
    @Published var user: UserModel? {
        didSet {
            self.updateOnBoardingFlag()
        }
    }
    
    private var headers: HTTPHeaders = [
        "Accept": "application/json"
    ]
    
    private var userDetailURL = Environment.baseURL + "/user/get-current"
    
    @Published var onBoarding: Bool = false
    
    func retrieveUserData(token: String, completion: @escaping (Bool) -> Void) {
        headers.add(name: "Authorization", value: "Bearer \(token)")
        
        AF.request(userDetailURL, method: .get, headers: self.headers)
            .validate()
            .responseDecodable(of: UserModel.self) { response in
                switch response.result {
                case .success(let userModel):
                    self.user = userModel   // ✅ salva direttamente l’oggetto UserModel
                    print("✅ USER DATA:", userModel)
                    completion(true)
                    
                case .failure(let error):
                    if let data = response.data,
                       let rawString = String(data: data, encoding: .utf8) {
                        print("❌ RAW RESPONSE:", rawString)
                    }
                    print("❌ ERROR:", error)
                    completion(false)
                }
            }
    }
    
    func completeOnBoarding() {
        user?.isFirstAccess = false
        self.updateOnBoardingFlag()
        print("✅ Onboarding completato")
    }
    
    private func updateOnBoardingFlag() {
        self.onBoarding = user?.isFirstAccess ?? false
        print("ℹ️ Onboarding flag:", self.onBoarding)
    }
}
