// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import Foundation
import UniformTypeIdentifiers

extension UTType {
    /// iOX's versioned, streamable VM bundle. It deliberately avoids a
    /// platform-specific archive dependency so older and newer iOX builds
    /// can exchange the same format.
    static let iox = UTType(exportedAs: "com.omarasiri1.iox.vm-archive", conformingTo: .data)
}

enum VMArchive {
    private static let magic = Data("CRATE-IOX\0".utf8)
    private static let version = 1
    private static let chunkSize = 1024 * 1024

    private struct Manifest: Codable {
        let format: String
        let version: Int
        let machine: Machine
        let files: [Entry]
    }

    private struct Entry: Codable {
        let name: String
        let size: Int64
    }

    private static let fileNames = ["vmlinuz", "initrd.img", "disk.img", "seed.img", "preview.jpg"]

    static func export(machine: Machine) throws -> URL {
        let source = GuestFiles(for: machine)
        guard source.missing.isEmpty else {
            throw VMArchiveError.missingFiles(source.missing)
        }

        let entries = try fileNames.compactMap { name -> Entry? in
            let url = source.directory.appendingPathComponent(name)
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            let size = try FileManager.default.attributesOfItem(atPath: url.path)[.size] as? NSNumber
            return Entry(name: name, size: size?.int64Value ?? 0)
        }
        let manifest = Manifest(format: "iox", version: version, machine: machine, files: entries)
        let manifestData = try JSONEncoder().encode(manifest)

        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("iOX Exports", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("\(machine.name) \(machine.version).iox")
        try? FileManager.default.removeItem(at: url)
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let output = try FileHandle(forWritingTo: url)
        defer { try? output.close() }

        output.write(magic)
        writeUInt64(UInt64(manifestData.count), to: output)
        output.write(manifestData)
        for entry in entries {
            try copy(source: source.directory.appendingPathComponent(entry.name), to: output)
        }
        return url
    }

    static func `import`(from url: URL) throws -> Machine {
        let input = try FileHandle(forReadingFrom: url)
        defer { try? input.close() }

        guard let header = try input.read(upToCount: magic.count), header == magic else {
            throw VMArchiveError.invalidArchive
        }
        let manifestSize = try readUInt64(from: input)
        guard manifestSize > 0, manifestSize <= 1_048_576 else {
            throw VMArchiveError.invalidArchive
        }
        let manifestData = try readExactly(Int(manifestSize), from: input)
        let manifest = try JSONDecoder().decode(Manifest.self, from: manifestData)
        guard manifest.format == "iox", manifest.version == version,
              !manifest.files.isEmpty,
              manifest.files.allSatisfy({ fileNames.contains($0.name) && $0.size >= 0 }) else {
            throw VMArchiveError.unsupportedVersion
        }

        var machine = manifest.machine
        machine.id = UUID()
        let destination = GuestFiles(for: machine)
        try FileManager.default.createDirectory(at: destination.directory, withIntermediateDirectories: true)
        var completed = false
        defer {
            if !completed { destination.remove() }
        }

        for entry in manifest.files {
            let target = destination.directory.appendingPathComponent(entry.name)
            try copy(input: input, byteCount: entry.size, to: target)
        }
        completed = true
        return machine
    }

    private static func copy(source: URL, to output: FileHandle) throws {
        let input = try FileHandle(forReadingFrom: source)
        defer { try? input.close() }
        while let data = try input.read(upToCount: chunkSize), !data.isEmpty {
            output.write(data)
        }
    }

    private static func copy(input: FileHandle, byteCount: Int64, to target: URL) throws {
        FileManager.default.createFile(atPath: target.path, contents: nil)
        let output = try FileHandle(forWritingTo: target)
        defer { try? output.close() }
        var remaining = byteCount
        while remaining > 0 {
            let count = Int(min(Int64(chunkSize), remaining))
            let data = try readExactly(count, from: input)
            output.write(data)
            remaining -= Int64(data.count)
        }
    }

    private static func writeUInt64(_ value: UInt64, to handle: FileHandle) {
        var little = value.littleEndian
        handle.write(Data(bytes: &little, count: MemoryLayout<UInt64>.size))
    }

    private static func readUInt64(from handle: FileHandle) throws -> UInt64 {
        let data = try readExactly(MemoryLayout<UInt64>.size, from: handle)
        return data.enumerated().reduce(UInt64.zero) { result, item in
            result | (UInt64(item.element) << (UInt64(item.offset) * 8))
        }
    }

    private static func readExactly(_ count: Int, from handle: FileHandle) throws -> Data {
        var result = Data()
        result.reserveCapacity(count)
        while result.count < count {
            guard let data = try handle.read(upToCount: count - result.count), !data.isEmpty else {
                throw VMArchiveError.truncated
            }
            result.append(data)
        }
        return result
    }
}

enum VMArchiveError: LocalizedError {
    case missingFiles([String])
    case invalidArchive
    case truncated
    case unsupportedVersion

    var errorDescription: String? {
        switch self {
        case .missingFiles(let files): "This VM is missing: \(files.joined(separator: ", "))."
        case .invalidArchive: "That file isn't a iOX .iox VM archive."
        case .truncated: "The .iox archive is incomplete."
        case .unsupportedVersion: "This .iox archive was made by an incompatible iOX version."
        }
    }
}
