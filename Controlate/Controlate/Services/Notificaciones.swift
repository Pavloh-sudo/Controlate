//
//  Notificaciones.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import Foundation
import SwiftData
import UserNotifications

@MainActor
enum Notificaciones {
    private struct Recordatorio {
        let fecha: Date
        let titulo: String
        let detalle: String
    }

    private static let esVistaPrevia = ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    private nonisolated static var centro: UNUserNotificationCenter { .current() }

    static func estanActivas() async -> Bool {
        await autorizacion(pedirSiFalta: false)
    }

    static func pedirPermiso() async -> Bool {
        guard !esVistaPrevia else { return false }
        return await autorizacion(pedirSiFalta: true)
    }

    static func programar(para suscripciones: [Suscripcion]) async {
        await renovarAvisos(para: suscripciones)
    }

    private static func renovarAvisos(para suscripciones: [Suscripcion]) async {
        guard !esVistaPrevia, !Task.isCancelled else { return }
        centro.removeAllPendingNotificationRequests()
        guard suscripciones.contains(where: { !$0.isDeleted && $0.estado == .activa }),
              await pedirPermiso(), !Task.isCancelled else { return }

        let ahora = Date.now
        let calendario = Calendar.current
        var avisos: [Recordatorio] = []
        for suscripcion in suscripciones where !suscripcion.isDeleted && suscripcion.estado == .activa {
            let dias = suscripcion.diasDeAviso
            let cobro = suscripcion.siguienteCobro(desde: ahora)
            if dias >= 0,
               let fecha = fechaDeAviso(antesDe: cobro, dias: dias, calendario: calendario), fecha > ahora {
                let cuando = switch dias {
                case 0: "hoy"
                case 1: "mañana"
                default: "en \(dias) días"
                }
                avisos.append(Recordatorio(
                    fecha: fecha, titulo: "\(suscripcion.nombre) se cobra \(cuando)",
                    detalle: "El cobro será de \(suscripcion.monto.enMoneda())."
                ))
            }
            if let finPrueba = suscripcion.finPruebaGratis,
               let fecha = fechaDeAviso(antesDe: finPrueba, dias: 1, calendario: calendario), fecha > ahora {
                avisos.append(Recordatorio(
                    fecha: fecha, titulo: "La prueba de \(suscripcion.nombre) termina mañana",
                    detalle: "Si no la vas a usar, cancélala antes de que termine."
                ))
            }
        }

        let proximos = avisos.sorted { $0.fecha < $1.fecha }.prefix(60)
        for (indice, aviso) in proximos.enumerated() {
            guard !Task.isCancelled else { return }
            guard aviso.fecha > .now else { continue }
            await agregar(aviso, identificador: "aviso-\(indice)", calendario: calendario)
        }
    }

    private static func fechaDeAviso(antesDe fecha: Date, dias: Int, calendario: Calendar) -> Date? {
        let inicioDelDia = calendario.startOfDay(for: fecha)
        guard let dia = calendario.date(byAdding: .day, value: -dias, to: inicioDelDia) else { return nil }
        return calendario.date(bySettingHour: 10, minute: 0, second: 0, of: dia)
    }

    private nonisolated static func autorizacion(pedirSiFalta: Bool) async -> Bool {
        switch await centro.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined where pedirSiFalta:
            return (try? await centro.requestAuthorization(options: [.alert, .sound])) ?? false
        default:
            return false
        }
    }

    private nonisolated static func agregar(_ aviso: Recordatorio, identificador: String, calendario: Calendar) async {
        let contenido = UNMutableNotificationContent()
        contenido.title = aviso.titulo
        contenido.body = aviso.detalle
        contenido.sound = .default
        let fecha = calendario.dateComponents([.year, .month, .day, .hour, .minute], from: aviso.fecha)
        let disparador = UNCalendarNotificationTrigger(dateMatching: fecha, repeats: false)
        let solicitud = UNNotificationRequest(identifier: identificador, content: contenido, trigger: disparador)
        try? await centro.add(solicitud)
    }
}
