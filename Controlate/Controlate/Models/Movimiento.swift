//
//  Movimiento.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData

@Model
final class Movimiento {
    private(set) var montoCentavos: Int
    private(set) var tipoValor: String
    var fecha: Date
    var cuenta: Cuenta?
    var cuentaDestino: Cuenta?
    var categoria: Categoria?
    var nota: String?

    init(
        monto: Decimal,
        tipo: TipoMovimiento,
        fecha: Date = .now,
        cuenta: Cuenta?,
        cuentaDestino: Cuenta? = nil,
        categoria: Categoria? = nil,
        nota: String? = nil
    ) {
        montoCentavos = monto.enCentavos
        tipoValor = tipo.rawValue
        self.fecha = fecha
        self.cuenta = cuenta
        self.cuentaDestino = cuentaDestino
        self.categoria = categoria
        self.nota = nota
    }
}

extension Movimiento {
    var tipo: TipoMovimiento {
        get { TipoMovimiento(rawValue: tipoValor) ?? .gasto }
        set { tipoValor = newValue.rawValue }
    }

    var monto: Decimal {
        get { Decimal(montoCentavos) / 100 }
        set { montoCentavos = newValue.enCentavos }
    }
}
