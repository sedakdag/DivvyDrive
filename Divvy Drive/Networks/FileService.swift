//
//  FileService.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import Foundation
import CryptoKit

func md5(data: Data) -> String {
    let hash = Insecure.MD5.hash(data: data)
    return hash.map { String(format: "%02hhx", $0) }.joined()
}

class FileService{
    
    static func getFiles(ticketID: String, path: String = "", completion: @escaping (Result<[FileItem], Error>) -> Void){
        guard var components = URLComponents(string: APIConstants.fileList) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for file list."])))
            return
        }
        
        components.queryItems = [
            URLQueryItem(name: "ticketID", value: ticketID),
            URLQueryItem(name: "klasorYolu", value: path)
        ]
        
        guard let url = components.url else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Could not build file list URL."])))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No file list data received."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(FileListResponse.self, from: data)
                if response.sonuc, let files = response.sonucDosyaListe {
                    completion(.success(files))
                } else {
                    let message = response.mesaj ?? "Failed to fetch files."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func createFile(ticketID: String, fileName: String, folderPath: String = "", completion: @escaping (Result<Bool, Error>) -> Void){
        guard let url = URL(string: APIConstants.createFile) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for createFile."])))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")
        
        let body: [String: String] = [
            "ticketID": ticketID,
            "klasorYolu": folderPath,
            "dosyaAdi": fileName
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server while creating file."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GenericBoolResponse.self, from: data)
                if response.sonuc {
                    completion(.success(true))
                } else {
                    let message = response.mesaj ?? "File creation failed."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func renameFile(ticketID: String, fileName: String, newFileName: String, folderPath: String = "", completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: APIConstants.renameFile) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for renameFile."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: String] = [
            "ticketID": ticketID,
            "klasorYolu": folderPath,
            "dosyaAdi": fileName,
            "yeniDosyaAdi": newFileName
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server while renaming file."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GenericBoolResponse.self, from: data)
                if response.sonuc {
                    completion(.success(true))
                } else {
                    let message = response.mesaj ?? "Failed to rename file."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func moveFile(ticketID: String, fileName: String, currentPath: String = "", newPath: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: APIConstants.moveFile) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for moveFile."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")
        
        let body: [String: String] = [
            "ticketID": ticketID,
            "klasorYolu": currentPath,
            "dosyaAdi": fileName,
            "yeniDosyaYolu": newPath
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server while moving file."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GenericBoolResponse.self, from: data)
                if response.sonuc {
                    completion(.success(true))
                } else {
                    let message = response.mesaj ?? "Failed to move file."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func deleteFile(ticketID: String, fileName: String, folderPath: String = "", completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: APIConstants.deleteFile) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for deleteFile."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: String] = [
            "ticketID": ticketID,
            "klasorYolu": folderPath,
            "dosyaAdi": fileName
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server while deleting file."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GenericBoolResponse.self, from: data)
                if response.sonuc {
                    completion(.success(true))
                } else {
                    let message = response.mesaj ?? "Failed to delete file."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    static func createMetaData(ticketID: String, fileName: String, totalChunks: Int, chunkSize: Int = 1048576, completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: APIConstants.metaData) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for metadata creation."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "ticketID": ticketID,
            "parcaSayisi": totalChunks,
            "dosyaAdi": fileName,
            "herBirParcaninBoyutuByte": chunkSize
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from server."])))
                return
            }

            do {
                let response = try JSONDecoder().decode(MetaDataResponse.self, from: data)

                if response.sonuc {
                    let tempID = response.id ?? response.mesaj ?? ""
                    if tempID.isEmpty {
                        completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Temp ID could not found."])))
                    } else {
                        completion(.success(tempID))
                    }
                } else {
                    let message = response.mesaj ?? "Failed to create metadata."
                    completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: message])))
                }

            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    static func uploadChunk(ticketID: String, tempID: String, chunkData: Data, chunkHash: String, chunkNumber: Int, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard var components = URLComponents(string: APIConstants.uploadChunk) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid upload URL."])))
            return
        }

        components.queryItems = [
            URLQueryItem(name: "ticketID", value: ticketID),
            URLQueryItem(name: "tempKlasorID", value: tempID),
            URLQueryItem(name: "parcaHash", value: chunkHash),
            URLQueryItem(name: "parcaNumarasi", value: "\(chunkNumber)")
        ]

        guard let url = components.url else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed to build upload URL."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")
        request.httpBody = chunkData

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard data != nil else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from upload."])))
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 200 {
                    completion(.success(true))
                } else {
                    let message = "Upload failed for chunk \(chunkNumber). Status: \(httpResponse.statusCode)"
                    completion(.failure(NSError(domain: "", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: message])))
                }
            } else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid HTTP response."])))
            }
        }.resume()
    }
    
    static func uploadFileInChunks(ticketID: String, fileName: String, fileData: Data, folderPath: String, chunkSize: Int = 1048576, completion: @escaping (Result<Bool, Error>) -> Void) {
        let totalChunks = Int(ceil(Double(fileData.count) / Double(chunkSize)))

        createMetaData(ticketID: ticketID, fileName: fileName, totalChunks: totalChunks, chunkSize: chunkSize) { metaResult in
            switch metaResult {
            case .success(let tempID):

                var currentChunk = 0

                func uploadNextChunk() {
                    if currentChunk >= totalChunks {

                        finalizeUpload(ticketID: ticketID, tempID: tempID, fileName: fileName, folderPath: folderPath) { finalizeResult in
                            switch finalizeResult {
                            case .success:
                                completion(.success(true))
                            case .failure(let error):
                                completion(.failure(error))
                            }
                        }
                        return
                    }

                    let start = currentChunk * chunkSize
                    let end = min(start + chunkSize, fileData.count)
                    let chunkData = fileData.subdata(in: start..<end)
                    let hash = md5(data: chunkData)

                    uploadChunk(
                        ticketID: ticketID,
                        tempID: tempID,
                        chunkData: chunkData,
                        chunkHash: hash,
                        chunkNumber: currentChunk + 1
                    ) { uploadResult in
                        switch uploadResult {
                        case .success:
                            currentChunk += 1
                            uploadNextChunk()
                        case .failure(let error):
                            completion(.failure(error))
                        }
                    }
                }

                uploadNextChunk()

            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    static func finalizeUpload(ticketID: String, tempID: String, fileName: String, folderPath: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: APIConstants.finalizeUpload) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid finalize URL."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: String] = [
            "ticketID": ticketID,
            "ID": tempID,
            "dosyaAdi": fileName,
            "klasorYolu": folderPath
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from finalizeUpload."])))
                return
            }

            let responseString = String(data: data, encoding: .utf8) ?? "No response"
            print("Finalize response: \(responseString)")

            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                completion(.success(true))
            } else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Finalize upload failed."])))
            }
        }.resume()
    }
    
    static func directUpload(ticketID: String, fileName: String, fileData: Data, folderPath: String = "", completion: @escaping (Result<Bool, Error>) -> Void) {
        guard var components = URLComponents(string: APIConstants.directUpload) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL for direct upload."])))
            return
        }
        
        let hash = md5(data: fileData)

        components.queryItems = [
            URLQueryItem(name: "ticketID", value: ticketID),
            URLQueryItem(name: "dosyaAdi", value: fileName),
            URLQueryItem(name: "klasorYolu", value: folderPath),
            URLQueryItem(name: "dosyaHash", value: hash)
        ]


        guard let url = components.url else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Could not build direct upload URL."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")
        request.httpBody = fileData

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard data != nil else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No response from direct upload."])))
                return
            }

            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                completion(.success(true))
            } else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Direct upload failed."])))
            }
        }.resume()
    }
    
    static func downloadFile(ticketID: String, fileName: String, folderPath: String = "", completion: @escaping (Result<Data, Error>) -> Void) {
        guard let url = URL(string: APIConstants.downloadFile) else {
            completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid download URL."])))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(GlobalHeaders.shared.basicAuthHeader, forHTTPHeaderField: "Authorization")

        let body: [String: String] = [
            "ticketID": ticketID,
            "indirilecekYol": "downloads",
            "klasorYolu": folderPath,
            "dosyaAdi": fileName
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data returned from download."])))
                return
            }

            completion(.success(data))
        }.resume()
    }

}
