//
//  ProofManager.swift
//  swnoir-example-app
//
//  Created by Claude Code on 10/7/25.
//

import Foundation
import Swoir
import Swoirenberg

@MainActor
class ProofManager: ObservableObject {
    @Published var status: String = "Ready"
    @Published var isProcessing: Bool = false
    @Published var proofResult: String = ""
    @Published var verificationResult: String = ""
    @Published var errorMessage: String = ""

    private var swoir: Swoir?
    private var circuit: Circuit?

    init() {
        swoir = Swoir(backend: Swoirenberg.self)
    }

    func generateAndVerifyProof(x: Int, y: Int) async {
        isProcessing = true
        errorMessage = ""
        proofResult = ""
        verificationResult = ""
        status = "Starting proof generation..."

        do {
            // Load circuit manifest
            status = "Loading circuit manifest..."
            guard let manifestURL = Bundle.main.url(forResource: "x_not_eq_y", withExtension: "json") else {
                throw ProofError.manifestNotFound
            }

            // Create circuit
            status = "Creating circuit..."
            guard let swoir = swoir else {
                throw ProofError.swoirNotInitialized
            }

            circuit = try swoir.createCircuit(manifest: manifestURL)

            guard let circuit = circuit else {
                throw ProofError.circuitCreationFailed
            }

            // Run heavy computation on background thread
            status = "Setting up SRS and generating proof..."
            let result = try await Task.detached(priority: .userInitiated) {
                // Setup SRS (Structured Reference String)
                try circuit.setupSrs()

                // Generate proof
                let inputs: [String: Any] = [
                    "x": x,
                    "y": y
                ]

                let proof = try circuit.prove(inputs)

                // Verify proof
                let isValid = try circuit.verify(proof)

                return (proof, isValid)
            }.value

            let proof = result.0
            let isValid = result.1

            proofResult = "Proof generated successfully!\nProof length: \(proof.count) bytes"

            if isValid {
                verificationResult = "✓ Proof verified successfully!"
                status = "Complete - Proof is valid"
            } else {
                verificationResult = "✗ Proof verification failed"
                status = "Complete - Proof is invalid"
            }

        } catch ProofError.manifestNotFound {
            errorMessage = "Error: Circuit manifest (x_not_eq_y.json) not found in bundle"
            status = "Error occurred"
        } catch ProofError.swoirNotInitialized {
            errorMessage = "Error: Swoir not initialized"
            status = "Error occurred"
        } catch ProofError.circuitCreationFailed {
            errorMessage = "Error: Failed to create circuit"
            status = "Error occurred"
        } catch {
            errorMessage = "Error: \(error.localizedDescription)\n\nFull error: \(String(describing: error))"
            status = "Error occurred"
        }

        isProcessing = false
    }
}

enum ProofError: LocalizedError {
    case manifestNotFound
    case swoirNotInitialized
    case circuitCreationFailed

    var errorDescription: String? {
        switch self {
        case .manifestNotFound:
            return "Circuit manifest not found"
        case .swoirNotInitialized:
            return "Swoir not initialized"
        case .circuitCreationFailed:
            return "Circuit creation failed"
        }
    }
}
