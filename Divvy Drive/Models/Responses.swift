//
//  Responses.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import Foundation

struct LoginResponse: Codable {
    let sonuc: Bool
    let id: String?
    let kullaniciAdi: String?
    let mesaj: String?

    enum CodingKeys: String, CodingKey {
        case sonuc = "Sonuc"
        case id = "ID"
        case kullaniciAdi = "KullaniciAdi"
        case mesaj = "Mesaj"
    }
}

struct FolderListResponse: Codable {
    let sonuc: Bool
    let mesaj: String?
    let sonucKlasorListe: [Folder]?

    enum CodingKeys: String, CodingKey {
        case sonuc = "Sonuc"
        case mesaj = "Mesaj"
        case sonucKlasorListe = "SonucKlasorListe"
    }
}

struct FileListResponse: Codable {
    let sonuc: Bool
    let mesaj: String?
    let sonucDosyaListe: [FileItem]?

    enum CodingKeys: String, CodingKey {
        case sonuc = "Sonuc"
        case mesaj = "Mesaj"
        case sonucDosyaListe = "SonucDosyaListe"
    }
}

//Generic Response for POST/PUT/DELETE
struct GenericBoolResponse: Codable {
    let sonuc: Bool
    let mesaj: String?

    enum CodingKeys: String, CodingKey {
        case sonuc = "Sonuc"
        case mesaj = "Mesaj"
    }
}

struct MetaDataResponse: Codable {
    let sonuc: Bool
    let mesaj: String?
    let id: String?

    enum CodingKeys: String, CodingKey {
        case sonuc = "Sonuc"
        case mesaj = "Mesaj"
        case id = "ID"  
    }
}
