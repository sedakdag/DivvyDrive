//
//  Folder.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import Foundation
import UniformTypeIdentifiers
import CoreTransferable

extension Folder: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        ProxyRepresentation(exporting: \.adi)
    }
}

struct Folder: Codable, Identifiable {
    let id: Int
    let adi: String

    enum CodingKeys: String, CodingKey {
        case id = "ID"
        case adi = "Adi"
    }
}
