//
//  Perfil.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData

@Model
final class Perfil {
    private(set) var frecuenciaIngresoValor: String
    private(set) var montoIngresoCentavos: Int
    var proximoIngreso: Date?
    var metaColchonMeses: Int
    var onboardingTerminado: Bool

    init() {
        frecuenciaIngresoValor = FrecuenciaIngreso.variable.rawValue
        montoIngresoCentavos = 0
        proximoIngreso = nil
        metaColchonMeses = 0
        onboardingTerminado = false
    }
}

extension Perfil {
    var frecuenciaIngreso: FrecuenciaIngreso {
        get { FrecuenciaIngreso(rawValue: frecuenciaIngresoValor) ?? .variable }
        set { frecuenciaIngresoValor = newValue.rawValue }
    }

    var montoIngreso: Decimal {
        get { Decimal(max(0, montoIngresoCentavos)) / 100 }
        set { montoIngresoCentavos = max(.zero, newValue).enCentavos }
    }

    func siguienteIngreso(desde hoy: Date = .now) -> Date? {
        guard let proximoIngreso else { return nil }
        let intervalo: (unidad: Calendar.Component, cantidad: Int)
        switch frecuenciaIngreso {
        case .semanal: intervalo = (.day, 7)
        case .quincenal: intervalo = (.day, 15)
        case .mensual: intervalo = (.month, 1)
        case .variable: return nil
        }

        let calendario = Calendar.current
        let inicioDeHoy = calendario.startOfDay(for: hoy)
        var fecha = calendario.startOfDay(for: proximoIngreso)
        let diaHabitual = calendario.component(.day, from: fecha)
        while fecha <= inicioDeHoy {
            guard let siguiente = calendario.fechaRecurrente(
                sumando: intervalo.unidad, cantidad: intervalo.cantidad, a: fecha, diaHabitual: diaHabitual
            ), siguiente > fecha else { return nil }
            fecha = calendario.startOfDay(for: siguiente)
        }
        return fecha
    }
}
