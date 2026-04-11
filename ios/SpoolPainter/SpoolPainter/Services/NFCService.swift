import Foundation
import CoreNFC

class NFCService: NSObject, NFCNDEFReaderSessionDelegate {
    private var session: NFCNDEFReaderSession?
    private var continuation: CheckedContinuation<String, Error>?
    private var pendingWriteData: String?

    func readTag() async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            self.pendingWriteData = nil
            self.session = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: false)
            self.session?.alertMessage = "Hold your iPhone near an NFC tag"
            self.session?.begin()
        }
    }

    func writeTag(data: String) async throws {
        _ = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
            self.continuation = continuation
            self.pendingWriteData = data
            self.session = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: false)
            self.session?.alertMessage = "Hold your iPhone near an NFC tag"
            self.session?.begin()
        }
    }

    // MARK: - NFCNDEFReaderSessionDelegate

    func readerSessionDidBecomeActive(_ session: NFCNDEFReaderSession) {
        // Session is active
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        // Not used when connecting to tags directly
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetect tags: [NFCNDEFTag]) {
        guard let tag = tags.first else {
            session.invalidate(errorMessage: "No tag found")
            return
        }

        session.connect(to: tag) { [weak self] error in
            guard let self = self else { return }

            if let error = error {
                session.invalidate(errorMessage: "Connection failed: \(error.localizedDescription)")
                return
            }

            if let writeData = self.pendingWriteData {
                // Write mode
                tag.queryNDEFStatus { status, _, error in
                    if let error = error {
                        session.invalidate(errorMessage: "Query failed: \(error.localizedDescription)")
                        return
                    }

                    guard status == .readWrite else {
                        session.invalidate(errorMessage: "Tag is not writable")
                        return
                    }

                    let payload = NFCNDEFPayload(
                        format: .media,
                        type: "application/json".data(using: .utf8)!,
                        identifier: Data(),
                        payload: writeData.data(using: .utf8)!
                    )
                    let message = NFCNDEFMessage(records: [payload])

                    tag.writeNDEF(message) { error in
                        if let error = error {
                            session.invalidate(errorMessage: "Write failed: \(error.localizedDescription)")
                        } else {
                            session.alertMessage = "Tag written successfully"
                            session.invalidate()
                            self.continuation?.resume(returning: writeData)
                            self.continuation = nil
                        }
                    }
                }
            } else {
                // Read mode
                tag.readNDEF { message, error in
                    if let error = error {
                        session.invalidate(errorMessage: "Read failed: \(error.localizedDescription)")
                        return
                    }

                    guard let record = message?.records.first else {
                        session.invalidate(errorMessage: "No NDEF records found")
                        return
                    }

                    if let payloadString = String(data: record.payload, encoding: .utf8) {
                        session.alertMessage = "Tag read successfully"
                        session.invalidate()
                        self.continuation?.resume(returning: payloadString)
                        self.continuation = nil
                    } else {
                        session.invalidate(errorMessage: "Could not decode tag data")
                    }
                }
            }
        }
    }

    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        if let continuation = self.continuation {
            self.continuation = nil
            let nfcError = error as? NFCReaderError
            if nfcError?.code == .readerSessionInvalidationErrorUserCanceled {
                continuation.resume(throwing: error)
            } else if nfcError?.code == .readerSessionInvalidationErrorFirstNDEFTagRead {
                // Normal completion, ignore
            } else {
                continuation.resume(throwing: error)
            }
        }
        self.session = nil
        self.pendingWriteData = nil
    }
}
