//
//  FrecuenciaCobro.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

enum FrecuenciaCobro: String, CaseIterable, Identifiable {
    case semanal
    case mensual
    case anual
}

extension FrecuenciaCobro {
    var id: Self { self }

    var nombre: String {
        switch self {
        case .semanal: "Semanal"
        case .mensual: "Mensual"
        case .anual: "Anual"
        }
    }

    var vecesAlAno: Int {
        switch self {
        case .semanal: 52
        case .mensual: 12
        case .anual: 1
        }
    }

    func fechaSiguiente(a fecha: Date, diaHabitual: Int, calendario: Calendar) -> Date? {
        switch self {
        case .semanal: calendario.date(byAdding: .day, value: 7, to: fecha)
        case .mensual: calendario.fechaRecurrente(sumando: .month, cantidad: 1, a: fecha, diaHabitual: diaHabitual)
        case .anual: calendario.fechaRecurrente(sumando: .year, cantidad: 1, a: fecha, diaHabitual: diaHabitual)
        }
    }
}
