//
//  Moneda.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

enum Moneda: String, CaseIterable, Identifiable {
    case mxn = "MXN"
    case usd = "USD"
    case eur = "EUR"
}

extension Moneda {
    var id: Self { self }

    var nombre: String {
        switch self {
        case .mxn: "Peso mexicano"
        case .usd: "Dólar estadounidense"
        case .eur: "Euro"
        }
    }
}
