//
//  FrecuenciaIngreso.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

enum FrecuenciaIngreso: String, CaseIterable, Identifiable {
    case semanal
    case quincenal
    case mensual
    case variable
}

extension FrecuenciaIngreso {
    var id: Self { self }

    var nombre: String {
        switch self {
        case .semanal: "Semanal"
        case .quincenal: "Quincenal"
        case .mensual: "Mensual"
        case .variable: "Variable"
        }
    }
}
