import Foundation
import SwiftUI

enum EggSize: String, CaseIterable, Identifiable {
    case small = "S"
    case medium = "M"
    case large = "L"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .small: return "Größe S"
        case .medium: return "Größe M"
        case .large: return "Größe L"
        }
    }

    /// Zeitkorrektur in Sekunden gegenüber Standard-Größe M
    var deltaSeconds: Int {
        switch self {
        case .small: return -30
        case .medium: return 0
        case .large: return 45
        }
    }
}

enum EggStartTemp: String, CaseIterable, Identifiable {
    case room = "Raumtemp."
    case fridge = "Kühlschrank"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .room: return "sun.max.fill"
        case .fridge: return "snowflake"
        }
    }

    /// Zeitkorrektur in Sekunden für eiskalte Eier direkt aus dem Kühlschrank
    var deltaSeconds: Int {
        switch self {
        case .room: return 0
        case .fridge: return 45
        }
    }
}

struct EggStep: Identifiable, Hashable {
    let id: Int
    let icon: String
    let title: String
    let detail: String
}

struct EggDoneness: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let imageName: String
    let baseSeconds: Int
    let accentHex: UInt
    let waterBadge: String
    let stepsRoom: [EggStep]
    let stepsFridge: [EggStep]

    func totalSeconds(size: EggSize, startTemp: EggStartTemp) -> Int {
        max(60, baseSeconds + size.deltaSeconds + startTemp.deltaSeconds)
    }

    func steps(for startTemp: EggStartTemp) -> [EggStep] {
        startTemp == .room ? stepsRoom : stepsFridge
    }

    var accentColor: Color {
        Color(
            red: Double((accentHex >> 16) & 0xFF) / 255.0,
            green: Double((accentHex >> 8) & 0xFF) / 255.0,
            blue: Double(accentHex & 0xFF) / 255.0
        )
    }

    static let allOptions: [EggDoneness] = [
        EggDoneness(
            id: "soft",
            title: "Weichgekocht",
            subtitle: "Flüssiges Eigelb, zartes Eiweiß",
            imageName: "egg_soft",
            baseSeconds: 5 * 60,
            accentHex: 0xF97316,
            waterBadge: "Ins kochende Wasser",
            stepsRoom: [
                EggStep(
                    id: 1,
                    icon: "clock",
                    title: "10 Min bei Raumtemperatur",
                    detail: "Eier ca. 10 Minuten vor dem Kochen aus dem Kühlschrank nehmen, damit die Schale im heißen Wasser nicht platzt."
                ),
                EggStep(
                    id: 2,
                    icon: "flame.fill",
                    title: "Direkt ins kochende Wasser",
                    detail: "Wasser erst sprudelnd aufkochen, dann Eier vorsichtig mit einem Löffel einlegen und bei mittlerer Hitze sanft köcheln."
                ),
                EggStep(
                    id: 3,
                    icon: "drop.fill",
                    title: "Kurz abschrecken & genießen",
                    detail: "Nach Ablauf des Timers sofort 15–20 Sekunden kalt abschrecken, damit das Eigelb schön flüssig bleibt."
                )
            ],
            stepsFridge: [
                EggStep(
                    id: 1,
                    icon: "snowflake",
                    title: "Direkt aus dem Kühlschrank",
                    detail: "Eier an der stumpfen Seite vorsichtig anpieksen – so entweicht die Luft und die Schale reißt nicht. Timer rechnet +45 Sek. dazu."
                ),
                EggStep(
                    id: 2,
                    icon: "flame.fill",
                    title: "In sanft kochendes Wasser",
                    detail: "Wasser aufkochen, Hitze kurz reduzieren und die kalten Eier langsam mit einem Löffel hineinlegen."
                ),
                EggStep(
                    id: 3,
                    icon: "drop.fill",
                    title: "Sofort abschrecken",
                    detail: "Nach dem Timer 15–20 Sekunden unter kaltem Wasser abschrecken und direkt servieren."
                )
            ]
        ),
        EggDoneness(
            id: "waxy",
            title: "Wachsweich",
            subtitle: "Cremiges Eigelb – der Klassiker",
            imageName: "egg_waxy",
            baseSeconds: 6 * 60 + 30,
            accentHex: 0xF59E0B,
            waterBadge: "Ins kochende Wasser",
            stepsRoom: [
                EggStep(
                    id: 1,
                    icon: "clock",
                    title: "10 Min Raumtemperatur",
                    detail: "Eier 10 Minuten vorher aus dem Kühlschrank legen (optional an der stumpfen Seite anpieksen)."
                ),
                EggStep(
                    id: 2,
                    icon: "flame.fill",
                    title: "Direkt ins kochende Wasser",
                    detail: "Wasser zum Kochen bringen, Eier behutsam mit dem Löffel einlegen, Timer starten und sanft weiterköcheln lassen."
                ),
                EggStep(
                    id: 3,
                    icon: "drop.fill",
                    title: "30 Sek. kalt abschrecken",
                    detail: "Nach dem Alarm etwa 30 Sekunden mit kaltem Wasser abschrecken – das stoppt das Nachgaren perfekt."
                )
            ],
            stepsFridge: [
                EggStep(
                    id: 1,
                    icon: "snowflake",
                    title: "Kalt starten (+45 Sek.)",
                    detail: "Eier an der stumpfen Seite anpieksen, damit sie im heißen Wasser nicht aufplatzen. Die Extra-Zeit ist schon eingerechnet."
                ),
                EggStep(
                    id: 2,
                    icon: "flame.fill",
                    title: "Ins siedende Wasser legen",
                    detail: "Wasser aufkochen, kurz leicht herunterdrehen und Eier mit dem Löffel langsam eintauchen."
                ),
                EggStep(
                    id: 3,
                    icon: "drop.fill",
                    title: "30 Sek. kalt abschrecken",
                    detail: "Direkt nach Ablauf des Timers kalt abschrecken, damit der Kern wunderbar wachsweich bleibt."
                )
            ]
        ),
        EggDoneness(
            id: "medium",
            title: "Fest",
            subtitle: "Fast durch, im Kern noch saftig",
            imageName: "egg_medium",
            baseSeconds: 8 * 60,
            accentHex: 0xEAB308,
            waterBadge: "Ins kochende Wasser",
            stepsRoom: [
                EggStep(
                    id: 1,
                    icon: "clock",
                    title: "10 Min akklimatisieren",
                    detail: "Eier 10 Minuten bei Raumtemperatur liegen lassen, damit sie gleichmäßig bis in den Kern garen."
                ),
                EggStep(
                    id: 2,
                    icon: "flame.fill",
                    title: "Ins leicht kochende Wasser",
                    detail: "Genug Wasser aufkochen, sodass die Eier komplett bedeckt sind. Behutsam einlegen und sanft köcheln lassen."
                ),
                EggStep(
                    id: 3,
                    icon: "drop.fill",
                    title: "1 Min abschrecken",
                    detail: "Nach dem Timer etwa 1 Minute kalt abschrecken – so lassen sich die Eier besonders leicht pellen."
                )
            ],
            stepsFridge: [
                EggStep(
                    id: 1,
                    icon: "snowflake",
                    title: "Direkt aus dem Kühlschrank",
                    detail: "Eier kurz an der stumpfen Seite anpieksen. Der Timer verlängert sich automatisch um 45 Sekunden."
                ),
                EggStep(
                    id: 2,
                    icon: "flame.fill",
                    title: "Ins leicht kochende Wasser",
                    detail: "Mit dem Löffel langsam ins Wasser legen und bei mittlerer Hitze gleichmäßig garen lassen."
                ),
                EggStep(
                    id: 3,
                    icon: "drop.fill",
                    title: "1 Min abschrecken",
                    detail: "Kalt abschrecken, kurz abkühlen lassen und genießen."
                )
            ]
        ),
        EggDoneness(
            id: "hard",
            title: "Hartgekocht",
            subtitle: "Komplett durch – ideal zum Mitnehmen",
            imageName: "egg_hard",
            baseSeconds: 10 * 60,
            accentHex: 0xCA8A04,
            waterBadge: "Kaltes oder kochendes Wasser",
            stepsRoom: [
                EggStep(
                    id: 1,
                    icon: "clock",
                    title: "Raumtemperatur oder kaltes Wasser",
                    detail: "Entweder 10 Min bei Raumtemperatur ruhen lassen & ins kochende Wasser legen – oder direkt ins kalte Wasser geben und ab dem Aufkochen ca. 8–9 Min zählen."
                ),
                EggStep(
                    id: 2,
                    icon: "flame.fill",
                    title: "Sanft durchkochen",
                    detail: "Nicht zu stark sprudeln lassen, damit die Eier im Topf nicht aneinanderschlagen."
                ),
                EggStep(
                    id: 3,
                    icon: "drop.fill",
                    title: "Gründlich abschrecken",
                    detail: "1–2 Minuten in kaltem Wasser abkühlen lassen – das verhindert einen grauen Rand ums Eigelb."
                )
            ],
            stepsFridge: [
                EggStep(
                    id: 1,
                    icon: "snowflake",
                    title: "Tipp: Kaltes Wasser nutzen",
                    detail: "Bei hartgekochten Eiern direkt aus dem Kühlschrank kannst du sie anpieksen und ins kochende Wasser geben (+45 Sek.) – oder direkt ins kalte Wasser legen."
                ),
                EggStep(
                    id: 2,
                    icon: "flame.fill",
                    title: "Gleichmäßig garen",
                    detail: "Im sanft siedenden Wasser gar ziehen lassen, bis der Timer klingelt."
                ),
                EggStep(
                    id: 3,
                    icon: "drop.fill",
                    title: "1–2 Min kalt abschrecken",
                    detail: "Kalt abschrecken, damit sie schön gelb bleiben und sich sauber schälen lassen."
                )
            ]
        )
    ]
}
