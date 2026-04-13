//
//  LoginView.swift
//  Divvy Drive
//
//  Created by Seda Akdağ on 22.07.2025.
//

import SwiftUI

struct LoginView: View {
    @State private var username = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @EnvironmentObject var session: UserSession

    //Animation Control
    @State private var showLogo = false
    @State private var showSubtitle = false
    @State private var showForm = false
    @State private var isPressed = false

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                //Logo Animation
                VStack(spacing: 12) {
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .scaleEffect(showLogo ? 1 : 0.6)
                        .opacity(showLogo ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showLogo)

                }

                //Form
                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(Color(red: 0/255, green: 127/255, blue: 174/255))
                        .ignoresSafeArea(edges: .bottom)

                    VStack(spacing: 16) {
                        Text(errorMessage ?? "")
                            .foregroundColor(.red)
                            .font(.subheadline)
                            .frame(maxWidth: .infinity, minHeight: 10)
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 4)

                        TextField("Username", text: $username)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                            .autocapitalization(.none)
                            .textInputAutocapitalization(.never)

                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                            .autocapitalization(.none)
                            .textInputAutocapitalization(.never)

                        //Login Button Tapping
                        Button(action: login) {
                            Text("Login")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(red: 0/255, green: 162/255, blue: 222/255))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .scaleEffect(isPressed ? 0.95 : 1)
                        }
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in isPressed = true }
                                .onEnded { _ in isPressed = false }
                        )

                        Button(action: {
                            // Sign up action
                        }) {
                            Text("Sign Up")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(red: 0/255, green: 162/255, blue: 222/255), lineWidth: 2)
                                )
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 70)
                    .opacity(showForm ? 1 : 0)
                    .offset(y: showForm ? 0 : 50)
                    .animation(.easeOut(duration: 0.7).delay(0.5), value: showForm)
                }
                .frame(height: 420)
            }
            .padding(.top)
        }
        .onAppear {
            //Animation Order
            showLogo = true
            showSubtitle = true
            showForm = true
        }
    }

    func login() {
        LoginService.login(username: username, password: password) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let loginResponse):
                    session.ticketID = loginResponse.id
                    session.isLoggedIn = true
                    UserSession.shared.username = username
                    session.password = password
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

//HEX Colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: 1)
    }
}

#Preview {
    LoginView()
        .environmentObject(UserSession.shared)
}

