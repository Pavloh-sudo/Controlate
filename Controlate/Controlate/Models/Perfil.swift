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
        get { Decimal(montoIngresoCentavos) / 100 }
        set { montoIngresoCentavos = newValue.enCentavos }
    }
}
