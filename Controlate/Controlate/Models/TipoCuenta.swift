//
//  TipoCuenta.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

enum TipoCuenta: String, CaseIterable, Identifiable {
    case efectivo
    case debito
    case credito
    case ahorro
}

extension TipoCuenta {
    var id: Self { self }

    var nombre: String {
        switch self {
        case .efectivo: "Efectivo"
        case .debito: "Débito"
        case .credito: "Crédito"
        case .ahorro: "Ahorro"
        }
    }

    var icono: String {
        switch self {
        case .efectivo: "banknote"
        case .debito: "creditcard"
        case .credito: "creditcard.fill"
        case .ahorro: "tray"
        }
    }
}
