// SPDX-License-Identifier: GPL-3.0-only
// Derived from GestaltX (Copyright (C) 2026 huamidev), modified 2026-11-10.
// Retains typed plist comparison; exposes only the region-code edit.
import Foundation
import CoreFoundation

struct RegionFailure: LocalizedError, Sendable {
    let message: String
    var errorDescription: String? { message }
    init(_ message: String) { self.message = message }
}

enum Region: String, CaseIterable, Identifiable, Sendable {
    case unitedStates = "LL", mainlandChina = "CH", hongKong = "ZA"
    case taiwan = "TA", japan = "J", unitedKingdom = "B"
    var id: String { rawValue }
    var title: String {
        switch self {
        case .unitedStates: "미국"
        case .mainlandChina: "중국 본토"
        case .hongKong: "홍콩"
        case .taiwan: "대만"
        case .japan: "일본"
        case .unitedKingdom: "영국"
        }
    }
}

struct RegionDocument: @unchecked Sendable {
    static let key = "h63QSdBCiT/z0WU6rdQv6Q"
    static let devicePath = "/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestaltcache/Library/Caches/com.apple.MobileGestalt.plist"
    private(set) var root: [String: Any]
    var extra: [String: Any] { root["CacheExtra"] as! [String: Any] }
    var code: String? { extra[Self.key] as? String }

    init(data: Data) throws {
        guard data.count <= 16 * 1024 * 1024,
              let root = try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
              let extra = root["CacheExtra"] as? [String: Any],
              extra[Self.key] == nil || extra[Self.key] is String else {
            throw RegionFailure("MobileGestalt 파일의 구조 또는 지역 코드 형식을 확인할 수 없습니다.")
        }
        self.root = root
    }

    mutating func setCode(_ code: String?) {
        var updated = extra
        updated[Self.key] = code
        root["CacheExtra"] = updated
    }

    func encoded() throws -> Data {
        try PropertyListSerialization.data(fromPropertyList: root, format: .binary, options: 0)
    }

    func validateRegionOnlyChange(from original: Self) throws {
        var restored = self
        restored.setCode(original.code)
        guard restored.matches(original) else {
            throw RegionFailure("지역 코드 이외의 값이 달라져 쓰기를 중단했습니다.")
        }
    }

    func matches(_ other: Self) -> Bool { Self.valuesEqual(root, other.root) }

    func matchesIdentity(_ other: Self) -> Bool {
        // Same keys used by GestaltX to bind saved originals to a device.
        for key in ["re6Zb+zwFKJNlkQTUeT+/w", "VasUgeSzVyHdB27g2XpN0g"] {
            if let value = extra[key] as? String, other.extra[key] as? String != value { return false }
        }
        return true
    }

    static func valuesEqual(_ a: Any, _ b: Any) -> Bool {
        if let left = a as? NSNumber, let right = b as? NSNumber {
            let leftIsBool = CFGetTypeID(left) == CFBooleanGetTypeID()
            let rightIsBool = CFGetTypeID(right) == CFBooleanGetTypeID()
            guard leftIsBool == rightIsBool else { return false }
            if leftIsBool { return left.boolValue == right.boolValue }
            let leftIsFloat = CFNumberIsFloatType(unsafeBitCast(left, to: CFNumber.self))
            let rightIsFloat = CFNumberIsFloatType(unsafeBitCast(right, to: CFNumber.self))
            guard leftIsFloat == rightIsFloat else { return false }
            return leftIsFloat ? left.doubleValue == right.doubleValue : left.int64Value == right.int64Value
        }
        if let left = a as? [String: Any], let right = b as? [String: Any] {
            return Set(left.keys) == Set(right.keys) && left.allSatisfy { key, value in
                right[key].map { valuesEqual(value, $0) } ?? false
            }
        }
        if let left = a as? [Any], let right = b as? [Any] {
            return left.count == right.count && zip(left, right).allSatisfy { valuesEqual($0.0, $0.1) }
        }
        if let left = a as? String, let right = b as? String { return left == right }
        if let left = a as? Data, let right = b as? Data { return left == right }
        if let left = a as? Date, let right = b as? Date { return left == right }
        return false
    }
}
