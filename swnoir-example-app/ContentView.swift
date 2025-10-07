//
//  ContentView.swift
//  swnoir-example-app
//
//  Created by Moven Tsai on 10/7/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var proofManager = ProofManager()
    @State private var xValue: String = "1"
    @State private var yValue: String = "2"

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "lock.shield.fill")
                            .imageScale(.large)
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        Text("Swoir ZK Proof Demo")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Proving x ≠ y without revealing x")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)

                    // Input Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Input Values")
                            .font(.headline)

                        HStack {
                            Text("Private value (x):")
                                .frame(width: 140, alignment: .leading)
                            TextField("Enter x", text: $xValue)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.numberPad)
                        }

                        HStack {
                            Text("Public value (y):")
                                .frame(width: 140, alignment: .leading)
                            TextField("Enter y", text: $yValue)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.numberPad)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)

                    // Generate Proof Button
                    Button(action: {
                        Task {
                            if let x = Int(xValue), let y = Int(yValue) {
                                await proofManager.generateAndVerifyProof(x: x, y: y)
                            }
                        }
                    }) {
                        HStack {
                            if proofManager.isProcessing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .padding(.trailing, 5)
                            }
                            Text(proofManager.isProcessing ? "Processing..." : "Generate & Verify Proof")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(proofManager.isProcessing ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(proofManager.isProcessing || xValue.isEmpty || yValue.isEmpty)

                    // Status Section
                    if !proofManager.status.isEmpty && proofManager.status != "Ready" {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Status")
                                .font(.headline)
                            Text(proofManager.status)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(10)
                    }

                    // Results Section
                    if !proofManager.proofResult.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Proof Generation")
                                .font(.headline)
                            Text(proofManager.proofResult)
                                .font(.body)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(10)
                    }

                    if !proofManager.verificationResult.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Verification")
                                .font(.headline)
                            Text(proofManager.verificationResult)
                                .font(.body)
                                .fontWeight(.semibold)
                                .foregroundColor(proofManager.verificationResult.contains("✓") ? .green : .red)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(
                            proofManager.verificationResult.contains("✓") ?
                            Color.green.opacity(0.1) : Color.red.opacity(0.1)
                        )
                        .cornerRadius(10)
                    }

                    // Error Section
                    if !proofManager.errorMessage.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Error")
                                .font(.headline)
                                .foregroundColor(.red)
                            Text(proofManager.errorMessage)
                                .font(.body)
                                .foregroundColor(.red)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(10)
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Swoir Demo")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ContentView()
}
