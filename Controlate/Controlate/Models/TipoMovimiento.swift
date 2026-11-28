//
//  TipoMovimiento.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

enum TipoMovimiento: String, CaseIterable, Identifiable {
    case ingreso
    case gasto
    case transferencia
}

extension TipoMovimiento {
    var id: Self { self }

    var nombre: String {
        switch self {
        case .ingreso: "Ingreso"
        case .gasto: "Gasto"
        case .transferencia: "Transferencia"
        }
    }

    var icono: String {
        switch self {
        case .ingreso: "arrow.down.left"
        case .gasto: "arrow.up.right"
        case .transferencia: "arrow.left.arrow.right"
        }
    }
}
