//
//  UserSession.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import Foundation

final class UserSession: ObservableObject {
    static let shared = UserSession()
    private init() {}

    @Published var ticketID: String? = nil
    @Published var isLoggedIn: Bool = false
    
    @Published var username: String = ""
    var password: String = ""
}
