//
//  Categoria.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData

@Model
final class Categoria {
    var nombre: String
    var icono: String
    private(set) var tipoValor: String

    @Relationship(deleteRule: .nullify, inverse: \Movimiento.categoria)
    var movimientos: [Movimiento] = []

    init(nombre: String, icono: String, tipo: TipoMovimiento) {
        self.nombre = nombre
        self.icono = icono
        tipoValor = tipo.rawValue
    }
}

extension Categoria {
    var tipo: TipoMovimiento {
        get { TipoMovimiento(rawValue: tipoValor) ?? .gasto }
        set { tipoValor = newValue.rawValue }
    }
}
