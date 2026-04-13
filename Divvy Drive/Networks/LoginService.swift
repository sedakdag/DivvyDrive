//
//  LoginService.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import Foundation

class LoginService {
    static func login(username: String, password: String, completion: @escaping (Result<LoginResponse, Error>) -> Void) {
        guard let url = URL(string: APIConstants.login) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid login URL."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        //Basic Auth
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        //JSON body
        let body = [
            "KullaniciAdi": username,
            "Sifre": password
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data received from login."])))
                return
            }

            do {
                let decoder = JSONDecoder()
                let response = try decoder.decode(LoginResponse.self, from: data)

                if response.sonuc {
                    completion(.success(response))
                } else {
                    let message = response.mesaj ?? "Incorrect username or password."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                if let stringData = String(data: data, encoding: .utf8) {
                    print("❌ Decode failed, raw response: \(stringData)")
                }
                completion(.failure(error))
            }
        }.resume()
    }
}



