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
}
