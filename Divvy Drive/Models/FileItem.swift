//
//  FileItem.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import Foundation
import UniformTypeIdentifiers
import CoreTransferable

struct FileItem: Codable {
    let id: Int
    let name: String
    let size: Int

    enum CodingKeys: String, CodingKey {
        case id = "ID"
        case name = "Adi"
        case size = "Boyut"
    }
}

extension FileItem: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        ProxyRepresentation(exporting: \.name)
    }
}

extension FileItem {
    var fileExtension: String {
        (name as NSString).pathExtension.lowercased()
    }

    var isPhoto: Bool {
        ["jpg", "jpeg", "png", "gif", "heic", "webp"].contains(fileExtension)
    }

    var isVideo: Bool {
        ["mp4", "mov", "avi", "mkv", "webm"].contains(fileExtension)
    }

    var isAudio: Bool {
        ["mp3", "wav", "aac", "flac", "m4a"].contains(fileExtension)
    }

    var isPDF: Bool {
        fileExtension == "pdf"
    }

    var isDoc: Bool {
        ["doc", "docx", "txt", "rtf"].contains(fileExtension)
    }

    var isSpreadsheet: Bool {
        ["xls", "xlsx", "csv"].contains(fileExtension)
    }

    var isPresentation: Bool {
        ["ppt", "pptx", "key"].contains(fileExtension)
    }

    var isForm: Bool {
        ["form", "xml", "json"].contains(fileExtension)
    }
}
