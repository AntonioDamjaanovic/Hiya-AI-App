//
//  ContentView.swift
//  Hiya
//
//  Created by Antonio Damjanović on 14.12.2025..
//

import SwiftUI
import FoundationModels

struct ContentView: View {
    private let model = SystemLanguageModel.default
    @State private var session = LanguageModelSession()
    
    @State private var response = ""
    @State private var isLoading = false
    @State private var prompt = ""

    var body: some View {
        VStack {
            Spacer()
            
            switch model.availability {
                case .available:
                    if isLoading {
                        ProgressView()
                    } else if !response.isEmpty {
                        ScrollView {
                            Text(response)
                                .multilineTextAlignment(.center)
                                .font(.default)
                                .bold()
                        }
                        .frame(maxHeight: .infinity)
                        
                    } else {
                        Text("Enter a prompt below.")
                            .foregroundColor(.secondary)
                    }
                
                case .unavailable(.deviceNotEligible):
                    Text("Your app isn't eligible for Apple Intelligence.")
                case .unavailable(.appleIntelligenceNotEnabled):
                    Text("Please enable Apple Intelligence in settings.")
                case .unavailable(.modelNotReady):
                    Text("The AI model is not ready.")
                case .unavailable(_):
                    Text("The AI feature is unavailable for unknown reason.")
            }

            Spacer()

            ZStack {
                TextField("Enter a prompt", text: $prompt)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .padding(.trailing, 40)

                HStack {
                    Spacer()
                    Button {
                        Task {
                            guard !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                        
                            isLoading = true
                            defer { isLoading = false }

                            do {
                                let reply = try await session.respond(to: prompt)
                                response = reply.content
                            } catch {
                                response = "Failed: \(error.localizedDescription)"
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.purple)
                            .padding(.trailing, 8)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
            )
        }
        .padding()
        .tint(.purple)
    }
}

#Preview {
    ContentView()
}
