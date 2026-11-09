// SPDX-License-Identifier: GPL-3.0-only
import Foundation
typealias RegionFailure = GestaltFailure
typealias RegionDocument = GestaltDocument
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
extension GestaltDocument {
    static var key: String { GestaltKeys.regionCode }
    static var devicePath: String { GestaltKeys.devicePath }
    var code: String? { extra[GestaltKeys.regionCode] as? String }
    func validateRegionOnlyChange(from original: Self) throws {
        var restored = self
        restored.set(original.extra[GestaltKeys.regionCode], for: GestaltKeys.regionCode)
        guard restored.matches(original) else { throw GestaltFailure("지역 코드 이외의 값이 달라져 중단했습니다.") }
    }
}
