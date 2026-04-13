//
//  APIConstants.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

struct APIConstants {
    static let baseURL = "https://test.divvydrive.com/Test/Staj"

    static let login = "\(baseURL)/TicketAl"
    
    static let folderList = "\(baseURL)/KlasorListesiGetir"
    static let createFolder = "\(baseURL)/KlasorOlustur"
    static let renameFolder = "\(baseURL)/KlasorGuncelle"
    static let moveFolder = "\(baseURL)/KlasorTasi"
    static let deleteFolder = "\(baseURL)/KlasorSil"

    static let fileList = "\(baseURL)/DosyaListesiGetir"
    static let createFile = "\(baseURL)/DosyaOlustur"
    static let renameFile = "\(baseURL)/DosyaGuncelle"
    static let moveFile = "\(baseURL)/DosyaTasi"
    static let deleteFile = "\(baseURL)/DosyaSil"
    
    static let metaData = "\(baseURL)/DosyaMetaDataKaydiOlustur"
    static let uploadChunk = "\(baseURL)/DosyaParcalariYukle"
    static let finalizeUpload = "\(baseURL)/DosyaYayinla"
    static let directUpload = "\(baseURL)/DosyaDirektYukle"
    static let downloadFile = "\(baseURL)/DosyaIndir"

}
