//
//  FolderService.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import Foundation

class FolderService {
    
    static func getFolders(ticketID: String, path: String = "", completion: @escaping (Result<[Folder], Error>) -> Void) {
        //Since it has query items, we use components instead of body
        guard var components = URLComponents(string: APIConstants.folderList) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for folder list."])))
            return
        }

        components.queryItems = [
            URLQueryItem(name: "ticketID", value: ticketID),
            URLQueryItem(name: "klasorYolu", value: path)
        ]

        guard let url = components.url else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Could not build folder list URL."])))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")
        
        //Sending the request
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No folder list data received."])))
                return
            }

            do {
                
                let response = try JSONDecoder().decode(FolderListResponse.self, from: data)
                if response.sonuc, let folders = response.sonucKlasorListe {
                    completion(.success(folders))
                } else {
                    let message = response.mesaj ?? "Failed to fetch folders."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func createFolder(ticketID: String, folderName: String, folderPath: String = "", completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: APIConstants.createFolder) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for createFolder."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: String] = [
            "ticketID": ticketID,
            "klasorAdi": folderName,
            "klasorYolu": folderPath
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server while creating folder."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GenericBoolResponse.self, from: data)
                if response.sonuc {
                    completion(.success(true))
                } else {
                    let message = response.mesaj ?? "Folder creation failed."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func renameFolder(ticketID: String, folderName: String, newFolderName: String, folderPath: String = "", completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: APIConstants.renameFolder) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for renameFolder."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: String] = [
            "ticketID": ticketID,
            "klasorAdi": folderName,
            "klasorYolu": folderPath,
            "yeniKlasorAdi": newFolderName
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server while renaming folder."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GenericBoolResponse.self, from: data)
                if response.sonuc {
                    completion(.success(true))
                } else {
                    let message = response.mesaj ?? "Failed to rename folder."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func moveFolder(ticketID: String, folderName: String, currentPath: String = "", newPath: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: APIConstants.moveFolder) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for moveFolder."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: String] = [
            "ticketID": ticketID,
            "klasorAdi": folderName,
            "klasorYolu": currentPath,
            "yeniKlasorYolu": newPath
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server while moving folder."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GenericBoolResponse.self, from: data)
                if response.sonuc {
                    completion(.success(true))
                } else {
                    let message = response.mesaj ?? "Failed to move folder."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func deleteFolder(ticketID: String, folderName: String, folderPath: String = "", completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: APIConstants.deleteFolder) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for deleteFolder."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: String] = [
            "ticketID": ticketID,
            "klasorAdi": folderName,
            "klasorYolu": folderPath
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server while deleting folder."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GenericBoolResponse.self, from: data)
                if response.sonuc {
                    completion(.success(true))
                } else {
                    let message = response.mesaj ?? "Failed to delete folder."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

}
