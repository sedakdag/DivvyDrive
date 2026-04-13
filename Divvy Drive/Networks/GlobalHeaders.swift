//
//  GlobalHeaders.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import Foundation

struct GlobalHeaders {
    static let shared = GlobalHeaders()
    
    enum AppConfig {
        static let basicUsername = "NDSServis"
        static let basicPassword = "ca5094ef-eae0-4bd5-a94a-14db3b8f3950"
    }

    var basicAuthHeader: String {
        let loginString = "\(AppConfig.basicUsername):\(AppConfig.basicPassword)"
        let loginData = loginString.data(using: .utf8)!
        return "Basic \(loginData.base64EncodedString())"
    }
}
